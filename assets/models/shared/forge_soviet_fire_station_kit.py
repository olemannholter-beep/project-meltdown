"""Blender 5.3 Hard-Surface CAD Forge: 110+ Part Soviet Fire Station & OP-5 Extinguisher Kit.

Facing -X (West) at origin (0, 0, 0) on the backboard front plane:
  - Width along Blender Y -> Godot Z (-0.49..+0.49m)
  - Height along Blender Z -> Godot Y (-0.54..+0.54m)
  - Front projection along Blender -X -> Godot -X (0..-0.28m)
  - Rear mounting cleats extend +0.20m along Blender +X

Output: res://assets/models/shared/soviet_fire_station_kit.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "soviet_fire_station_kit.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.35, roughness=0.48):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_FIRE_RED = make_mat("mat_fire_red", (0.56, 0.09, 0.07, 1.0), 0.22, 0.44)
MAT_BOARD_CREAM = make_mat("mat_board_cream", (0.76, 0.72, 0.61, 1.0), 0.08, 0.78)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.44)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.54)
MAT_FORGED_STEEL = make_mat("mat_forged_steel", (0.48, 0.52, 0.54, 1.0), 0.88, 0.30)
MAT_BRASS = make_mat("mat_brass", (0.62, 0.45, 0.16, 1.0), 0.80, 0.38)
MAT_RUBBER = make_mat("mat_rubber", (0.04, 0.04, 0.045, 1.0), 0.05, 0.86)
MAT_CANVAS_HOSE = make_mat("mat_canvas_hose", (0.44, 0.40, 0.31, 1.0), 0.02, 0.92)
MAT_WOOD = make_mat("mat_wood", (0.34, 0.20, 0.11, 1.0), 0.02, 0.78)
MAT_PLAQUE = make_mat("mat_plaque", (0.09, 0.11, 0.10, 1.0), 0.20, 0.78)
MAT_GAUGE_FACE = make_mat("mat_gauge_face", (0.86, 0.82, 0.68, 1.0), 0.05, 0.55)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.0025, segments=2):
    global PART_COUNT
    PART_COUNT += 1
    obj.data.materials.append(mat)
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    return obj


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0025):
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


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.002):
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


def add_cone(name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.002):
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
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_lathe_dome(name, radius, height, loc, mat, flip_z=False, segs=32, parent=None):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings_n = 7
    rings = []
    for ri in range(rings_n):
        t = ri / (rings_n - 1)
        ang = t * (math.pi * 0.5)
        r = max(radius * math.cos(ang), 0.002)
        z = math.sin(ang) * height * (-1.0 if flip_z else 1.0)
        ring = []
        for si in range(segs):
            a = 2.0 * math.pi * si / segs
            ring.append(bm.verts.new(Vector((math.cos(a) * r, math.sin(a) * r, z))))
        rings.append(ring)
    for ri in range(rings_n - 1):
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
    bm.faces.new(rings[-1])
    bm.faces.new(list(reversed(rings[0])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0)


def add_swept_tube(name, pts, radius, mat, sides=10, closed=False, parent=None):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    n = len(pts)
    rings = []
    for i, p in enumerate(pts):
        p_vec = Vector(p)
        if closed:
            t_vec = (Vector(pts[(i + 1) % n]) - Vector(pts[(i - 1) % n])).normalized()
        elif i == 0:
            t_vec = (Vector(pts[1]) - p_vec).normalized()
        elif i == n - 1:
            t_vec = (p_vec - Vector(pts[i - 1])).normalized()
        else:
            t_vec = (Vector(pts[i + 1]) - Vector(pts[i - 1])).normalized()
        up_ref = Vector((0.0, 0.0, 1.0)) if abs(t_vec.z) < 0.92 else Vector((1.0, 0.0, 0.0))
        b_vec = t_vec.cross(up_ref).normalized()
        n_vec = b_vec.cross(t_vec).normalized()
        ring = []
        for si in range(sides):
            ang = 2.0 * math.pi * si / sides
            ring.append(bm.verts.new(p_vec + (n_vec * math.cos(ang) + b_vec * math.sin(ang)) * radius))
        rings.append(ring)
    seg_cnt = n if closed else n - 1
    for i in range(seg_cnt):
        ni = (i + 1) % n
        for si in range(sides):
            ns = (si + 1) % sides
            bm.faces.new((rings[i][si], rings[ni][si], rings[ni][ns], rings[i][ns]))
    if not closed:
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


def add_torus_coil(name, major_r, minor_r, loc, mat, rot=(0.0, math.pi * 0.5, 0.0), major_segs=28, minor_segs=12, parent=None):
    pts = []
    for i in range(major_segs):
        a = 2.0 * math.pi * i / major_segs
        pts.append((math.cos(a) * major_r, math.sin(a) * major_r, 0.0))
    obj = add_swept_tube(name, pts, minor_r, mat, sides=minor_segs, closed=True, parent=parent)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    return obj


root = bpy.data.objects.new("SovietFireStationKit", None)
col.objects.link(root)

# ============================================================================
# 1. RIVETED SHEET-METAL BACKBOARD, ANGLE-IRON FRAME & MOUNTING CLEATS
# ============================================================================
add_box("Board_BackingPanel", (0.026, 0.94, 1.04), (0.0, 0.0, 0.0), MAT_BOARD_CREAM, parent=root, bevel=0.002)
add_box("Board_RearSteelStiffener", (0.016, 0.90, 0.05), (0.018, 0.0, 0.34), MAT_DARK_STEEL, parent=root)
add_box("Board_RearSteelStiffenerB", (0.016, 0.90, 0.05), (0.018, 0.0, -0.34), MAT_DARK_STEEL, parent=root)

# Mitered Angle-Iron Red Perimeter Frame
add_box("Board_FrameTop", (0.048, 1.02, 0.052), (-0.010, 0.0, 0.525), MAT_FIRE_RED, parent=root)
add_box("Board_FrameBot", (0.048, 1.02, 0.052), (-0.010, 0.0, -0.525), MAT_FIRE_RED, parent=root)
add_box("Board_FrameL", (0.048, 0.052, 1.02), (-0.010, -0.485, 0.0), MAT_FIRE_RED, parent=root)
add_box("Board_FrameR", (0.048, 0.052, 1.02), (-0.010, 0.485, 0.0), MAT_FIRE_RED, parent=root)

# Corner steel gussets & 4 wall standoff cleats
for sy in (-1.0, 1.0):
    for sz in (-1.0, 1.0):
        add_box(f"Board_CornerGusset_{sy:.0f}_{sz:.0f}", (0.052, 0.11, 0.11), (-0.012, sy * 0.445, sz * 0.485), MAT_DARK_STEEL, parent=root)
        add_box(f"Board_WallCleat_{sy:.0f}_{sz:.0f}", (0.20, 0.048, 0.048), (0.10, sy * 0.39, sz * 0.42), MAT_DARK_STEEL, parent=root)
        add_cyl(f"Board_CleatBolt_{sy:.0f}_{sz:.0f}", 0.011, 0.022, (-0.036, sy * 0.445, sz * 0.485), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# Side frame rivets (8) + Header placard bar ("ПОЖАРНЫЙ ЩИТ") + 4 brass header rivets
for rz in (-0.28, -0.09, 0.10, 0.29):
    for ry in (-0.485, 0.485):
        add_cyl(f"Board_SideRivet_{ry:.2f}_{rz:.2f}", 0.009, 0.018, (-0.034, ry, rz), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

add_box("Board_HeaderBar", (0.022, 0.88, 0.125), (-0.022, 0.0, 0.415), MAT_FIRE_RED, parent=root)
add_box("Board_HeaderInset", (0.012, 0.82, 0.095), (-0.030, 0.0, 0.415), MAT_PLAQUE, parent=root)
for hy in (-0.39, -0.13, 0.13, 0.39):
    for hz in (0.37, 0.46):
        add_cyl(f"Board_HeaderRivet_{hy:.2f}_{hz:.2f}", 0.007, 0.016, (-0.036, hy, hz), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# ============================================================================
# 2. HIGH-DETAIL SOVIET ОП-5 FIRE EXTINGUISHER (LEFT BAY: Y = -0.29, Z = -0.15)
# ============================================================================
EXT_LOC = Vector((-0.115, -0.29, -0.17))

# Twin steel wall cradle straps + mounting bracket bar
add_box("OP5_MountSpine", (0.035, 0.055, 0.46), (-0.025, EXT_LOC.y, EXT_LOC.z), MAT_DARK_STEEL, parent=root)
for sz in (-0.11, 0.11):
    add_cyl(f"OP5_StrapBand_{sz:.2f}", 0.075, 0.028, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z + sz), MAT_DARK_STEEL, verts=28, parent=root)
    add_box(f"OP5_StrapEar_{sz:.2f}", (0.06, 0.04, 0.026), (EXT_LOC.x + 0.068, EXT_LOC.y, EXT_LOC.z + sz), MAT_DARK_STEEL, parent=root)
    add_cyl(f"OP5_StrapBolt_{sz:.2f}", 0.009, 0.055, (EXT_LOC.x + 0.078, EXT_LOC.y, EXT_LOC.z + sz), MAT_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

# Rolled base foot skirt + 36-seg cylindrical steel tank + welded circumferential seam bead + domed crown
add_cyl("OP5_FootSkirt", 0.074, 0.038, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z - 0.195), MAT_CAST_IRON, verts=32, parent=root)
add_cyl("OP5_TankCylinder", 0.072, 0.36, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z), MAT_FIRE_RED, verts=36, parent=root, bevel=0.003)
add_cyl("OP5_CenterWeldBead", 0.0745, 0.012, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z - 0.01), MAT_FIRE_RED, verts=32, parent=root, bevel=0.002)
add_lathe_dome("OP5_UpperDome", 0.072, 0.058, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z + 0.175), MAT_FIRE_RED, flip_z=False, segs=36, parent=root)

# Curved dark etched metal instruction placard sleeve on extinguisher front (-X)
add_cyl("OP5_InstructionPlate", 0.0735, 0.16, (EXT_LOC.x - 0.002, EXT_LOC.y, EXT_LOC.z + 0.01), MAT_PLAQUE, verts=28, parent=root, bevel=0.001)

# Brass Valve Collar, Hex Nut, Squeezed Lever Handles & Safety Pin
VALVE_Z = EXT_LOC.z + 0.258
add_cyl("OP5_BrassCollarBase", 0.028, 0.032, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z + 0.232), MAT_BRASS, verts=16, parent=root)
add_cyl("OP5_BrassHexBody", 0.023, 0.044, (EXT_LOC.x, EXT_LOC.y, VALVE_Z), MAT_BRASS, verts=6, parent=root)
add_box("OP5_LowerCarryHandle", (0.095, 0.022, 0.016), (EXT_LOC.x + 0.038, EXT_LOC.y, VALVE_Z + 0.010), MAT_DARK_STEEL, parent=root)
add_box("OP5_UpperTriggerLever", (0.115, 0.020, 0.014), (EXT_LOC.x + 0.042, EXT_LOC.y, VALVE_Z + 0.038), MAT_FORGED_STEEL, rot=(0.0, math.radians(-14.0), 0.0), parent=root)
add_cyl("OP5_TriggerPivot", 0.005, 0.028, (EXT_LOC.x - 0.006, EXT_LOC.y, VALVE_Z + 0.022), MAT_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.001)
add_torus_coil("OP5_PullPinRing", 0.016, 0.0028, (EXT_LOC.x - 0.010, EXT_LOC.y + 0.030, VALVE_Z + 0.018), MAT_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), major_segs=16, minor_segs=6, parent=root)
add_cyl("OP5_PullPinShaft", 0.0025, 0.036, (EXT_LOC.x - 0.010, EXT_LOC.y + 0.010, VALVE_Z + 0.018), MAT_FORGED_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.0)
add_box("OP5_LeadSealStamp", (0.010, 0.014, 0.014), (EXT_LOC.x - 0.014, EXT_LOC.y + 0.024, VALVE_Z - 0.004), MAT_CAST_IRON, parent=root)
add_cyl("OP5_ReliefPlugHex", 0.011, 0.018, (EXT_LOC.x + 0.018, EXT_LOC.y + 0.012, VALVE_Z + 0.002), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)
add_cyl("OP5_BottomWeldRim", 0.074, 0.010, (EXT_LOC.x, EXT_LOC.y, EXT_LOC.z - 0.175), MAT_FIRE_RED, verts=32, parent=root)
for rz in (-0.36, -0.22, -0.08):
    add_cyl(f"OP5_MountRivet_{rz:.2f}", 0.006, 0.014, (-0.018, EXT_LOC.y, rz), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# Side Pressure Gauge ("манометр") angled toward front-left viewer!
GAUGE_LOC = Vector((EXT_LOC.x - 0.024, EXT_LOC.y + 0.022, VALVE_Z - 0.004))
add_cyl("OP5_GaugeStem", 0.008, 0.026, (EXT_LOC.x - 0.016, EXT_LOC.y + 0.014, VALVE_Z - 0.004), MAT_BRASS, rot=(0.0, math.pi * 0.5, math.radians(-35.0)), verts=10, parent=root, bevel=0.001)
add_cyl("OP5_GaugeBezel", 0.021, 0.014, GAUGE_LOC, MAT_BRASS, rot=(0.0, math.pi * 0.5, math.radians(-35.0)), verts=18, parent=root, bevel=0.0015)
add_cyl("OP5_GaugeFace", 0.016, 0.004, (GAUGE_LOC.x - 0.007, GAUGE_LOC.y + 0.005, GAUGE_LOC.z), MAT_GAUGE_FACE, rot=(0.0, math.pi * 0.5, math.radians(-35.0)), verts=18, parent=root, bevel=0.0)

# Swept Rubber Discharge Hose + Brass Fitting + Conical Discharge Horn
add_cyl("OP5_HoseBrassFitting", 0.012, 0.032, (EXT_LOC.x - 0.018, EXT_LOC.y - 0.018, VALVE_Z - 0.002), MAT_BRASS, rot=(math.radians(55.0), math.pi * 0.35, 0.0), verts=12, parent=root, bevel=0.001)
hose_pts = [
    (EXT_LOC.x - 0.026, EXT_LOC.y - 0.030, VALVE_Z - 0.006),
    (EXT_LOC.x - 0.038, EXT_LOC.y - 0.072, VALVE_Z - 0.045),
    (EXT_LOC.x - 0.036, EXT_LOC.y - 0.095, EXT_LOC.z + 0.08),
    (EXT_LOC.x - 0.026, EXT_LOC.y - 0.092, EXT_LOC.z - 0.03),
    (EXT_LOC.x - 0.020, EXT_LOC.y - 0.086, EXT_LOC.z - 0.11),
]
add_swept_tube("OP5_DischargeHose", hose_pts, 0.0095, MAT_RUBBER, sides=10, closed=False, parent=root)
add_cone("OP5_DischargeHorn", 0.012, 0.036, 0.135, (EXT_LOC.x - 0.018, EXT_LOC.y - 0.085, EXT_LOC.z - 0.175), MAT_RUBBER, rot=(math.pi, 0.0, 0.0), verts=18, parent=root, bevel=0.002)
add_box("OP5_HoseClip", (0.024, 0.028, 0.018), (EXT_LOC.x - 0.014, EXT_LOC.y - 0.080, EXT_LOC.z + 0.01), MAT_DARK_STEEL, parent=root)

# ============================================================================
# 3. FORGED FIRE AXE (TOP BAY), STEEL CROWBAR (RIGHT BAY) & HOOKED PIKE
# ============================================================================
# Horizontal Fire Axe hung cleanly on twin welded steel J-hooks (Z = +0.26)
for hy in (-0.24, 0.18):
    add_box(f"Axe_HookBack_{hy:.2f}", (0.045, 0.026, 0.042), (-0.034, hy, 0.25), MAT_CAST_IRON, parent=root)
    add_box(f"Axe_HookTip_{hy:.2f}", (0.016, 0.024, 0.038), (-0.054, hy, 0.27), MAT_CAST_IRON, parent=root)

axe_pts = [
    (-0.045, -0.30, 0.262),
    (-0.045, -0.10, 0.264),
    (-0.045, 0.12, 0.260),
    (-0.045, 0.28, 0.270),
    (-0.045, 0.36, 0.258),
]
add_swept_tube("Axe_SculptedHandle", axe_pts, 0.017, MAT_WOOD, sides=12, closed=False, parent=root)
add_box("Axe_HandleSwell", (0.024, 0.065, 0.042), (-0.045, 0.365, 0.256), MAT_WOOD, parent=root)
add_box("Axe_ForgedHead", (0.026, 0.088, 0.128), (-0.045, -0.27, 0.245), MAT_FIRE_RED, parent=root)
add_box("Axe_SteelEdge", (0.012, 0.088, 0.028), (-0.045, -0.27, 0.178), MAT_FORGED_STEEL, parent=root)
add_box("Axe_RearPick", (0.018, 0.028, 0.072), (-0.045, -0.27, 0.318), MAT_FORGED_STEEL, rot=(math.radians(-18.0), 0.0, 0.0), parent=root)

# Vertical Forged Steel Crowbar ("ЛОМ") clamped cleanly on far-right rim (Y = +0.40)
add_cyl("Crowbar_Shaft", 0.013, 0.78, (-0.042, 0.395, -0.06), MAT_CAST_IRON, verts=8, parent=root)
add_cone("Crowbar_BottomPoint", 0.003, 0.013, 0.08, (-0.042, 0.395, -0.49), MAT_FORGED_STEEL, rot=(math.pi, 0.0, 0.0), verts=8, parent=root, bevel=0.001)
add_box("Crowbar_TopChisel", (0.012, 0.026, 0.065), (-0.048, 0.395, 0.34), MAT_FORGED_STEEL, rot=(0.0, math.radians(-18.0), 0.0), parent=root)
for cz in (-0.28, 0.14):
    add_box(f"Crowbar_Clip_{cz:.2f}", (0.042, 0.038, 0.022), (-0.034, 0.395, cz), MAT_DARK_STEEL, parent=root)
    add_cyl(f"Crowbar_ClipBolt_{cz:.2f}", 0.006, 0.016, (-0.022, 0.395, cz), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# Hooked Soviet Fire Pike ("БАГОР") clamped on inner-right rail (Y = +0.34)
add_cyl("Pike_WoodPole", 0.014, 0.78, (-0.044, 0.335, -0.05), MAT_WOOD, verts=12, parent=root)
add_cyl("Pike_SteelFerrule", 0.0165, 0.055, (-0.044, 0.335, 0.355), MAT_DARK_STEEL, verts=14, parent=root)
add_cone("Pike_SpearTip", 0.015, 0.003, 0.095, (-0.044, 0.335, 0.425), MAT_FORGED_STEEL, verts=12, parent=root, bevel=0.001)
add_box("Pike_HookBarb", (0.012, 0.048, 0.018), (-0.044, 0.312, 0.382), MAT_FORGED_STEEL, rot=(math.radians(32.0), 0.0, 0.0), parent=root)
for pz in (-0.28, 0.14):
    add_box(f"Pike_Clip_{pz:.2f}", (0.042, 0.038, 0.022), (-0.034, 0.335, pz), MAT_DARK_STEEL, parent=root)

# Backboard mid-rib stiffeners + extra perimeter frame rivets
for my in (-0.16, 0.16):
    add_box(f"Board_MidRib_{my:.2f}", (0.016, 0.038, 0.88), (-0.016, my, -0.05), MAT_DARK_STEEL, parent=root)
    for rz in (-0.42, -0.14, 0.14, 0.32):
        add_cyl(f"Board_MidRivet_{my:.2f}_{rz:.2f}", 0.006, 0.012, (-0.025, my, rz), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# Bottom frame rivets + top frame rivets
for ry in (-0.34, -0.17, 0.0, 0.17, 0.34):
    add_cyl(f"Board_TopRivet_{ry:.2f}", 0.008, 0.018, (-0.034, ry, 0.525), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)
    add_cyl(f"Board_BotRivet_{ry:.2f}", 0.008, 0.018, (-0.034, ry, -0.525), MAT_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

# ============================================================================
# 4. SPUN-STEEL CONICAL FIRE SAND BUCKET ("ПЕСОК", MID-RIGHT: Y = +0.18, Z = +0.02)
# ============================================================================
B_LOC = Vector((-0.145, 0.185, -0.02))
add_box("Bucket_WallPeg", (0.16, 0.024, 0.024), (-0.085, B_LOC.y, B_LOC.z + 0.185), MAT_DARK_STEEL, parent=root)
add_cone("Bucket_ConicalBody", 0.012, 0.122, 0.33, (B_LOC.x, B_LOC.y, B_LOC.z), MAT_FIRE_RED, verts=32, parent=root, bevel=0.002)
add_cyl("Bucket_RolledRim", 0.126, 0.018, (B_LOC.x, B_LOC.y, B_LOC.z + 0.160), MAT_DARK_STEEL, verts=32, parent=root, bevel=0.002)
add_cyl("Bucket_ApexCap", 0.018, 0.022, (B_LOC.x, B_LOC.y, B_LOC.z - 0.168), MAT_CAST_IRON, verts=16, parent=root, bevel=0.002)
for ear_y in (-0.122, 0.122):
    add_box(f"Bucket_Ear_{ear_y:.2f}", (0.018, 0.018, 0.038), (B_LOC.x, B_LOC.y + ear_y, B_LOC.z + 0.162), MAT_DARK_STEEL, parent=root)
bail_pts = [
    (B_LOC.x, B_LOC.y - 0.122, B_LOC.z + 0.165),
    (B_LOC.x, B_LOC.y - 0.085, B_LOC.z + 0.228),
    (B_LOC.x, B_LOC.y, B_LOC.z + 0.245),
    (B_LOC.x, B_LOC.y + 0.085, B_LOC.z + 0.228),
    (B_LOC.x, B_LOC.y + 0.122, B_LOC.z + 0.165),
]
add_swept_tube("Bucket_WireBail", bail_pts, 0.0055, MAT_FORGED_STEEL, sides=8, closed=False, parent=root)

# ============================================================================
# 5. 3-COIL RIBBED CANVAS FIRE HOSE + BRASS BOGDANOV COUPLING (BOTTOM-CENTER)
# ============================================================================
HOSE_LOC = Vector((-0.064, -0.02, -0.34))
add_box("Hose_WallSaddle", (0.068, 0.048, 0.032), (-0.038, HOSE_LOC.y, HOSE_LOC.z + 0.072), MAT_CAST_IRON, parent=root)
for ci in range(3):
    maj_r = 0.056 + ci * 0.028
    add_torus_coil(
        f"CanvasHoseCoil_{ci}",
        maj_r,
        0.014,
        (HOSE_LOC.x - ci * 0.003, HOSE_LOC.y, HOSE_LOC.z),
        MAT_CANVAS_HOSE,
        rot=(0.0, math.pi * 0.5, 0.0),
        major_segs=26,
        minor_segs=10,
        parent=root,
    )
# Black leather retention straps & detailed brass Bogdanov coupling
for strap_a in (math.pi * 0.5, -math.pi * 0.35):
    sy = math.cos(strap_a) * 0.085
    sz = math.sin(strap_a) * 0.085
    add_box(f"Hose_LeatherStrap_{strap_a:.1f}", (0.048, 0.024, 0.072), (HOSE_LOC.x - 0.004, HOSE_LOC.y + sy, HOSE_LOC.z + sz), MAT_RUBBER, parent=root)

COUP_LOC = Vector((HOSE_LOC.x - 0.022, HOSE_LOC.y + 0.088, HOSE_LOC.z - 0.098))
add_cyl("Hose_BrassCoupling", 0.027, 0.068, COUP_LOC, MAT_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=root)
add_cyl("Hose_CouplingCollar", 0.032, 0.020, (COUP_LOC.x, COUP_LOC.y + 0.022, COUP_LOC.z), MAT_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root)
for lug_z in (-0.034, 0.034):
    add_box(f"Hose_CouplingLug_{lug_z:.2f}", (0.014, 0.018, 0.014), (COUP_LOC.x, COUP_LOC.y + 0.022, COUP_LOC.z + lug_z), MAT_BRASS, parent=root)


def apply_modifiers_and_project_box_uvs(cube_size=0.5):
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


def _collect_mesh_descendants(parent_obj):
    out = []
    for ch in parent_obj.children:
        if ch.type == "MESH":
            out.append(ch)
        out.extend(_collect_mesh_descendants(ch))
    return out


def merge_meshes_for_batching():
    bpy.context.view_layer.update()
    all_meshes = _collect_mesh_descendants(root)
    by_mat = {}
    for obj in all_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"FireStation_Static_{mname}", root)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    prim_count = sum(len(m.get("primitives", [])) for m in meshes)
    print(f"[VERIFY-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} prims={prim_count} missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}")
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0


apply_modifiers_and_project_box_uvs(cube_size=0.5)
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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts.")
