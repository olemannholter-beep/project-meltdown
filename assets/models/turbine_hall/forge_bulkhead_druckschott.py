"""Blender 5.3 Hard-Surface CAD Forge: Hero Pressure Bulkhead (DRUCKSCHOTT / GERMODVER-84)
plus Adjacent Vertical Soviet Olive Standpipe, Bolted Crimson Flange & Cast-Iron Gate Valve.

Output: res://assets/models/turbine_hall/bulkhead_druckschott_84.glb
Coordinate convention:
  Blender X = Godot X (right)
  Blender Y = Godot -Z (into turbine hall)
  Blender Z = Godot +Y (up, floor = 0.0)
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Matrix, Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "bulkhead_druckschott_84.glb")
)

# Clear scene
bpy.ops.wm.read_factory_settings(use_empty=True)

scene = bpy.context.scene
col = scene.collection

# Materials (Sector 84 Palette — overridden with 2K Poly Haven PBR in Godot, good fallbacks here)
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


MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.80, 0.54)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.17, 0.24, 0.20, 1.0), 0.35, 0.50)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.68, 0.09, 0.08, 1.0), 0.25, 0.38)
MAT_HAZARD_YELLOW = make_mat("mat_hazard_yellow", (0.85, 0.56, 0.04, 1.0), 0.20, 0.45)
MAT_BRASS = make_mat("mat_brass", (0.72, 0.56, 0.24, 1.0), 0.92, 0.32)
MAT_RUBBER = make_mat("mat_rubber_black", (0.04, 0.04, 0.04, 1.0), 0.02, 0.78)
MAT_PLAQUE_METAL = make_mat("mat_plaque_metal", (0.14, 0.16, 0.15, 1.0), 0.75, 0.38)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.004, segments=2, smooth=True):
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


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.004):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cylinder(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.003):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=radius,
        radius2=radius,
        depth=depth,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def rounded_rect_points(half_w, half_h, radius, corner_segs=6):
    """Return 2D CCW points (x, z) of a rounded rectangle centered at (0, 0)."""
    r = min(radius, half_w * 0.9, half_h * 0.9)
    cx = half_w - r
    cz = half_h - r
    corners = [
        (cx, cz, 0.0, math.pi * 0.5),
        (-cx, cz, math.pi * 0.5, math.pi),
        (-cx, -cz, math.pi, math.pi * 1.5),
        (cx, -cz, math.pi * 1.5, math.pi * 2.0),
    ]
    pts = []
    for ox, oz, a0, a1 in corners:
        for i in range(corner_segs + 1):
            t = i / float(corner_segs)
            a = a0 + (a1 - a0) * t
            pts.append((ox + math.cos(a) * r, oz + math.sin(a) * r))
    return pts


def add_rounded_frame_ring(
    name,
    inner_hw,
    inner_hh,
    inner_r,
    outer_hw,
    outer_hh,
    outer_r,
    depth_y,
    center_y,
    center_z,
    mat,
    corner_segs=7,
    parent=None,
    bevel=0.005,
    center_x=0.0,
):
    """Build a thick solid rounded-rectangular ring extruded along Y."""
    inner_pts = rounded_rect_points(inner_hw, inner_hh, inner_r, corner_segs)
    outer_pts = rounded_rect_points(outer_hw, outer_hh, outer_r, corner_segs)
    n = len(inner_pts)
    hy = depth_y * 0.5

    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()

    v_in_f = [bm.verts.new((center_x + x, center_y + hy, center_z + z)) for (x, z) in inner_pts]
    v_in_b = [bm.verts.new((center_x + x, center_y - hy, center_z + z)) for (x, z) in inner_pts]
    v_out_f = [bm.verts.new((center_x + x, center_y + hy, center_z + z)) for (x, z) in outer_pts]
    v_out_b = [bm.verts.new((center_x + x, center_y - hy, center_z + z)) for (x, z) in outer_pts]

    for i in range(n):
        j = (i + 1) % n
        # Front face (+Y)
        bm.faces.new((v_in_f[i], v_out_f[i], v_out_f[j], v_in_f[j]))
        # Back face (-Y)
        bm.faces.new((v_out_b[i], v_in_b[i], v_in_b[j], v_out_b[j]))
        # Outer rim
        bm.faces.new((v_out_f[i], v_out_b[i], v_out_b[j], v_out_f[j]))
        # Inner throat
        bm.faces.new((v_in_b[i], v_in_f[i], v_in_f[j], v_in_b[j]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_rounded_plate(
    name,
    half_w,
    half_h,
    radius,
    depth_y,
    loc,
    mat,
    corner_segs=7,
    parent=None,
    bevel=0.005,
):
    """Build a solid rounded-rectangle slab centered at loc, thickness along Y."""
    pts = rounded_rect_points(half_w, half_h, radius, corner_segs)
    hy = depth_y * 0.5
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()

    vf = [bm.verts.new((x, hy, z)) for (x, z) in pts]
    vb = [bm.verts.new((x, -hy, z)) for (x, z) in pts]
    n = len(pts)

    bm.faces.new(vf)
    bm.faces.new(list(reversed(vb)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((vf[i], vb[i], vb[j], vf[j]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_torus_ring(name, major_r, minor_r, loc, rot, mat, major_segs=32, minor_segs=12, parent=None):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for i in range(major_segs):
        theta = 2.0 * math.pi * i / major_segs
        ct, st = math.cos(theta), math.sin(theta)
        ring = []
        for j in range(minor_segs):
            phi = 2.0 * math.pi * j / minor_segs
            cp, sp = math.cos(phi), math.sin(phi)
            r = major_r + minor_r * cp
            x = r * ct
            z = r * st
            y = minor_r * sp
            ring.append(bm.verts.new((x, y, z)))
        rings.append(ring)

    for i in range(major_segs):
        ni = (i + 1) % major_segs
        for j in range(minor_segs):
            nj = (j + 1) % minor_segs
            bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0, smooth=True)


def build_spoked_handwheel(prefix, radius, rim_r, spokes, loc, rot, mat_wheel, mat_hub, parent=None):
    pivot = bpy.data.objects.new(f"{prefix}_Pivot", None)
    col.objects.link(pivot)
    pivot.location = Vector(loc)
    pivot.rotation_euler = Euler(rot, "XYZ")
    if parent:
        pivot.parent = parent

    add_torus_ring(f"{prefix}_Rim", radius, rim_r, (0, 0, 0), (0, 0, 0), mat_wheel, parent=pivot)
    # Central hub boss + brass hex cap
    add_cylinder(
        f"{prefix}_Hub",
        radius * 0.22,
        rim_r * 3.4,
        (0, 0, 0),
        mat_wheel,
        rot=(math.pi * 0.5, 0, 0),
        verts=18,
        parent=pivot,
        bevel=0.002,
    )
    add_cylinder(
        f"{prefix}_HubNut",
        radius * 0.13,
        rim_r * 4.5,
        (0, 0, 0),
        mat_hub,
        rot=(math.pi * 0.5, 0, 0),
        verts=6,
        parent=pivot,
        bevel=0.0015,
    )
    # Spokes
    for i in range(spokes):
        a = 2.0 * math.pi * i / spokes
        sx = math.cos(a) * radius * 0.50
        sz = math.sin(a) * radius * 0.50
        # Cylinder default axis is Z; rotate around Y to align with (cos a, 0, sin a)
        rot_y = math.atan2(math.cos(a), math.sin(a))
        add_cylinder(
            f"{prefix}_Spoke_{i}",
            rim_r * 0.62,
            radius * 0.92,
            (sx, 0, sz),
            mat_wheel,
            rot=(0.0, rot_y, 0.0),
            verts=10,
            parent=pivot,
            bevel=0.0015,
        )
    return pivot


# ============================================================================
# ROOT CONTAINER
# ============================================================================
root = bpy.data.objects.new("BulkheadDruckschott84", None)
col.objects.link(root)

# Doorway geometry parameters
OPEN_HW = 1.04   # Clear opening width = 2.08m
OPEN_HH = 1.18   # Clear opening height = 2.36m
OPEN_CZ = 1.38   # Center Z of opening (sill top at Z = 0.20, lintel bottom at Z = 2.56)
OPEN_R = 0.24

# ============================================================================
# TIER 1: THICK ROUNDED-RECTANGULAR BULKHEAD DOOR FRAME + COAMING + GUSSETS
# ============================================================================
# Main thick bulkhead tunnel coaming frame
add_rounded_frame_ring(
    "Frame_MainCoaming",
    inner_hw=OPEN_HW,
    inner_hh=OPEN_HH,
    inner_r=OPEN_R,
    outer_hw=OPEN_HW + 0.26,
    outer_hh=OPEN_HH + 0.26,
    outer_r=OPEN_R + 0.16,
    depth_y=0.58,
    center_y=0.0,
    center_z=OPEN_CZ,
    mat=MAT_DARK_STEEL,
    parent=root,
    bevel=0.008,
)

# Inner stepped seal rebate lip (for pressure dog seating)
add_rounded_frame_ring(
    "Frame_SealRebate",
    inner_hw=OPEN_HW - 0.04,
    inner_hh=OPEN_HH - 0.04,
    inner_r=OPEN_R - 0.02,
    outer_hw=OPEN_HW + 0.05,
    outer_hh=OPEN_HH + 0.05,
    outer_r=OPEN_R + 0.02,
    depth_y=0.08,
    center_y=0.14,
    center_z=OPEN_CZ,
    mat=MAT_CAST_IRON,
    parent=root,
    bevel=0.004,
)

# Hall-side (+Y) and Vestibule-side (-Y) wide riveted wall mounting flanges
for side_name, fy in (("HallFlange", 0.25), ("VestibuleFlange", -0.25)):
    add_rounded_frame_ring(
        f"Frame_{side_name}",
        inner_hw=OPEN_HW + 0.22,
        inner_hh=OPEN_HH + 0.22,
        inner_r=OPEN_R + 0.14,
        outer_hw=OPEN_HW + 0.44,
        outer_hh=OPEN_HH + 0.42,
        outer_r=OPEN_R + 0.24,
        depth_y=0.07,
        center_y=fy,
        center_z=OPEN_CZ,
        mat=MAT_SOVIET_OLIVE,
        parent=root,
        bevel=0.006,
    )

# Heavy floor-level threshold step ramp & anti-slip tread ribs
add_box("Threshold_BasePlinth", (2.78, 0.78, 0.18), (0.0, 0.0, 0.09), MAT_DARK_STEEL, parent=root, bevel=0.008)
add_box("Threshold_HazardStrip_Hall", (2.36, 0.10, 0.03), (0.0, 0.36, 0.185), MAT_HAZARD_YELLOW, parent=root, bevel=0.003)
add_box("Threshold_HazardStrip_Vest", (2.36, 0.10, 0.03), (0.0, -0.36, 0.185), MAT_HAZARD_YELLOW, parent=root, bevel=0.003)
for idx in range(5):
    ty = -0.20 + idx * 0.10
    add_box(f"Threshold_TreadRib_{idx}", (2.10, 0.022, 0.014), (0.0, ty, 0.186), MAT_CAST_IRON, parent=root, bevel=0.002)

# Side structural gusset brackets anchoring frame to bunker floor
for sx in (-1.38, 1.38):
    for sy in (-0.34, 0.34):
        add_box(
            f"Frame_FloorGusset_{'L' if sx < 0 else 'R'}_{'F' if sy > 0 else 'B'}",
            (0.14, 0.20, 0.42),
            (sx, sy, 0.21),
            MAT_CAST_IRON,
            parent=root,
            bevel=0.004,
        )

# 6 Steel Dog-Striker Wedge Catches welded inside the hall-side jamb
striker_positions = [
    (OPEN_HW + 0.06, 0.29, OPEN_CZ + 0.64),
    (OPEN_HW + 0.06, 0.29, OPEN_CZ - 0.64),
    (-OPEN_HW - 0.06, 0.29, OPEN_CZ + 0.64),
    (-OPEN_HW - 0.06, 0.29, OPEN_CZ - 0.64),
    (0.0, 0.29, OPEN_CZ + OPEN_HH + 0.06),
    (0.0, 0.29, OPEN_CZ - OPEN_HH - 0.06),
]
for i, spos in enumerate(striker_positions):
    add_box(f"Frame_DogStriker_{i}", (0.11, 0.08, 0.14), spos, MAT_CAST_IRON, parent=root, bevel=0.004)

# Top riveted aluminum/steel nameplate backing plates (both sides for Label3D flush mount)
for side_name, py in (("Hall", 0.31), ("Vestibule", -0.31)):
    add_box(
        f"Plaque_Backing_{side_name}",
        (1.62, 0.036, 0.26),
        (0.0, py, 2.86),
        MAT_PLAQUE_METAL,
        parent=root,
        bevel=0.004,
    )
    add_box(
        f"Plaque_BorderTop_{side_name}",
        (1.64, 0.044, 0.022),
        (0.0, py, 2.98),
        MAT_HAZARD_YELLOW,
        parent=root,
        bevel=0.002,
    )
    add_box(
        f"Plaque_BorderBot_{side_name}",
        (1.64, 0.044, 0.022),
        (0.0, py, 2.74),
        MAT_HAZARD_YELLOW,
        parent=root,
        bevel=0.002,
    )
    for rx in (-0.74, 0.74):
        for rz in (2.78, 2.94):
            add_cylinder(
                f"Plaque_Rivet_{side_name}_{rx:.2f}_{rz:.2f}",
                0.014,
                0.056,
                (rx, py, rz),
                MAT_BRASS,
                rot=(math.pi * 0.5, 0, 0),
                verts=8,
                parent=root,
                bevel=0.001,
            )

# ============================================================================
# TIER 2 & 3: ARTICULATED HEAVY RECESSED-RIBBED BLAST DOOR (CLOSED REST POSE = 0 DEG)
# ============================================================================
# Hinge axis on left jamb (+Y hall side), cleanly clearing Frame_MainCoaming (Y = +0.29)
HINGE_X = -(OPEN_HW + 0.15)  # -1.19
HINGE_Y = 0.375

# 3 Heavy barrel hinge fixed knuckles on the left jamb
HINGE_ZS = (0.58, 1.38, 2.18)
for i, hz in enumerate(HINGE_ZS):
    add_box(f"Hinge_JambMount_{i}", (0.22, 0.18, 0.22), (HINGE_X - 0.09, HINGE_Y - 0.08, hz), MAT_CAST_IRON, parent=root, bevel=0.004)
    add_cylinder(f"Hinge_FixedKnuckleTop_{i}", 0.052, 0.075, (HINGE_X, HINGE_Y, hz + 0.08), MAT_CAST_IRON, verts=18, parent=root, bevel=0.003)
    add_cylinder(f"Hinge_FixedKnuckleBot_{i}", 0.052, 0.075, (HINGE_X, HINGE_Y, hz - 0.08), MAT_CAST_IRON, verts=18, parent=root, bevel=0.003)
    add_cylinder(f"Hinge_Pin_{i}", 0.028, 0.28, (HINGE_X, HINGE_Y, hz), MAT_BRASS, verts=14, parent=root, bevel=0.002)
    add_cylinder(f"Hinge_PinCap_{i}", 0.042, 0.025, (HINGE_X, HINGE_Y, hz + 0.145), MAT_BRASS, verts=6, parent=root, bevel=0.002)

# Articulated Door Hinge Pivot exported at 0 deg (closed) so Godot can swing 0..82 deg cleanly!
# Closed door spans from local X = +0.07 to +2.31 (center at local X = +1.19 -> world X = 0.0).
# Rotating +75 deg around Godot +Y moves +X toward -Z (inward into Turbine Hall).
door_pivot = bpy.data.objects.new("BlastDoor_HingePivot", None)
col.objects.link(door_pivot)
door_pivot.location = Vector((HINGE_X, HINGE_Y, 0.0))
door_pivot.rotation_euler = Euler((0.0, 0.0, 0.0), "XYZ")
door_pivot.parent = root

DOOR_CX = -HINGE_X  # +1.19 local X so when angle=0 it centers at world X=0
DOOR_HW = OPEN_HW + 0.08  # 1.12
DOOR_HH = OPEN_HH + 0.08  # 1.26
DOOR_R = OPEN_R + 0.04
DOOR_THICK = 0.15

# Door moving hinge knuckles + bolted armored hinge straps
for i, hz in enumerate(HINGE_ZS):
    add_cylinder(f"Hinge_DoorKnuckle_{i}", 0.054, 0.082, (0.0, 0.0, hz), MAT_CAST_IRON, verts=18, parent=door_pivot, bevel=0.003)
    add_box(f"Hinge_Strap_{i}", (0.58, 0.045, 0.11), (0.29, 0.06, hz), MAT_CAST_IRON, parent=door_pivot, bevel=0.004)
    for b_idx in range(3):
        bx = 0.18 + b_idx * 0.14
        add_cylinder(
            f"Hinge_StrapBolt_{i}_{b_idx}",
            0.018,
            0.068,
            (bx, 0.06, hz),
            MAT_BRASS,
            rot=(math.pi * 0.5, 0, 0),
            verts=6,
            parent=door_pivot,
            bevel=0.001,
        )

# Door armor core recessed plate (thinner middle web so perimeter frame forms deep recessed coffers!)
add_rounded_plate(
    "Door_CoreWebPlate",
    half_w=DOOR_HW - 0.04,
    half_h=DOOR_HH - 0.04,
    radius=DOOR_R - 0.02,
    depth_y=0.065,
    loc=(DOOR_CX, 0.0, OPEN_CZ),
    mat=MAT_DARK_STEEL,
    parent=door_pivot,
    bevel=0.004,
)

# Door heavy raised perimeter armor bezel on BOTH sides — properly centered at center_x=DOOR_CX!
add_rounded_frame_ring(
    "Door_PerimeterArmorRim",
    inner_hw=DOOR_HW - 0.18,
    inner_hh=DOOR_HH - 0.18,
    inner_r=DOOR_R - 0.06,
    outer_hw=DOOR_HW,
    outer_hh=DOOR_HH,
    outer_r=DOOR_R,
    depth_y=DOOR_THICK,
    center_y=0.0,
    center_z=OPEN_CZ,
    mat=MAT_DARK_STEEL,
    parent=door_pivot,
    bevel=0.007,
    center_x=DOOR_CX,
)

# Compressed rubber pressure seal gasket on the mating (-Y) face of the door — properly centered at center_x=DOOR_CX!
add_rounded_frame_ring(
    "Door_RubberGasket",
    inner_hw=OPEN_HW - 0.02,
    inner_hh=OPEN_HH - 0.02,
    inner_r=OPEN_R,
    outer_hw=OPEN_HW + 0.05,
    outer_hh=OPEN_HH + 0.05,
    outer_r=OPEN_R + 0.03,
    depth_y=0.03,
    center_y=-DOOR_THICK * 0.5 - 0.005,
    center_z=OPEN_CZ,
    mat=MAT_RUBBER,
    parent=door_pivot,
    bevel=0.003,
    center_x=DOOR_CX,
)

# Recessed stiffening ribs across BOTH door faces (4 horizontal + 2 vertical + central hub bolster)
for r_idx, rz_off in enumerate((-0.78, -0.34, 0.34, 0.78)):
    add_box(
        f"Door_HorizRib_{r_idx}",
        ((DOOR_HW - 0.18) * 1.96, DOOR_THICK - 0.015, 0.075),
        (DOOR_CX, 0.0, OPEN_CZ + rz_off),
        MAT_SOVIET_OLIVE,
        parent=door_pivot,
        bevel=0.004,
    )

for v_idx, vx_off in enumerate((-0.56, 0.56)):
    add_box(
        f"Door_VertRib_{v_idx}",
        (0.075, DOOR_THICK - 0.02, (DOOR_HH - 0.18) * 1.96),
        (DOOR_CX + vx_off, 0.0, OPEN_CZ),
        MAT_SOVIET_OLIVE,
        parent=door_pivot,
        bevel=0.004,
    )

# Central machined gearbox housing through door center
add_cylinder(
    "Door_CentralGearHousing",
    0.22,
    DOOR_THICK + 0.06,
    (DOOR_CX, 0.0, OPEN_CZ),
    MAT_CAST_IRON,
    rot=(math.pi * 0.5, 0, 0),
    verts=24,
    parent=door_pivot,
    bevel=0.004,
)
# 8 Hex bolts around gearbox collar (both sides)
for side_s, sy in (("Hall", DOOR_THICK * 0.5 + 0.03), ("Vest", -DOOR_THICK * 0.5 - 0.03)):
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        add_cylinder(
            f"Door_GearBolt_{side_s}_{bi}",
            0.016,
            0.028,
            (DOOR_CX + math.cos(ang) * 0.175, sy, OPEN_CZ + math.sin(ang) * 0.175),
            MAT_BRASS,
            rot=(math.pi * 0.5, 0, 0),
            verts=6,
            parent=door_pivot,
            bevel=0.001,
        )

# Hazard yellow/red warning stripe plate on inner door face
add_box("Door_WarningPlate_Top", (0.78, 0.018, 0.12), (DOOR_CX, -0.042, OPEN_CZ + 0.56), MAT_HAZARD_YELLOW, parent=door_pivot, bevel=0.002)
add_box("Door_WarningPlate_Hall", (0.78, 0.018, 0.12), (DOOR_CX, 0.042, OPEN_CZ + 0.56), MAT_HAZARD_YELLOW, parent=door_pivot, bevel=0.002)

# Articulated Dual-Side Locking Dog Handwheel Pivot (rotates around local Y in Blender -> local Z in Godot!)
wheel_pivot = bpy.data.objects.new("Door_WheelAssembly_Pivot", None)
col.objects.link(wheel_pivot)
wheel_pivot.location = Vector((DOOR_CX, 0.0, OPEN_CZ))
wheel_pivot.parent = door_pivot

build_spoked_handwheel(
    "Door_Handwheel_Hall",
    radius=0.31,
    rim_r=0.022,
    spokes=6,
    loc=(0.0, DOOR_THICK * 0.5 + 0.14, 0.0),
    rot=(0.0, 0.0, 0.0),
    mat_wheel=MAT_CAST_IRON,
    mat_hub=MAT_BRASS,
    parent=wheel_pivot,
)
build_spoked_handwheel(
    "Door_Handwheel_Vestibule",
    radius=0.31,
    rim_r=0.022,
    spokes=6,
    loc=(0.0, -DOOR_THICK * 0.5 - 0.14, 0.0),
    rot=(0.0, 0.0, 0.0),
    mat_wheel=MAT_CAST_IRON,
    mat_hub=MAT_BRASS,
    parent=wheel_pivot,
)
# Through-shaft connecting both handwheels
add_cylinder(
    "Door_HandwheelAxle",
    0.036,
    DOOR_THICK + 0.34,
    (0.0, 0.0, 0.0),
    MAT_BRASS,
    rot=(math.pi * 0.5, 0, 0),
    verts=16,
    parent=wheel_pivot,
    bevel=0.002,
)

# 6 Radial Locking Dog Linkage Bars + Cam Locking Dogs + Guide Clevises (on -Y inner armored face visible in doorway!)
dog_targets = [
    (DOOR_CX + DOOR_HW - 0.06, OPEN_CZ + 0.64),
    (DOOR_CX + DOOR_HW - 0.06, OPEN_CZ - 0.64),
    (DOOR_CX - DOOR_HW + 0.06, OPEN_CZ + 0.64),
    (DOOR_CX - DOOR_HW + 0.06, OPEN_CZ - 0.64),
    (DOOR_CX, OPEN_CZ + DOOR_HH - 0.06),
    (DOOR_CX, OPEN_CZ - DOOR_HH + 0.06),
]
for d_idx, (tx, tz) in enumerate(dog_targets):
    dx = tx - DOOR_CX
    dz = tz - OPEN_CZ
    length = math.hypot(dx, dz)
    mx = DOOR_CX + dx * 0.5
    mz = OPEN_CZ + dz * 0.5
    rot_y = math.atan2(dx, dz)
    for face_tag, ly in (("Inner", -DOOR_THICK * 0.5 - 0.038), ("Outer", DOOR_THICK * 0.5 + 0.038)):
        add_cylinder(
            f"Door_LinkageBar_{face_tag}_{d_idx}",
            0.016,
            length * 0.88,
            (mx, ly, mz),
            MAT_CAST_IRON,
            rot=(0.0, rot_y, 0.0),
            verts=10,
            parent=door_pivot,
            bevel=0.001,
        )
        # Guide bracket collar midway
        add_box(
            f"Door_LinkageGuide_{face_tag}_{d_idx}",
            (0.06, 0.042, 0.06),
            (DOOR_CX + dx * 0.68, ly, OPEN_CZ + dz * 0.68),
            MAT_DARK_STEEL,
            parent=door_pivot,
            bevel=0.002,
        )
    # Forged cam-locking dog latch at perimeter edge
    add_box(
        f"Door_LockingDog_{d_idx}",
        (0.11, 0.16, 0.09),
        (tx, -0.02, tz),
        MAT_ALARM_RED,
        parent=door_pivot,
        bevel=0.004,
    )

# ============================================================================
# TIER 4: ADJACENT VERTICAL OLIVE-GREEN STANDPIPE + BOLTED CRIMSON FLANGE + GATE VALVE
# ============================================================================
PIPE_X = 1.68
PIPE_Y = 0.54
PIPE_R = 0.145
PIPE_H = 6.80
VALVE_Z = 1.48

# Floor anchor plinth + 4 anchor bolts
add_cylinder("Standpipe_FloorBase", 0.28, 0.08, (PIPE_X, PIPE_Y, 0.04), MAT_CAST_IRON, verts=24, parent=root, bevel=0.005)
for bi in range(4):
    ang = math.pi * 0.25 + bi * math.pi * 0.5
    add_cylinder(
        f"Standpipe_AnchorBolt_{bi}",
        0.022,
        0.11,
        (PIPE_X + math.cos(ang) * 0.21, PIPE_Y + math.sin(ang) * 0.21, 0.06),
        MAT_BRASS,
        verts=6,
        parent=root,
        bevel=0.001,
    )

# Vertical olive-green standpipe lower & upper sections
add_cylinder("Standpipe_LowerShaft", PIPE_R, VALVE_Z - 0.14, (PIPE_X, PIPE_Y, 0.08 + (VALVE_Z - 0.14) * 0.5), MAT_SOVIET_OLIVE, verts=28, parent=root, bevel=0.002)
add_cylinder("Standpipe_UpperShaft", PIPE_R, PIPE_H - (VALVE_Z + 0.18), (PIPE_X, PIPE_Y, (VALVE_Z + 0.18) + (PIPE_H - (VALVE_Z + 0.18)) * 0.5), MAT_SOVIET_OLIVE, verts=28, parent=root, bevel=0.002)

# Upper pipe weld coupler ring
add_cylinder("Standpipe_CouplerRing_Hi", PIPE_R + 0.032, 0.12, (PIPE_X, PIPE_Y, 4.10), MAT_SOVIET_OLIVE, verts=28, parent=root, bevel=0.004)

# 3 Bolted wall-mount U-bolt saddle brackets tying standpipe into bulkhead wall (Y = 0.14..0.54)
for idx, bz in enumerate((0.88, 2.75, 4.95)):
    add_box(f"Standpipe_WallBracketPlate_{idx}", (0.34, 0.04, 0.22), (PIPE_X, 0.24, bz), MAT_DARK_STEEL, parent=root, bevel=0.003)
    add_box(f"Standpipe_WallBracketArm_{idx}", (0.14, 0.32, 0.09), (PIPE_X, 0.39, bz), MAT_DARK_STEEL, parent=root, bevel=0.003)
    add_cylinder(f"Standpipe_SaddleCollar_{idx}", PIPE_R + 0.025, 0.085, (PIPE_X, PIPE_Y, bz), MAT_CAST_IRON, verts=24, parent=root, bevel=0.003)

# BOLTED CRIMSON FLANGE ASSEMBLY (#ff2a2a) + T-JUNCTION GATE VALVE BODY
add_cylinder("Standpipe_CrimsonValveBody", PIPE_R + 0.042, 0.36, (PIPE_X, PIPE_Y, VALVE_Z), MAT_ALARM_RED, verts=24, parent=root, bevel=0.005)
add_cylinder("Standpipe_CrimsonFlange_Bot", PIPE_R + 0.105, 0.055, (PIPE_X, PIPE_Y, VALVE_Z - 0.18), MAT_ALARM_RED, verts=28, parent=root, bevel=0.004)
add_cylinder("Standpipe_CrimsonFlange_Top", PIPE_R + 0.105, 0.055, (PIPE_X, PIPE_Y, VALVE_Z + 0.18), MAT_ALARM_RED, verts=28, parent=root, bevel=0.004)
add_cylinder("Standpipe_FlangeGasket_Bot", PIPE_R + 0.085, 0.018, (PIPE_X, PIPE_Y, VALVE_Z - 0.212), MAT_RUBBER, verts=28, parent=root, bevel=0.0)
add_cylinder("Standpipe_FlangeGasket_Top", PIPE_R + 0.085, 0.018, (PIPE_X, PIPE_Y, VALVE_Z + 0.212), MAT_RUBBER, verts=28, parent=root, bevel=0.0)

# 10 Hex Flange Bolts around BOTH bottom and top crimson flanges (20 bolts total)
for f_tag, fz in (("Bot", VALVE_Z - 0.18), ("Top", VALVE_Z + 0.18)):
    for bi in range(10):
        ang = 2.0 * math.pi * bi / 10.0
        bx = PIPE_X + math.cos(ang) * (PIPE_R + 0.072)
        by = PIPE_Y + math.sin(ang) * (PIPE_R + 0.072)
        add_cylinder(
            f"Standpipe_FlangeBolt_{f_tag}_{bi}",
            0.016,
            0.098,
            (bx, by, fz),
            MAT_BRASS,
            verts=6,
            parent=root,
            bevel=0.001,
        )

# Gate-Valve Bonnet projecting inward-left (+Y hall, -X doorway) cleanly clear of wall!
# Rotating local +Y by +58 deg around Z yields (-sin 58, +cos 58) = (-0.85, +0.53)
VALVE_YAW = math.radians(58.0)
valve_pivot = bpy.data.objects.new("GateValve_Pivot", None)
col.objects.link(valve_pivot)
valve_pivot.location = Vector((PIPE_X, PIPE_Y, VALVE_Z))
valve_pivot.rotation_euler = Euler((0.0, 0.0, VALVE_YAW), "XYZ")
valve_pivot.parent = root

# Valve bonnet neck along local +Y
add_cylinder("GateValve_BonnetNeck", 0.095, 0.24, (0.0, 0.18, 0.0), MAT_ALARM_RED, rot=(math.pi * 0.5, 0, 0), verts=20, parent=valve_pivot, bevel=0.004)
add_cylinder("GateValve_BonnetFlange", 0.135, 0.042, (0.0, 0.28, 0.0), MAT_ALARM_RED, rot=(math.pi * 0.5, 0, 0), verts=20, parent=valve_pivot, bevel=0.003)
add_cylinder("GateValve_PackingNut", 0.055, 0.075, (0.0, 0.34, 0.0), MAT_BRASS, rot=(math.pi * 0.5, 0, 0), verts=6, parent=valve_pivot, bevel=0.002)
add_cylinder("GateValve_Stem", 0.024, 0.24, (0.0, 0.42, 0.0), MAT_BRASS, rot=(math.pi * 0.5, 0, 0), verts=14, parent=valve_pivot, bevel=0.001)

# 5-Spoke Cast-Iron Gate-Valve Handwheel (diameter 0.44m)
build_spoked_handwheel(
    "GateValve_Handwheel",
    radius=0.22,
    rim_r=0.018,
    spokes=5,
    loc=(0.0, 0.48, 0.0),
    rot=(0.0, 0.0, 0.0),
    mat_wheel=MAT_CAST_IRON,
    mat_hub=MAT_BRASS,
    parent=valve_pivot,
)

# Side analog pressure gauge stem & cylindrical brass gauge housing on standpipe (Z = 2.15)
add_cylinder("Standpipe_GaugeStem", 0.016, 0.18, (PIPE_X - 0.14, PIPE_Y - 0.08, 2.12), MAT_BRASS, rot=(0.0, math.pi * 0.5, math.radians(-28.0)), verts=12, parent=root, bevel=0.001)
add_cylinder("Standpipe_GaugeBody", 0.085, 0.055, (PIPE_X - 0.23, PIPE_Y - 0.13, 2.12), MAT_CAST_IRON, rot=(math.pi * 0.5, 0.0, math.radians(-28.0)), verts=24, parent=root, bevel=0.003)
add_cylinder("Standpipe_GaugeBezel", 0.092, 0.022, (PIPE_X - 0.24, PIPE_Y - 0.15, 2.12), MAT_BRASS, rot=(math.pi * 0.5, 0.0, math.radians(-28.0)), verts=24, parent=root, bevel=0.002)

def apply_modifiers_and_project_box_uvs(cube_size=1.0):
    inv_scale = 1.0 / max(cube_size, 1e-4)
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
    if not objs:
        return None
    bpy.context.view_layer.update()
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


def _collect_mesh_descendants_stopping(parent_obj, stop_objs):
    out = []
    for ch in parent_obj.children:
        if ch in stop_objs:
            continue
        if ch.type == "MESH":
            out.append(ch)
        out.extend(_collect_mesh_descendants_stopping(ch, stop_objs))
    return out


def _batch_bucket(bucket_parent, prefix, stop_objs):
    meshes = _collect_mesh_descendants_stopping(bucket_parent, stop_objs)
    by_mat = {}
    for obj in meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"{prefix}_{mname}", bucket_parent)


def merge_meshes_for_batching():
    bpy.context.view_layer.update()
    preserved_pivots = {root, door_pivot, wheel_pivot}
    # Batch static frame/standpipe under root, door leaf under BlastDoor_HingePivot, handwheels under Door_WheelAssembly_Pivot!
    _batch_bucket(root, "Bulkhead_Frame", {door_pivot})
    _batch_bucket(door_pivot, "Bulkhead_DoorLeaf", {wheel_pivot})
    _batch_bucket(wheel_pivot, "Bulkhead_DoorWheel", set())
    for empty_obj in [o for o in list(bpy.data.objects) if o.type == "EMPTY" and o not in preserved_pivots]:
        bpy.data.objects.remove(empty_obj, do_unlink=True)


def verify_glb_binary(glb_path):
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

# Export GLB with Godot Y-up orientation and modifiers applied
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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts.")
