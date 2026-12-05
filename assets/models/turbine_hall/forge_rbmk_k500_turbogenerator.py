"""Blender 5.3 Hard-Surface CAD Forge: Hero K-500-65/3000 RBMK-1000 Main Steam Turbogenerator.

200+ distinct beveled, WeightedNormal, UV-projected hard-surface CAD parts (~25m coaxial train):
  - Continuous stepped machined steel bedplate & trimmed fore apron (grounded at Z_blender = 0.0)
  - Side-offset 45-degree angled cast-iron nameplate lectern stand (X = +1.55, Z = +12.65)
  - Sleek horizontal cylindrical Exciter (Возбудитель СТВ-500, 48-seg barrel) with revolved torispherical
    domed nose cap, 6 radial stiffening ribs, central tachometer boss, 24-hex-bolt collar ring,
    flared concave cast-iron saddle cradle, 4 brass-bezeled portholes & curved wrap-around louvers
  - 3000 RPM Hydrogen-Cooled Generator Stator (ТВВ-500-2, 48-seg) with 7 stiffening ribs, 4 rounded
    cylindrical vertical H2 heat-exchanger drums (domed bonnets, 12-bolt rings, curved finned grilles),
    12 baseplate anchor gussets, 3-phase copper bus-bar enclosures on ceramic standoffs & crown plinth
  - Two Double-Flow Low-Pressure Arched Barrel Casings (ЦНД-1, ЦНД-2) with horizontal split-flange bolting
    ledges, 5 curved stiffening arch ribs each, lifting trunnions, and bolted circular inspection hatches
  - High-Pressure Cylinder (ЦВД) with extra-thick bolting flanges, 4 side main steam stop/control valve
    chests with oxide-red handwheels, and twin overhead swept insulated crossover steam ducts
  - 4 Split Cast-Iron Bearing Pedestals with separate vibrating BearingCap_0..3 sub-nodes (50Hz kinematics)
  - Separate K500_RotatingRotor sub-node with polished-steel shaft segments & 12-bolt forged flanged couplings
  - Tubular steel perimeter safety railings grounded flush onto the concrete foundation island

Coordinate convention (export_yup=True -> Godot 4.7):
  Blender +X = Godot +X (East / Right)
  Blender +Y = Godot -Z (North / Aft into hall)
  Blender -Y = Godot +Z (South / Fore facing bulkhead doorway)
  Blender +Z = Godot +Y (Up; Z = 0.0 sits flush on concrete island top Y_world = 1.35m)

Output: res://assets/models/turbine_hall/rbmk_k500_turbogenerator.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "rbmk_k500_turbogenerator.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.75, roughness=0.45):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


# Named Sector 84 Material Slots (mapped to Poly Haven 2K CC0 PBR overrides in Godot)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.36, 0.47, 0.30, 1.0), 0.25, 0.30)
MAT_SOVIET_DARK_OLIVE = make_mat("mat_soviet_dark_olive", (0.16, 0.24, 0.21, 1.0), 0.22, 0.45)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.09, 0.11, 0.12, 1.0), 0.82, 0.46)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.15, 0.17, 0.19, 1.0), 0.82, 0.44)
MAT_POLISHED_STEEL = make_mat("mat_polished_steel", (0.72, 0.76, 0.78, 1.0), 0.96, 0.16)
MAT_THERMAL_FOIL = make_mat("mat_thermal_foil", (0.69, 0.72, 0.74, 1.0), 0.88, 0.32)
MAT_COPPER_BUS = make_mat("mat_copper_bus", (0.72, 0.36, 0.20, 1.0), 0.92, 0.28)
MAT_BRASS = make_mat("mat_brass", (0.71, 0.54, 0.22, 1.0), 0.90, 0.25)
MAT_CERAMIC = make_mat("mat_ceramic_insulator", (0.36, 0.19, 0.12, 1.0), 0.04, 0.14)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.48, 0.13, 0.11, 1.0), 0.24, 0.48)
MAT_HAZARD_YELLOW = make_mat("mat_hazard_yellow", (0.85, 0.61, 0.09, 1.0), 0.16, 0.50)
MAT_ALUMINUM_PLAQUE = make_mat("mat_aluminum_plaque", (0.66, 0.69, 0.68, 1.0), 0.72, 0.36)
MAT_BAKELITE = make_mat("mat_bakelite_black", (0.04, 0.04, 0.04, 1.0), 0.05, 0.28)
MAT_LOUVER_RECESS = make_mat("mat_louver_recess", (0.06, 0.07, 0.08, 1.0), 0.65, 0.58)

PART_COUNT = 0
SHAFT_Z = 1.55  # Godot Y = 1.55m above concrete island (Y_world = 2.90m)


def gz_to_by(gz):
    """Convert Godot Z (+Z = Fore/South, -Z = Aft/North) to Blender Y."""
    return -gz


def g_vec(gx, gy_up, gz):
    """Convert Godot (x, y_up, z_fore) to Blender (x, y_aft, z_up)."""
    return Vector((gx, gz_to_by(gz), gy_up))


def finalize_obj(obj, mat, bevel_width=0.006, segments=2, smooth=True):
    global PART_COUNT
    PART_COUNT += 1
    if len(obj.data.materials) == 0:
        obj.data.materials.append(mat)
    else:
        obj.data.materials[0] = mat
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True
    return obj


def add_box(name, size_xyz, loc_godot_xyz, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.006):
    """Create box using Godot (X, Y_up, Z_fore) center & size (sx, sy_up, sz_len)."""
    sx, sy_up, sz_len = size_xyz
    gx, gy_up, gz = loc_godot_xyz
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((sx, sz_len, sy_up)), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g_vec(gx, gy_up, gz)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cyl(name, r1, r2, depth, loc_godot_xyz, mat, axis="Z_UP", verts=24, parent=None, bevel=0.004):
    """Create cylinder/frustum. axis: 'Z_UP' (vertical), 'SHAFT' (along Godot Z / Blender Y), 'X_SIDE' (along X)."""
    gx, gy_up, gz = loc_godot_xyz
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=r1,
        radius2=r2,
        depth=depth,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g_vec(gx, gy_up, gz)
    if axis == "SHAFT":
        obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
    elif axis == "X_SIDE":
        obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_radial_cyl(name, r1, r2, depth, loc_godot_xyz, dir_godot_xyz, mat, verts=20, parent=None, bevel=0.003):
    """Create cylinder oriented along an arbitrary Godot direction vector."""
    gx, gy_up, gz = loc_godot_xyz
    dx, dy_up, dz = dir_godot_xyz
    b_dir = Vector((dx, -dz, dy_up)).normalized()
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=r1,
        radius2=r2,
        depth=depth,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g_vec(gx, gy_up, gz)
    obj.rotation_euler = b_dir.to_track_quat("Z", "Y").to_euler("XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_torus(name, major_r, minor_r, loc_godot_xyz, dir_godot_xyz, mat, maj_segs=28, min_segs=10, parent=None):
    """Create torus oriented so its hole axis aligns with dir_godot_xyz."""
    gx, gy_up, gz = loc_godot_xyz
    dx, dy_up, dz = dir_godot_xyz
    b_dir = Vector((dx, -dz, dy_up)).normalized()
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for i in range(maj_segs):
        a = 2.0 * math.pi * i / maj_segs
        ca, sa = math.cos(a), math.sin(a)
        ring = []
        for j in range(min_segs):
            b = 2.0 * math.pi * j / min_segs
            cb, sb = math.cos(b), math.sin(b)
            r = major_r + cb * minor_r
            ring.append(bm.verts.new(Vector((ca * r, sa * r, sb * minor_r))))
        rings.append(ring)
    for i in range(maj_segs):
        ni = (i + 1) % maj_segs
        for j in range(min_segs):
            nj = (j + 1) % min_segs
            bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g_vec(gx, gy_up, gz)
    obj.rotation_euler = b_dir.to_track_quat("Z", "Y").to_euler("XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0)


def add_extruded_profile(name, profile_xz, gz_start, gz_end, mat, parent=None, bevel=0.008):
    """Extrude a 2D (x, y_up) CCW polygon along Godot Z from gz_start to gz_end."""
    y0 = gz_to_by(gz_end)
    y1 = gz_to_by(gz_start)
    if y0 > y1:
        y0, y1 = y1, y0
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    ring0 = [bm.verts.new((px, y0, pz)) for (px, pz) in profile_xz]
    ring1 = [bm.verts.new((px, y1, pz)) for (px, pz) in profile_xz]
    n = len(profile_xz)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((ring0[i], ring0[ni], ring1[ni], ring1[i]))
    bm.faces.new(list(reversed(ring0)))
    bm.faces.new(ring1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_swept_pipe(name, spine_godot_pts, radius, mat, segs=20, parent=None):
    """Sweep a circular pipe along a list of Godot (x, y_up, z_fore) control points."""
    pts = [g_vec(gx, gy, gz) for (gx, gy, gz) in spine_godot_pts]
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for idx, p in enumerate(pts):
        if idx == 0:
            tang = (pts[1] - pts[0]).normalized()
        elif idx == len(pts) - 1:
            tang = (pts[-1] - pts[-2]).normalized()
        else:
            tang = ((pts[idx + 1] - pts[idx]).normalized() + (pts[idx] - pts[idx - 1]).normalized()).normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(tang.x) < 0.85 else Vector((0.0, 0.0, 1.0))
        binorm = tang.cross(ref).normalized()
        norm = binorm.cross(tang).normalized()
        ring = []
        for s in range(segs):
            ang = 2.0 * math.pi * s / segs
            v = p + (norm * math.cos(ang) + binorm * math.sin(ang)) * radius
            ring.append(bm.verts.new(v))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for s in range(segs):
            ns = (s + 1) % segs
            bm.faces.new((rings[i][s], rings[i + 1][s], rings[i + 1][ns], rings[i][ns]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0)


def add_gusset_triangle(name, x_in, x_out, y_bot, y_top, gz, thickness, mat, parent=None):
    """Add a 45-degree triangular structural gusset bracket in X-Y_up plane at Godot Z."""
    pts = [(x_in, y_bot), (x_out, y_bot), (x_in, y_top)]
    return add_extruded_profile(name, pts, gz - thickness * 0.5, gz + thickness * 0.5, mat, parent=parent, bevel=0.004)


def add_revolved_cap_shaft(name, profile_rz_godot, mat, radial_segs=48, parent=None, bevel=0.0):
    """Revolve a profile of (radius, z_godot) points around the shaft axis (0, SHAFT_Z, z)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for (r, gz) in profile_rz_godot:
        by = gz_to_by(gz)
        if r <= 1e-5:
            rings.append([bm.verts.new((0.0, by, SHAFT_Z))])
        else:
            ring = []
            for si in range(radial_segs):
                ang = 2.0 * math.pi * si / radial_segs
                vx = math.cos(ang) * r
                vz_up = SHAFT_Z + math.sin(ang) * r
                ring.append(bm.verts.new((vx, by, vz_up)))
            rings.append(ring)
    for ri in range(len(rings) - 1):
        r0 = rings[ri]
        r1 = rings[ri + 1]
        if len(r0) == 1 and len(r1) > 1:
            apex = r0[0]
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((apex, r1[nsi], r1[si]))
        elif len(r1) == 1 and len(r0) > 1:
            apex = r1[0]
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((r0[si], r0[nsi], apex))
        elif len(r0) > 1 and len(r1) > 1:
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((r0[si], r0[nsi], r1[nsi], r1[si]))
    if len(rings[0]) > 1:
        bm.faces.new(list(reversed(rings[0])))
    if len(rings[-1]) > 1:
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_revolved_dome_z_up(name, center_x, center_z, base_y, profile_ry, mat, radial_segs=40, parent=None):
    """Revolve a profile of (radius, y_up) points around vertical axis (center_x, y_up, center_z)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    cy_b = gz_to_by(center_z)
    rings = []
    for (r, py) in profile_ry:
        if r <= 1e-5:
            rings.append([bm.verts.new((center_x, cy_b, base_y + py))])
        else:
            ring = []
            for si in range(radial_segs):
                ang = 2.0 * math.pi * si / radial_segs
                vx = center_x + math.cos(ang) * r
                vy_b = cy_b + math.sin(ang) * r
                ring.append(bm.verts.new((vx, vy_b, base_y + py)))
            rings.append(ring)
    for ri in range(len(rings) - 1):
        r0 = rings[ri]
        r1 = rings[ri + 1]
        if len(r0) == 1 and len(r1) > 1:
            apex = r0[0]
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((apex, r1[si], r1[nsi]))
        elif len(r1) == 1 and len(r0) > 1:
            apex = r1[0]
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((r0[si], r0[nsi], apex))
        elif len(r0) > 1 and len(r1) > 1:
            for si in range(radial_segs):
                nsi = (si + 1) % radial_segs
                bm.faces.new((r0[si], r0[nsi], r1[nsi], r1[si]))
    if len(rings[0]) > 1:
        bm.faces.new(list(reversed(rings[0])))
    if len(rings[-1]) > 1:
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0)


def add_curved_arc_strip(
    name,
    center_x,
    center_y,
    z_aft,
    z_fore,
    r_inner,
    r_outer,
    ang_start_deg,
    ang_end_deg,
    arc_segs,
    mat,
    tilt_deg=0.0,
    parent=None,
    bevel=0.002,
):
    """Extrude a curved cylindrical arc band along Godot Z (optionally tilted radially for louver slats)."""
    profile = []
    for i in range(arc_segs + 1):
        t = float(i) / float(arc_segs)
        ang = math.radians(ang_start_deg + (ang_end_deg - ang_start_deg) * t)
        profile.append((center_x + math.cos(ang) * r_outer, center_y + math.sin(ang) * r_outer))
    for i in range(arc_segs, -1, -1):
        t = float(i) / float(arc_segs)
        ang = math.radians(ang_start_deg + (ang_end_deg - ang_start_deg) * t)
        profile.append((center_x + math.cos(ang) * r_inner, center_y + math.sin(ang) * r_inner))

    y_fore = gz_to_by(z_fore)
    y_aft = gz_to_by(z_aft)
    y_tilt = math.tan(math.radians(tilt_deg)) * (r_outer - r_inner)
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    n_outer = arc_segs + 1
    ring_fore = []
    ring_aft = []
    for idx, (px, pz_up) in enumerate(profile):
        dy_shift = y_tilt if idx < n_outer else 0.0
        ring_fore.append(bm.verts.new((px, y_fore + dy_shift, pz_up)))
        ring_aft.append(bm.verts.new((px, y_aft + dy_shift, pz_up)))
    n = len(profile)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((ring_fore[i], ring_fore[ni], ring_aft[ni], ring_aft[i]))
    bm.faces.new(list(reversed(ring_fore)))
    bm.faces.new(ring_aft)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_curved_vert_arc_fin(
    name,
    cx,
    cz,
    y_bot,
    y_top,
    r_inner,
    r_outer,
    ang_start_deg,
    ang_end_deg,
    arc_segs,
    mat,
    parent=None,
    bevel=0.002,
):
    """Build a curved arc plate/fin wrapping around a vertical cylinder centered at (cx, cz)."""
    cy_b = gz_to_by(cz)
    pts_2d = []
    for i in range(arc_segs + 1):
        t = float(i) / float(arc_segs)
        ang = math.radians(ang_start_deg + (ang_end_deg - ang_start_deg) * t)
        pts_2d.append((cx + math.cos(ang) * r_outer, cy_b + math.sin(ang) * r_outer))
    for i in range(arc_segs, -1, -1):
        t = float(i) / float(arc_segs)
        ang = math.radians(ang_start_deg + (ang_end_deg - ang_start_deg) * t)
        pts_2d.append((cx + math.cos(ang) * r_inner, cy_b + math.sin(ang) * r_inner))

    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    ring_bot = [bm.verts.new((px, py_b, y_bot)) for (px, py_b) in pts_2d]
    ring_top = [bm.verts.new((px, py_b, y_top)) for (px, py_b) in pts_2d]
    n = len(pts_2d)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((ring_bot[i], ring_bot[ni], ring_top[ni], ring_top[i]))
    bm.faces.new(list(reversed(ring_bot)))
    bm.faces.new(ring_top)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


# ============================================================================
# ROOT HIERARCHY (Clean animation targets for Godot k500_main_turbine_3d.gd)
# ============================================================================
root = bpy.data.objects.new("K500MainTurbineRoot", None)
col.objects.link(root)

static_root = bpy.data.objects.new("K500_StaticAssembly", None)
col.objects.link(static_root)
static_root.parent = root

rotor_root = bpy.data.objects.new("K500_RotatingRotor", None)
col.objects.link(rotor_root)
rotor_root.location = Vector((0.0, 0.0, SHAFT_Z))  # Godot (0, 1.55, 0)
rotor_root.parent = root

caps_root = bpy.data.objects.new("K500_BearingCaps", None)
col.objects.link(caps_root)
caps_root.parent = root

rails_root = bpy.data.objects.new("K500_PerimeterSafetyRailings", None)
col.objects.link(rails_root)
rails_root.parent = root


# ============================================================================
# 0. CONTINUOUS MACHINED STEEL BEDPLATE & SIDE-OFFSET 45° NAMEPLATE LECTERN
# ============================================================================
for side_tag, sx in (("West", -1.48), ("East", 1.48)):
    add_box(f"Bedplate_Rail_{side_tag}", (0.58, 0.24, 25.10), (sx, 0.12, -0.55), MAT_DARK_STEEL, parent=static_root, bevel=0.010)
    add_box(f"Bedplate_OuterFlange_{side_tag}", (0.24, 0.08, 25.25), (sx + (0.40 if sx > 0 else -0.40), 0.04, -0.55), MAT_CAST_IRON, parent=static_root, bevel=0.006)

for idx, tz in enumerate((11.72, 9.42, 6.80, 3.90, 0.85, -2.02, -4.40, -6.78, -9.75, -12.60)):
    add_box(f"Bedplate_CrossTie_{idx}", (3.50, 0.20, 0.62), (0.0, 0.10, tz), MAT_CAST_IRON, parent=static_root, bevel=0.008)

# Low flush Fore Apron Deck ending cleanly beneath domed СТВ-500 nose (ZERO bumper wall!)
add_box("Fore_ApronDeck", (2.60, 0.18, 0.56), (0.0, 0.09, 11.72), MAT_DARK_STEEL, parent=static_root, bevel=0.010)

# Compact Offset 45-deg Angled Nameplate Lectern Stand (X = +1.55, Z = +12.65, rotated -24 deg toward stair gate!)
lectern_root = bpy.data.objects.new("Fore_NameplateLectern", None)
col.objects.link(lectern_root)
lectern_root.location = g_vec(1.55, 0.0, 12.65)
lectern_root.rotation_euler = Euler((0.0, 0.0, math.radians(-24.0)), "XYZ")
lectern_root.parent = static_root

for s_tag, lx in (("L", -0.42), ("R", 0.42)):
    add_cyl(f"Fore_LecternBaseFlange_{s_tag}", 0.11, 0.10, 0.036, (lx, 0.018, 0.0), MAT_CAST_IRON, axis="Z_UP", verts=18, parent=lectern_root, bevel=0.003)
    for bi in range(4):
        ba = math.pi * 0.25 + bi * math.pi * 0.5
        add_cyl(
            f"Fore_LecternAnchorBolt_{s_tag}_{bi}",
            0.014,
            0.014,
            0.034,
            (lx + math.cos(ba) * 0.075, 0.036, math.sin(ba) * 0.075),
            MAT_BRASS,
            axis="Z_UP",
            verts=6,
            parent=lectern_root,
            bevel=0.002,
        )
    add_cyl(f"Fore_LecternLeg_{s_tag}", 0.034, 0.034, 0.88, (lx, 0.47, 0.0), MAT_DARK_STEEL, axis="Z_UP", verts=16, parent=lectern_root, bevel=0.002)
    add_cyl(f"Fore_LecternTopKnuckle_{s_tag}", 0.048, 0.048, 0.09, (lx, 0.90, 0.0), MAT_CAST_IRON, axis="X_SIDE", verts=16, parent=lectern_root, bevel=0.003)

add_cyl("Fore_LecternCrossbar", 0.024, 0.024, 0.84, (0.0, 0.34, 0.0), MAT_DARK_STEEL, axis="X_SIDE", verts=14, parent=lectern_root, bevel=0.002)

lectern_face = bpy.data.objects.new("Fore_LecternFacePivot", None)
col.objects.link(lectern_face)
lectern_face.location = g_vec(0.0, 0.94, 0.0)
lectern_face.rotation_euler = Euler((math.radians(-45.0), 0.0, 0.0), "XYZ")
lectern_face.parent = lectern_root

add_box("Fore_LecternTray", (1.18, 0.42, 0.048), (0.0, 0.0, 0.0), MAT_CAST_IRON, parent=lectern_face, bevel=0.006)
add_box("Fore_LecternBrassTrim", (1.12, 0.36, 0.022), (0.0, 0.0, 0.022), MAT_BRASS, parent=lectern_face, bevel=0.003)
add_box("Fore_NameplateAlumPlate", (1.04, 0.30, 0.016), (0.0, 0.0, 0.030), MAT_ALUMINUM_PLAQUE, parent=lectern_face, bevel=0.002)
for rx in (-0.48, 0.48):
    for ry in (-0.115, 0.115):
        add_cyl(f"Fore_PlaqueRivet_{rx:.2f}_{ry:.2f}", 0.012, 0.012, 0.016, (rx, ry, 0.038), MAT_BRASS, axis="SHAFT", verts=8, parent=lectern_face, bevel=0.001)


# ============================================================================
# 1. SLEEK HORIZONTAL CYLINDRICAL EXCITER (ВОЗБУДИТЕЛЬ СТВ-500) — Z = +9.82 .. +12.04
# ============================================================================
EXC_Z0 = 9.82
EXC_Z1 = 11.42
EXC_ZC = (EXC_Z0 + EXC_Z1) * 0.5  # 10.62
EXC_LEN = EXC_Z1 - EXC_Z0  # 1.60m
EXC_R = 0.88

# Main 48-segment machined cylindrical steel barrel cowling
add_cyl("Exciter_BarrelCowl", EXC_R, EXC_R, EXC_LEN, (0.0, SHAFT_Z, EXC_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.008)

# 3 Circumferential stiffening bands + bolted fore nose collar flange
for bi, bz in enumerate((10.04, 10.62, 11.20)):
    add_cyl(f"Exciter_StiffBand_{bi}", EXC_R + 0.045, EXC_R + 0.045, 0.075, (0.0, SHAFT_Z, bz), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.005)

add_cyl("Exciter_NoseCollarFlange", EXC_R + 0.065, EXC_R + 0.065, 0.075, (0.0, SHAFT_Z, EXC_Z1), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.005)
add_cyl("Exciter_AftShaftSeal", 0.56, 0.46, 0.18, (0.0, SHAFT_Z, EXC_Z0), MAT_CAST_IRON, axis="SHAFT", verts=36, parent=static_root, bevel=0.006)

# 24-Hex-Bolt Collar Ring around nose flange
for bi in range(24):
    ang = 2.0 * math.pi * float(bi) / 24.0
    bx = math.cos(ang) * (EXC_R + 0.028)
    by = SHAFT_Z + math.sin(ang) * (EXC_R + 0.028)
    add_cyl(f"Exciter_NoseBolt_{bi:02d}", 0.020, 0.020, 0.068, (bx, by, EXC_Z1 + 0.036), MAT_BRASS, axis="SHAFT", verts=6, parent=static_root, bevel=0.002)

# Smooth Revolved Torispherical / Hemispherical Domed Nose Cap (48 radial x 16 rings)
dome_profile = []
for di in range(17):
    t = (math.pi * 0.5) * float(di) / 16.0
    r_d = EXC_R * math.cos(t)
    z_d = EXC_Z1 + 0.46 * (math.sin(t) ** 0.82)
    dome_profile.append((r_d, z_d))
add_revolved_cap_shaft("Exciter_NoseDome", dome_profile, MAT_SOVIET_OLIVE, radial_segs=48, parent=static_root, bevel=0.0)

# 6 Curved Radial Stiffening Ribs hugging the domed nose contour
for ri in range(6):
    r_ang = math.radians(ri * 60.0 + 30.0)
    ca, sa = math.cos(r_ang), math.sin(r_ang)
    rib_pts = []
    for k in range(11):
        t = math.radians(10.0 + 62.0 * float(k) / 10.0)
        r_surf = EXC_R * math.cos(t) + 0.022
        z_surf = EXC_Z1 + 0.46 * (math.sin(t) ** 0.82) + 0.018
        rib_pts.append((ca * r_surf, SHAFT_Z + sa * r_surf, z_surf))
    add_swept_pipe(f"Exciter_NoseRib_{ri}", rib_pts, 0.026, MAT_SOVIET_DARK_OLIVE, segs=12, parent=static_root)

# Central Stepped Tachometer Boss + Brass Bezel + Recessed Dial + 6 Fasteners (Z = +11.86 .. +12.04)
add_cyl("Exciter_TachBossBody", 0.25, 0.21, 0.14, (0.0, SHAFT_Z, 11.91), MAT_CAST_IRON, axis="SHAFT", verts=36, parent=static_root, bevel=0.006)
add_torus("Exciter_TachBezelRing", 0.175, 0.022, (0.0, SHAFT_Z, 11.99), (0.0, 0.0, 1.0), MAT_BRASS, maj_segs=36, min_segs=10, parent=static_root)
add_cyl("Exciter_TachDialPlate", 0.155, 0.155, 0.03, (0.0, SHAFT_Z, 11.98), MAT_BAKELITE, axis="SHAFT", verts=32, parent=static_root, bevel=0.002)
add_cyl("Exciter_TachCenterCap", 0.042, 0.036, 0.045, (0.0, SHAFT_Z, 12.01), MAT_BRASS, axis="SHAFT", verts=18, parent=static_root, bevel=0.002)
for ti in range(6):
    ta = 2.0 * math.pi * float(ti) / 6.0
    add_cyl(
        f"Exciter_TachBolt_{ti}",
        0.012,
        0.012,
        0.036,
        (math.cos(ta) * 0.224, SHAFT_Z + math.sin(ta) * 0.224, 11.965),
        MAT_BRASS,
        axis="SHAFT",
        verts=6,
        parent=static_root,
        bevel=0.002,
    )

# Flared Concave Cast-Iron Saddle Cradle (hugs bottom arc of r = 0.885m cylinder!)
saddle_prof = [(-1.24, 0.22), (1.24, 0.22), (1.16, 0.36), (0.86, 0.92)]
for si in range(17):
    ang = math.radians(-38.0 - 104.0 * float(si) / 16.0)  # -38 deg (East) -> -142 deg (West)
    sx = math.cos(ang) * (EXC_R + 0.004)
    sy = SHAFT_Z + math.sin(ang) * (EXC_R + 0.004)
    saddle_prof.append((sx, sy))
saddle_prof.extend([(-0.86, 0.92), (-1.16, 0.36)])
add_extruded_profile("Exciter_SaddleCradle", saddle_prof, 9.96, 11.28, MAT_CAST_IRON, parent=static_root, bevel=0.008)

# 4 Curved-Edge Saddle Gusset Webs per side
for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    for gi, gz in enumerate((10.04, 10.42, 10.82, 11.20)):
        g_prof = [
            (sign * 0.84, 0.24),
            (sign * 1.24, 0.24),
            (sign * 1.04, 0.44),
            (sign * 0.88, 0.72),
            (sign * 0.80, 1.02),
        ]
        if sign < 0.0:
            g_prof = list(reversed(g_prof))
        add_extruded_profile(f"Exciter_SaddleGusset_{s_tag}_{gi}", g_prof, gz - 0.035, gz + 0.035, MAT_DARK_STEEL, parent=static_root, bevel=0.004)

# 4 Brass-Bezeled Circular Inspection Portholes (2 East, 2 West at -16 deg on barrel arc)
for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    p_ang = math.radians(-16.0)
    nx = sign * math.cos(p_ang)
    ny = math.sin(p_ang)
    for pi, pz in enumerate((10.28, 10.96)):
        px = nx * EXC_R
        py = SHAFT_Z + ny * EXC_R
        dir_g = (nx, ny, 0.0)
        add_radial_cyl(f"Exciter_PortholeBoss_{s_tag}_{pi}", 0.175, 0.165, 0.075, (px + nx * 0.01, py + ny * 0.01, pz), dir_g, MAT_CAST_IRON, verts=28, parent=static_root, bevel=0.004)
        add_torus(f"Exciter_PortholeBezel_{s_tag}_{pi}", 0.142, 0.020, (px + nx * 0.052, py + ny * 0.052, pz), dir_g, MAT_BRASS, maj_segs=28, min_segs=10, parent=static_root)
        add_radial_cyl(f"Exciter_PortholeGlass_{s_tag}_{pi}", 0.124, 0.124, 0.024, (px + nx * 0.048, py + ny * 0.048, pz), dir_g, MAT_DARK_STEEL, verts=24, parent=static_root, bevel=0.002)

# Curved Wrap-Around Ventilation Louvers hugging the barrel arc (+12 deg .. +48 deg)
for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    if sign > 0.0:
        a0, a1 = 12.0, 48.0
    else:
        a0, a1 = 132.0, 168.0
    add_curved_arc_strip(
        f"Exciter_LouverRecess_{s_tag}",
        0.0,
        SHAFT_Z,
        10.12,
        11.12,
        EXC_R - 0.005,
        EXC_R + 0.016,
        a0,
        a1,
        12,
        MAT_LOUVER_RECESS,
        parent=static_root,
        bevel=0.002,
    )
    add_curved_arc_strip(
        f"Exciter_LouverTrimFore_{s_tag}",
        0.0,
        SHAFT_Z,
        11.11,
        11.16,
        EXC_R - 0.005,
        EXC_R + 0.036,
        a0 - 2.0,
        a1 + 2.0,
        12,
        MAT_SOVIET_DARK_OLIVE,
        parent=static_root,
        bevel=0.002,
    )
    add_curved_arc_strip(
        f"Exciter_LouverTrimAft_{s_tag}",
        0.0,
        SHAFT_Z,
        10.08,
        10.13,
        EXC_R - 0.005,
        EXC_R + 0.036,
        a0 - 2.0,
        a1 + 2.0,
        12,
        MAT_SOVIET_DARK_OLIVE,
        parent=static_root,
        bevel=0.002,
    )
    for li in range(7):
        la0 = a0 + 2.0 + li * 4.8
        la1 = la0 + 2.4
        add_curved_arc_strip(
            f"Exciter_LouverBlade_{s_tag}_{li}",
            0.0,
            SHAFT_Z,
            10.16,
            11.08,
            EXC_R + 0.006,
            EXC_R + 0.042,
            la0,
            la1,
            6,
            MAT_CAST_IRON,
            tilt_deg=18.0,
            parent=static_root,
            bevel=0.0015,
        )

# Low-Profile Top Cylindrical Excitation Conduit Saddle + Twin Swept Conduits into Stator
add_cyl("Exciter_TopConduitDome", 0.24, 0.20, 0.14, (0.0, SHAFT_Z + EXC_R - 0.02, EXC_ZC), MAT_SOVIET_DARK_OLIVE, axis="Z_UP", verts=28, parent=static_root, bevel=0.005)
for s_tag, cx_off in (("W", -0.10), ("E", 0.10)):
    add_swept_pipe(
        f"Exciter_ExcitationConduit_{s_tag}",
        [(cx_off, SHAFT_Z + EXC_R + 0.02, EXC_ZC - 0.14), (cx_off, SHAFT_Z + EXC_R + 0.08, 9.75), (cx_off, SHAFT_Z + 1.02, 9.20), (cx_off, SHAFT_Z + 1.02, 8.98)],
        0.042,
        MAT_DARK_STEEL,
        segs=14,
        parent=static_root,
    )
    add_cyl(f"Exciter_ConduitFlange_{s_tag}", 0.070, 0.070, 0.05, (cx_off, SHAFT_Z + 1.02, 9.02), MAT_BRASS, axis="SHAFT", verts=14, parent=static_root, bevel=0.002)


# ============================================================================
# 2. 3000 RPM HYDROGEN-COOLED GENERATOR STATOR (ТВВ-500-2) — Z = +4.65 .. +9.00
# ============================================================================
STATOR_Z0 = 4.65
STATOR_Z1 = 9.00
STATOR_ZC = (STATOR_Z0 + STATOR_Z1) * 0.5  # +6.825
STATOR_LEN = STATOR_Z1 - STATOR_Z0  # 4.35m

# Main 48-segment cylindrical Soviet Olive stator barrel + lower structural cradle skirt
add_cyl("Generator_StatorBarrel", 1.32, 1.32, STATOR_LEN, (0.0, SHAFT_Z, STATOR_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.010)
add_box("Generator_LowerCradleBase", (3.12, 1.02, STATOR_LEN - 0.18), (0.0, 0.73, STATOR_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.012)
add_box("Generator_HorizontalMidFlange", (3.34, 0.16, STATOR_LEN - 0.10), (0.0, 1.18, STATOR_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.008)

# 7 Heavy welded circumferential stiffening ribs along stator barrel
for ri in range(7):
    rz = STATOR_Z0 + 0.32 + ri * ((STATOR_LEN - 0.64) / 6.0)
    add_cyl(f"Generator_StiffenerRib_{ri}", 1.41, 1.41, 0.11, (0.0, SHAFT_Z, rz), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.006)

# Fore & Aft bolted end-shield domes + hydrogen shaft-seal glands
for tag, ez, sgn in (("Fore", STATOR_Z1, 1.0), ("Aft", STATOR_Z0, -1.0)):
    add_cyl(f"Generator_EndShield_{tag}", 1.26, 1.12, 0.24, (0.0, SHAFT_Z, ez + sgn * 0.10), MAT_CAST_IRON, axis="SHAFT", verts=48, parent=static_root, bevel=0.008)
    add_cyl(f"Generator_EndFlangeRing_{tag}", 1.38, 1.38, 0.09, (0.0, SHAFT_Z, ez), MAT_DARK_STEEL, axis="SHAFT", verts=48, parent=static_root, bevel=0.005)
    add_cyl(f"Generator_H2ShaftGland_{tag}", 0.56, 0.50, 0.24, (0.0, SHAFT_Z, ez + sgn * 0.24), MAT_DARK_STEEL, axis="SHAFT", verts=32, parent=static_root, bevel=0.005)

# 4 Cylindrical Vertical Hydrogen Heat-Exchanger Drums (ZERO shoeboxes! Z = +5.80 & +7.85)
for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    for c_idx, cz in enumerate((7.85, 5.80)):
        cx = sign * 1.46
        drum_r = 0.40
        # Bolted cast-iron base flange seated cleanly on mid-flange (Y = 1.26)
        add_cyl(f"Generator_H2CoolerBaseFlange_{s_tag}_{c_idx}", 0.46, 0.46, 0.08, (cx, 1.24, cz), MAT_CAST_IRON, axis="Z_UP", verts=40, parent=static_root, bevel=0.005)
        # Main vertical cylindrical pressure-vessel drum (Y = 1.28 .. 2.44)
        add_cyl(f"Generator_H2CoolerDrum_{s_tag}_{c_idx}", drum_r, drum_r, 1.16, (cx, 1.86, cz), MAT_SOVIET_DARK_OLIVE, axis="Z_UP", verts=40, parent=static_root, bevel=0.006)
        # Upper collar flange + 12-hex-bolt collar ring
        add_cyl(f"Generator_H2CoolerTopFlange_{s_tag}_{c_idx}", 0.45, 0.45, 0.075, (cx, 2.45, cz), MAT_DARK_STEEL, axis="Z_UP", verts=40, parent=static_root, bevel=0.005)
        for bi in range(12):
            ba = 2.0 * math.pi * float(bi) / 12.0
            add_cyl(
                f"Generator_H2CoolerBolt_{s_tag}_{c_idx}_{bi}",
                0.017,
                0.017,
                0.048,
                (cx + math.cos(ba) * 0.422, 2.495, cz + math.sin(ba) * 0.422),
                MAT_BRASS,
                axis="Z_UP",
                verts=6,
                parent=static_root,
                bevel=0.002,
            )
        # Smooth Revolved Ellipsoidal Domed Top Bonnet (40 radial x 12 rings) + brass vent boss
        h2_dome_prof = []
        for di in range(13):
            t = (math.pi * 0.5) * float(di) / 12.0
            h2_dome_prof.append((drum_r * math.cos(t), 0.22 * math.sin(t)))
        add_revolved_dome_z_up(f"Generator_H2CoolerDome_{s_tag}_{c_idx}", cx, cz, 2.48, h2_dome_prof, MAT_SOVIET_DARK_OLIVE, radial_segs=40, parent=static_root)
        add_cyl(f"Generator_H2CoolerBleed_{s_tag}_{c_idx}", 0.062, 0.052, 0.08, (cx, 2.71, cz), MAT_BRASS, axis="Z_UP", verts=16, parent=static_root, bevel=0.003)

        # Twin bolted horizontal crossover pipe stubs into Stator Barrel
        for stub_i, sy in enumerate((1.50, 2.18)):
            stub_cx = sign * 1.16
            add_cyl(f"Generator_H2CoolerStub_{s_tag}_{c_idx}_{stub_i}", 0.15, 0.15, 0.42, (stub_cx, sy, cz), MAT_CAST_IRON, axis="X_SIDE", verts=24, parent=static_root, bevel=0.004)
            add_cyl(f"Generator_H2CoolerStubFlange_{s_tag}_{c_idx}_{stub_i}", 0.20, 0.20, 0.06, (sign * 1.04, sy, cz), MAT_DARK_STEEL, axis="X_SIDE", verts=24, parent=static_root, bevel=0.003)

        # Curved recessed dark finned radiator grille wrapping the outer drum arc
        a0, a1 = (-46.0, 46.0) if sign > 0.0 else (134.0, 226.0)
        add_curved_vert_arc_fin(
            f"Generator_H2CoolerGrilleBack_{s_tag}_{c_idx}",
            cx,
            cz,
            1.40,
            2.30,
            drum_r - 0.004,
            drum_r + 0.012,
            a0,
            a1,
            12,
            MAT_LOUVER_RECESS,
            parent=static_root,
            bevel=0.002,
        )
        for fi in range(9):
            fy = 1.46 + fi * 0.095
            add_curved_vert_arc_fin(
                f"Generator_H2CoolerFin_{s_tag}_{c_idx}_{fi}",
                cx,
                cz,
                fy - 0.012,
                fy + 0.012,
                drum_r + 0.004,
                drum_r + 0.032,
                a0 + 2.0,
                a1 - 2.0,
                12,
                MAT_CAST_IRON,
                parent=static_root,
                bevel=0.0015,
            )

    # 6 Heavy Anchored Baseplate Gusset Brackets per side tying stator cradle into bedplate
    for gi in range(6):
        gz = STATOR_Z0 + 0.38 + gi * ((STATOR_LEN - 0.76) / 5.0)
        add_gusset_triangle(
            f"Generator_BaseGusset_{s_tag}_{gi}",
            sign * 1.46,
            sign * 1.80,
            0.24,
            1.14,
            gz,
            0.09,
            MAT_CAST_IRON,
            parent=static_root,
        )

    # Bolted 3-Phase Copper Terminal Bus-Bar Enclosure + Ceramic Standoffs + Copper Bars
    bx = sign * 1.66
    add_box(f"Generator_BusbarHood_{s_tag}", (0.46, 0.56, 1.10), (bx, 0.94, STATOR_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.008)
    for ph in (-1, 0, 1):
        pz = STATOR_ZC + ph * 0.28
        add_cyl(f"Generator_CeramicStandoff_{s_tag}_{ph+1}", 0.068, 0.068, 0.22, (bx + sign * 0.14, 0.72, pz), MAT_CERAMIC, axis="Z_UP", verts=18, parent=static_root, bevel=0.004)
        add_box(f"Generator_CopperBusbar_{s_tag}_{ph+1}", (0.045, 0.66, 0.10), (bx + sign * 0.14, 0.38, pz), MAT_COPPER_BUS, parent=static_root, bevel=0.003)
        add_cyl(f"Generator_BusFloorCollar_{s_tag}_{ph+1}", 0.085, 0.085, 0.07, (bx + sign * 0.14, 0.035, pz), MAT_CAST_IRON, axis="Z_UP", verts=16, parent=static_root, bevel=0.003)

# East-Flank Brushed Aluminum Nameplate Backing Plaque (fits cleanly in bay between H2 cooler drums!)
add_box("Generator_EastPlaqueFrame", (0.06, 0.42, 0.96), (1.46, 1.72, STATOR_ZC), MAT_BRASS, parent=static_root, bevel=0.005)
add_box("Generator_EastPlaquePlate", (0.03, 0.34, 0.88), (1.49, 1.72, STATOR_ZC), MAT_ALUMINUM_PLAQUE, parent=static_root, bevel=0.003)

# Top Stator Crown Beacon Mounting Plinth + 4 Forged Lifting Trunnions
add_box("Generator_CrownTurretBase", (0.96, 0.34, 1.18), (0.0, 2.98, STATOR_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.010)
add_box("Generator_CrownBeaconPad", (0.64, 0.08, 0.64), (0.0, 3.18, STATOR_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.006)
for tx in (-1.16, 1.16):
    for tz in (5.25, 8.40):
        add_cyl(f"Generator_LiftTrunnion_{tx:.1f}_{tz:.1f}", 0.13, 0.11, 0.34, (tx, 2.52, tz), MAT_CAST_IRON, axis="X_SIDE", verts=20, parent=static_root, bevel=0.005)


# ============================================================================
# 3. TWO DOUBLE-FLOW LOW-PRESSURE ARCHED BARREL CASINGS (ЦНД-1 & ЦНД-2)
# ============================================================================
def build_lp_arched_casing(stage_idx, z_aft, z_fore):
    """Build iconic RBMK K-500 double-flow arched LP barrel casing with split-flange bolting ledges."""
    zc = (z_aft + z_fore) * 0.5
    length = z_fore - z_aft

    lower_prof = [
        (-1.86, 0.00),
        (1.86, 0.00),
        (1.86, 0.24),
        (1.74, 1.44),
        (-1.74, 1.44),
        (-1.86, 0.24),
    ]
    add_extruded_profile(f"LP{stage_idx}_LowerExhaustSkirt", lower_prof, z_aft, z_fore, MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.012)

    add_box(f"LP{stage_idx}_SplitFlangeLower", (4.16, 0.10, length + 0.12), (0.0, 1.49, zc), MAT_CAST_IRON, parent=static_root, bevel=0.006)
    add_box(f"LP{stage_idx}_SplitFlangeUpper", (4.16, 0.10, length + 0.12), (0.0, 1.61, zc), MAT_SOVIET_OLIVE, parent=static_root, bevel=0.006)

    # Smooth 24-step arched barrel hood
    upper_prof = [(-1.78, 1.66), (1.78, 1.66)]
    arch_steps = 24
    for si in range(arch_steps + 1):
        ang = math.pi * float(si) / float(arch_steps)
        ax = math.cos(ang) * 1.76
        ay = min(1.66 + math.sin(ang) * 1.56, 3.16)
        upper_prof.append((ax, ay))
    add_extruded_profile(f"LP{stage_idx}_UpperArchedHood", upper_prof, z_aft + 0.06, z_fore - 0.06, MAT_SOVIET_OLIVE, parent=static_root, bevel=0.012)

    for end_tag, ez in (("Fore", z_fore), ("Aft", z_aft)):
        add_cyl(f"LP{stage_idx}_ShaftGland_{end_tag}", 0.56, 0.50, 0.24, (0.0, SHAFT_Z, ez), MAT_CAST_IRON, axis="SHAFT", verts=32, parent=static_root, bevel=0.006)

    rib_prof = [(-1.89, 1.66), (1.89, 1.66)]
    for si in range(arch_steps + 1):
        ang = math.pi * float(si) / float(arch_steps)
        rx = math.cos(ang) * 1.88
        ry = min(1.66 + math.sin(ang) * 1.68, 3.28)
        rib_prof.append((rx, ry))
    for ri in range(5):
        rz = z_aft + 0.45 + ri * ((length - 0.90) / 4.0)
        add_extruded_profile(f"LP{stage_idx}_StiffeningArch_{ri}", rib_prof, rz - 0.07, rz + 0.07, MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.005)

    add_box(f"LP{stage_idx}_CrownSpine", (0.48, 0.18, length - 0.24), (0.0, 3.24, zc), MAT_DARK_STEEL, parent=static_root, bevel=0.006)

    for tx in (-1.62, 1.62):
        for tz in (z_aft + 0.85, z_fore - 0.85):
            add_cyl(f"LP{stage_idx}_TrunnionPad_{tx:.1f}_{tz:.1f}", 0.22, 0.22, 0.14, (tx, 2.52, tz), MAT_DARK_STEEL, axis="X_SIDE", verts=20, parent=static_root, bevel=0.004)
            add_cyl(f"LP{stage_idx}_TrunnionPin_{tx:.1f}_{tz:.1f}", 0.12, 0.11, 0.36, (tx + (0.16 if tx > 0 else -0.16), 2.52, tz), MAT_CAST_IRON, axis="X_SIDE", verts=20, parent=static_root, bevel=0.005)

    for s_tag, sign in (("W", -1.0), ("E", 1.0)):
        for hi, hz in enumerate((z_aft + 1.25, z_fore - 1.25)):
            hx = sign * 1.82
            add_cyl(f"LP{stage_idx}_HatchCollar_{s_tag}_{hi}", 0.38, 0.38, 0.10, (hx, 0.84, hz), MAT_CAST_IRON, axis="X_SIDE", verts=28, parent=static_root, bevel=0.005)
            add_cyl(f"LP{stage_idx}_HatchLid_{s_tag}_{hi}", 0.31, 0.28, 0.08, (hx + sign * 0.06, 0.84, hz), MAT_SOVIET_OLIVE, axis="X_SIDE", verts=28, parent=static_root, bevel=0.005)
            add_box(f"LP{stage_idx}_HatchClampBar_{s_tag}_{hi}", (0.05, 0.06, 0.56), (hx + sign * 0.11, 0.84, hz), MAT_BRASS, parent=static_root, bevel=0.003)

        for bi in range(5):
            bz = z_aft + 0.45 + bi * ((length - 0.90) / 4.0)
            add_gusset_triangle(
                f"LP{stage_idx}_SkirtGusset_{s_tag}_{bi}",
                sign * 1.72,
                sign * 2.04,
                0.24,
                1.44,
                bz,
                0.08,
                MAT_CAST_IRON,
                parent=static_root,
            )

    for s_tag, sign in (("W", -1.0), ("E", 1.0)):
        add_cyl(f"LP{stage_idx}_SteamAdmissionNeck_{s_tag}", 0.44, 0.40, 0.42, (sign * 1.15, 3.06, zc), MAT_CAST_IRON, axis="Z_UP", verts=28, parent=static_root, bevel=0.006)
        add_cyl(f"LP{stage_idx}_SteamAdmissionFlange_{s_tag}", 0.52, 0.52, 0.10, (sign * 1.15, 3.28, zc), MAT_ALARM_RED, axis="Z_UP", verts=28, parent=static_root, bevel=0.005)


build_lp_arched_casing(1, -1.40, 3.10)
build_lp_arched_casing(2, -11.90, -7.40)


# ============================================================================
# 4. HIGH-PRESSURE CYLINDER (ЦВД) + STOP VALVE CHESTS + OVERHEAD CROSSOVER DUCTS
# ============================================================================
HP_Z0 = -6.15
HP_Z1 = -2.65
HP_ZC = (HP_Z0 + HP_Z1) * 0.5  # -4.40
HP_LEN = HP_Z1 - HP_Z0  # 3.50m

add_cyl("HP_ForgedBarrel", 1.04, 1.04, HP_LEN, (0.0, SHAFT_Z, HP_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.010)
add_box("HP_LowerExhaustCradle", (2.36, 1.16, HP_LEN - 0.25), (0.0, 0.80, HP_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.012)
add_box("HP_SplitFlangeLower", (3.20, 0.12, HP_LEN + 0.10), (0.0, 1.48, HP_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.006)
add_box("HP_SplitFlangeUpper", (3.20, 0.12, HP_LEN + 0.10), (0.0, 1.62, HP_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.006)

for hi in range(4):
    hz = HP_Z0 + 0.45 + hi * ((HP_LEN - 0.90) / 3.0)
    add_cyl(f"HP_ForgedBand_{hi}", 1.13, 1.13, 0.14, (0.0, SHAFT_Z, hz), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=48, parent=static_root, bevel=0.006)

for tag, ez in (("Fore", HP_Z1), ("Aft", HP_Z0)):
    add_cyl(f"HP_ShaftGland_{tag}", 0.52, 0.46, 0.22, (0.0, SHAFT_Z, ez), MAT_CAST_IRON, axis="SHAFT", verts=32, parent=static_root, bevel=0.005)

for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    for vi, vz in enumerate((-3.60, -5.20)):
        vx = sign * 1.88
        add_cyl(f"HP_ValveFloorCollar_{s_tag}_{vi}", 0.34, 0.34, 0.10, (vx, 0.05, vz), MAT_CAST_IRON, axis="Z_UP", verts=22, parent=static_root, bevel=0.005)
        add_cyl(f"HP_ValveSteamLeg_{s_tag}_{vi}", 0.24, 0.24, 1.25, (vx, 0.72, vz), MAT_THERMAL_FOIL, axis="Z_UP", verts=24, parent=static_root, bevel=0.004)
        add_cyl(f"HP_ValveChestBody_{s_tag}_{vi}", 0.32, 0.32, 0.72, (vx, 1.56, vz), MAT_CAST_IRON, axis="Z_UP", verts=24, parent=static_root, bevel=0.006)
        add_cyl(f"HP_ValveChestFlange_{s_tag}_{vi}", 0.40, 0.40, 0.09, (vx, 1.94, vz), MAT_ALARM_RED, axis="Z_UP", verts=24, parent=static_root, bevel=0.004)
        add_cyl(f"HP_ValveBonnet_{s_tag}_{vi}", 0.22, 0.14, 0.36, (vx, 2.16, vz), MAT_DARK_STEEL, axis="Z_UP", verts=22, parent=static_root, bevel=0.005)
        add_cyl(f"HP_ValveStem_{s_tag}_{vi}", 0.035, 0.035, 0.26, (vx, 2.42, vz), MAT_BRASS, axis="Z_UP", verts=12, parent=static_root, bevel=0.002)
        add_cyl(f"HP_ValveWheel_{s_tag}_{vi}", 0.24, 0.24, 0.045, (vx, 2.55, vz), MAT_ALARM_RED, axis="Z_UP", verts=24, parent=static_root, bevel=0.004)
        add_cyl(f"HP_ValveNeck_{s_tag}_{vi}", 0.22, 0.22, 0.85, (sign * 1.42, 1.56, vz), MAT_CAST_IRON, axis="X_SIDE", verts=22, parent=static_root, bevel=0.004)

for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    cx = sign * 1.15
    add_cyl(f"HP_TopExhaustCollar_{s_tag}", 0.42, 0.42, 0.36, (sign * 0.72, 2.56, HP_ZC), MAT_CAST_IRON, axis="Z_UP", verts=28, parent=static_root, bevel=0.006)
    add_cyl(f"HP_TopExhaustFlange_{s_tag}", 0.50, 0.50, 0.10, (sign * 0.72, 2.76, HP_ZC), MAT_ALARM_RED, axis="Z_UP", verts=28, parent=static_root, bevel=0.005)

    fore_spine = [
        (sign * 0.72, 2.76, -4.40),
        (sign * 0.92, 3.55, -4.10),
        (cx, 3.92, -3.35),
        (cx, 3.96, -1.75),
        (cx, 3.92, -0.15),
        (cx, 3.68, 0.62),
        (cx, 3.26, 0.85),
    ]
    add_swept_pipe(f"CrossoverDuct_Fore_{s_tag}", fore_spine, 0.33, MAT_THERMAL_FOIL, segs=24, parent=static_root)
    add_cyl(f"CrossoverBellows_Fore_{s_tag}", 0.42, 0.42, 0.32, (cx, 3.96, -1.75), MAT_ALARM_RED, axis="SHAFT", verts=28, parent=static_root, bevel=0.005)
    add_cyl(f"CrossoverClamp_ForeA_{s_tag}", 0.39, 0.39, 0.10, (cx, 3.95, -2.55), MAT_DARK_STEEL, axis="SHAFT", verts=24, parent=static_root, bevel=0.004)
    add_cyl(f"CrossoverClamp_ForeB_{s_tag}", 0.39, 0.39, 0.10, (cx, 3.95, -0.95), MAT_DARK_STEEL, axis="SHAFT", verts=24, parent=static_root, bevel=0.004)

    aft_spine = [
        (sign * 0.72, 2.76, -4.40),
        (sign * 0.92, 3.55, -4.70),
        (cx, 3.92, -5.45),
        (cx, 3.96, -7.05),
        (cx, 3.92, -8.65),
        (cx, 3.68, -9.42),
        (cx, 3.26, -9.65),
    ]
    add_swept_pipe(f"CrossoverDuct_Aft_{s_tag}", aft_spine, 0.33, MAT_THERMAL_FOIL, segs=24, parent=static_root)
    add_cyl(f"CrossoverBellows_Aft_{s_tag}", 0.42, 0.42, 0.32, (cx, 3.96, -7.05), MAT_ALARM_RED, axis="SHAFT", verts=28, parent=static_root, bevel=0.005)
    add_cyl(f"CrossoverClamp_AftA_{s_tag}", 0.39, 0.39, 0.10, (cx, 3.95, -6.25), MAT_DARK_STEEL, axis="SHAFT", verts=24, parent=static_root, bevel=0.004)
    add_cyl(f"CrossoverClamp_AftB_{s_tag}", 0.39, 0.39, 0.10, (cx, 3.95, -7.85), MAT_DARK_STEEL, axis="SHAFT", verts=24, parent=static_root, bevel=0.004)


# ============================================================================
# 5. AFT THRUST BEARING & TURNING-GEAR HOUSING (ВАЛОПОВОРОТНОЕ) — Z = -13.10..-11.90
# ============================================================================
add_box("Aft_ThrustPedestal", (1.62, 1.48, 1.12), (0.0, 0.96, -12.48), MAT_CAST_IRON, parent=static_root, bevel=0.012)
add_cyl("Aft_ThrustDome", 0.62, 0.56, 1.08, (0.0, SHAFT_Z, -12.48), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=32, parent=static_root, bevel=0.008)
add_box("Aft_TurningGearReducer", (0.72, 0.78, 0.78), (1.12, 1.24, -12.48), MAT_CAST_IRON, parent=static_root, bevel=0.008)
add_cyl("Aft_BarringMotor", 0.30, 0.30, 0.88, (1.18, 1.32, -11.75), MAT_SOVIET_OLIVE, axis="SHAFT", verts=24, parent=static_root, bevel=0.006)


# ============================================================================
# 6. FOUR EXPOSED SPLIT CAST-IRON BEARING PEDESTALS + 50Hz VIBRATING CAPS
# ============================================================================
BEARING_Z_LIST = [9.42, 3.90, -2.02, -6.78]

for bi, bz in enumerate(BEARING_Z_LIST):
    ped_w = 1.52 if bi > 0 else 1.36
    ped_l = 0.68
    add_box(f"BearingPedestal_Base_{bi}", (ped_w, 1.32, ped_l), (0.0, 0.88, bz), MAT_CAST_IRON, parent=static_root, bevel=0.010)
    add_box(f"BearingPedestal_FootFlange_{bi}", (ped_w + 0.22, 0.14, ped_l + 0.18), (0.0, 0.27, bz), MAT_DARK_STEEL, parent=static_root, bevel=0.006)
    for side_s in (-1.0, 1.0):
        ox = side_s * (ped_w * 0.5 + 0.14)
        add_cyl(f"Bearing_OilPipe_{bi}_{int(side_s)}", 0.055, 0.055, 1.18, (ox, 0.62, bz), MAT_BRASS, axis="Z_UP", verts=14, parent=static_root, bevel=0.003)
        add_cyl(f"Bearing_OilFlange_{bi}_{int(side_s)}", 0.10, 0.10, 0.06, (ox, 0.05, bz), MAT_BRASS, axis="Z_UP", verts=14, parent=static_root, bevel=0.002)
    add_cyl(f"Bearing_OilSightGlass_{bi}", 0.075, 0.075, 0.12, (ped_w * 0.5 + 0.04, 1.16, bz), MAT_BRASS, axis="X_SIDE", verts=16, parent=static_root, bevel=0.003)

    cap_empty = bpy.data.objects.new(f"BearingCap_{bi}", None)
    col.objects.link(cap_empty)
    cap_empty.location = Vector((0.0, gz_to_by(bz), SHAFT_Z))
    cap_empty.parent = caps_root

    cap_r = 0.42 if bi > 0 else 0.36
    mesh_cap = bpy.data.meshes.new(f"BearingCapArch_{bi}")
    bm = bmesh.new()
    arch_pts = [(-cap_r - 0.14, 0.0), (cap_r + 0.14, 0.0), (cap_r + 0.14, 0.12)]
    for si in range(21):
        ang = math.pi * float(si) / 20.0
        arch_pts.append((math.cos(ang) * cap_r, 0.06 + math.sin(ang) * cap_r))
    arch_pts.append((-cap_r - 0.14, 0.12))
    r0 = [bm.verts.new((px, -ped_l * 0.48, pz)) for (px, pz) in arch_pts]
    r1 = [bm.verts.new((px, ped_l * 0.48, pz)) for (px, pz) in arch_pts]
    n = len(arch_pts)
    for k in range(n):
        nk = (k + 1) % n
        bm.faces.new((r0[k], r0[nk], r1[nk], r1[k]))
    bm.faces.new(list(reversed(r0)))
    bm.faces.new(r1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh_cap)
    bm.free()
    obj_cap = bpy.data.objects.new(f"BearingCapArch_{bi}", mesh_cap)
    col.objects.link(obj_cap)
    obj_cap.parent = cap_empty
    finalize_obj(obj_cap, MAT_SOVIET_DARK_OLIVE, bevel_width=0.006)

    add_cyl(f"BearingCap_TempBoss_{bi}", 0.065, 0.055, 0.12, (0.0, 0.48, 0.0), MAT_BRASS, axis="Z_UP", verts=14, parent=cap_empty, bevel=0.003)
    for nx in (-cap_r - 0.08, cap_r + 0.08):
        for nz in (-0.20, 0.20):
            add_cyl(f"BearingCap_Bolt_{bi}_{nx:.2f}_{nz:.2f}", 0.042, 0.042, 0.08, (nx, 0.15, nz), MAT_POLISHED_STEEL, axis="Z_UP", verts=6, parent=cap_empty, bevel=0.003)


# ============================================================================
# 7. COAXIAL 3000 RPM POLISHED-STEEL ROTATING ROTOR SHAFT & FLANGED COUPLINGS
# ============================================================================
SHAFT_SPANS = [
    ("Shaft_ExciterGen", 9.00, 9.85, 0.18),
    ("Shaft_GenLP1", 3.10, 4.65, 0.23),
    ("Shaft_LP1HP", -2.65, -1.40, 0.22),
    ("Shaft_HPLP2", -7.40, -6.15, 0.22),
]
for sname, z_a, z_b, srad in SHAFT_SPANS:
    zc = (z_a + z_b) * 0.5
    slen = z_b - z_a
    add_cyl(sname, srad, srad, slen, (0.0, 0.0, zc), MAT_POLISHED_STEEL, axis="SHAFT", verts=32, parent=rotor_root, bevel=0.003)
    add_box(f"{sname}_KeywayBar", (0.055, 0.045, slen * 0.85), (0.0, srad + 0.01, zc), MAT_DARK_STEEL, parent=rotor_root, bevel=0.002)

COUPLING_Z_LIST = [
    (9.18, 0.34),
    (4.32, 0.43),
    (-1.62, 0.42),
    (-6.38, 0.42),
]
for ci, (cz, crad) in enumerate(COUPLING_Z_LIST):
    add_cyl(f"Coupling_DiscA_{ci}", crad, crad, 0.085, (0.0, 0.0, cz + 0.055), MAT_POLISHED_STEEL, axis="SHAFT", verts=32, parent=rotor_root, bevel=0.005)
    add_cyl(f"Coupling_DiscB_{ci}", crad, crad, 0.085, (0.0, 0.0, cz - 0.055), MAT_DARK_STEEL, axis="SHAFT", verts=32, parent=rotor_root, bevel=0.005)
    bolt_r = crad * 0.78
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        bx = math.cos(ang) * bolt_r
        by_up = math.sin(ang) * bolt_r
        add_cyl(f"Coupling_Bolt_{ci}_{bi}", 0.028, 0.028, 0.24, (bx, by_up, cz), MAT_BRASS, axis="SHAFT", verts=6, parent=rotor_root, bevel=0.002)


# ============================================================================
# 8. TUBULAR STEEL PERIMETER SAFETY RAILINGS
# ============================================================================
RAIL_X = 3.24
RAIL_Z_FORE = 13.45
RAIL_Z_AFT = -13.65
RAIL_LEN = RAIL_Z_FORE - RAIL_Z_AFT
RAIL_ZC = (RAIL_Z_FORE + RAIL_Z_AFT) * 0.5

for s_tag, sign in (("W", -1.0), ("E", 1.0)):
    rx = sign * RAIL_X
    add_cyl(f"SafetyRail_Top_{s_tag}", 0.024, 0.024, RAIL_LEN, (rx, 1.06, RAIL_ZC), MAT_HAZARD_YELLOW, axis="SHAFT", verts=12, parent=rails_root, bevel=0.0)
    add_cyl(f"SafetyRail_Mid_{s_tag}", 0.020, 0.020, RAIL_LEN, (rx, 0.56, RAIL_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=12, parent=rails_root, bevel=0.0)
    add_box(f"SafetyRail_Kickplate_{s_tag}", (0.028, 0.14, RAIL_LEN), (rx, 0.07, RAIL_ZC), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.003)

    n_posts = 13
    for pi in range(n_posts):
        pz = RAIL_Z_AFT + pi * (RAIL_LEN / float(n_posts - 1))
        add_box(f"SafetyRail_Base_{s_tag}_{pi}", (0.14, 0.026, 0.14), (rx, 0.013, pz), MAT_CAST_IRON, parent=rails_root, bevel=0.003)
        add_cyl(f"SafetyRail_Post_{s_tag}_{pi}", 0.024, 0.024, 1.06, (rx, 0.54, pz), MAT_DARK_STEEL, axis="Z_UP", verts=10, parent=rails_root, bevel=0.0)

    ret_w = RAIL_X - 1.18
    ret_cx = sign * (1.18 + ret_w * 0.5)
    add_cyl(f"SafetyRail_ForeTop_{s_tag}", 0.024, 0.024, ret_w, (ret_cx, 1.06, RAIL_Z_FORE), MAT_HAZARD_YELLOW, axis="X_SIDE", verts=12, parent=rails_root, bevel=0.0)
    add_cyl(f"SafetyRail_ForeMid_{s_tag}", 0.020, 0.020, ret_w, (ret_cx, 0.56, RAIL_Z_FORE), MAT_SOVIET_OLIVE, axis="X_SIDE", verts=12, parent=rails_root, bevel=0.0)
    add_box(f"SafetyRail_ForeKick_{s_tag}", (ret_w, 0.14, 0.028), (ret_cx, 0.07, RAIL_Z_FORE), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.003)
    add_box(f"SafetyRail_GateBase_{s_tag}", (0.14, 0.026, 0.14), (sign * 1.18, 0.013, RAIL_Z_FORE), MAT_CAST_IRON, parent=rails_root, bevel=0.003)
    add_cyl(f"SafetyRail_GatePost_{s_tag}", 0.026, 0.026, 1.08, (sign * 1.18, 0.54, RAIL_Z_FORE), MAT_DARK_STEEL, axis="Z_UP", verts=10, parent=rails_root, bevel=0.0)

add_cyl("SafetyRail_AftTop", 0.024, 0.024, RAIL_X * 2.0, (0.0, 1.06, RAIL_Z_AFT), MAT_HAZARD_YELLOW, axis="X_SIDE", verts=12, parent=rails_root, bevel=0.0)
add_cyl("SafetyRail_AftMid", 0.020, 0.020, RAIL_X * 2.0, (0.0, 0.56, RAIL_Z_AFT), MAT_SOVIET_OLIVE, axis="X_SIDE", verts=12, parent=rails_root, bevel=0.0)
add_box("SafetyRail_AftKick", (RAIL_X * 2.0, 0.14, 0.028), (0.0, 0.07, RAIL_Z_AFT), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.003)
for ax in (-1.55, 0.0, 1.55):
    add_box(f"SafetyRail_AftBase_{ax:.1f}", (0.14, 0.026, 0.14), (ax, 0.013, RAIL_Z_AFT), MAT_CAST_IRON, parent=rails_root, bevel=0.003)
    add_cyl(f"SafetyRail_AftPost_{ax:.1f}", 0.024, 0.024, 1.06, (ax, 0.54, RAIL_Z_AFT), MAT_DARK_STEEL, axis="Z_UP", verts=10, parent=rails_root, bevel=0.0)


# ============================================================================
# 9. DETERMINISTIC BOX UV PROJECTION (TEXCOORD_0) + TRIANGULATION (TANGENT)
# ============================================================================
def apply_modifiers_and_project_box_uvs(cube_size=1.0):
    """Apply Bevel/WeightedNormal, triangulate n-gons safely, and project cubic UVs on every mesh."""
    bpy.context.view_layer.update()
    inv_scale = 1.0 / max(cube_size, 1e-4)
    mesh_objs = [o for o in bpy.data.objects if o.type == "MESH"]
    for obj in mesh_objs:
        # Preserve WeightedNormal custom split normals while breaking n-gons (>4 verts) for glTF TANGENT export
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True

        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

        bm = bmesh.new()
        bm.from_mesh(obj.data)
        uv_layer = bm.loops.layers.uv.verify()
        for face in bm.faces:
            n = face.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for loop in face.loops:
                co = loop.vert.co
                if ax >= ay and ax >= az:
                    u, v = co.y * inv_scale, co.z * inv_scale
                elif ay >= ax and ay >= az:
                    u, v = co.x * inv_scale, co.z * inv_scale
                else:
                    u, v = co.x * inv_scale, co.y * inv_scale
                loop[uv_layer].uv = (u, v)
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()


def _join_objects(objs, target_name, parent_obj):
    """Join a non-empty list of mesh objects cleanly under parent_obj, preserving custom normals & UVs."""
    if not objs:
        return None
    bpy.context.view_layer.update()
    # Detach to world transform so parent local offsets (e.g. lectern tilt) are preserved before join
    parent_inv = parent_obj.matrix_world.inverted()
    for o in objs:
        wm = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = wm
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = target_name
    wm_final = joined.matrix_world.copy()
    joined.parent = parent_obj
    joined.matrix_world = wm_final
    return joined


def _collect_mesh_descendants(parent_obj):
    out = []
    for ch in parent_obj.children:
        if ch.type == "MESH":
            out.append(ch)
        out.extend(_collect_mesh_descendants(ch))
    return out


def merge_meshes_for_batching():
    """Batch static meshes by material slot and combine rotor/cap sub-parts into single animated meshes."""
    bpy.context.view_layer.update()
    static_meshes = _collect_mesh_descendants(static_root) + _collect_mesh_descendants(rails_root)
    by_mat = {}
    for obj in static_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)

    for mname, objs in by_mat.items():
        _join_objects(objs, f"K500_Static_{mname}", static_root)

    # Remove emptied lectern helper empties so hierarchy stays spotless
    for empty_obj in [o for o in list(bpy.data.objects) if o.type == "EMPTY" and o.name.startswith("Fore_")]:
        bpy.data.objects.remove(empty_obj, do_unlink=True)

    # Combine rotor sub-meshes into 1 multi-material mesh under K500_RotatingRotor
    rotor_meshes = _collect_mesh_descendants(rotor_root)
    _join_objects(rotor_meshes, "K500_RotorMesh", rotor_root)

    # Combine each BearingCap_0..3's sub-meshes into 1 multi-material mesh under its vibrating pivot
    for cap_idx, cap_empty in enumerate(list(caps_root.children)):
        cap_meshes = _collect_mesh_descendants(cap_empty)
        _join_objects(cap_meshes, f"CapVisualMesh_{cap_idx}", cap_empty)


def verify_glb_binary(glb_path):
    """Assert every primitive has TEXCOORD_0 + TANGENT and zero materials are doubleSided."""
    with open(glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for m in meshes:
        for pr in m.get("primitives", []):
            prim_count += 1
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    print(
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_meshes_for_batching()

os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT_PATH,
    export_format="GLB",
    export_yup=True,
    export_apply=True,
    export_texcoords=True,
    export_normals=True,
    export_tangents=True,
    export_materials="EXPORT",
)
verify_glb_binary(OUT_PATH)
print(f"[FORGE-K500] Exported {OUT_PATH} with {PART_COUNT} distinct beveled CAD parts!")
