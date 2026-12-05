"""Blender 5.3 Hard-Surface CAD Forge: Soviet 6kV High-Voltage Wall Switchgear Cabinet
(ШКАФ ВЫСОКОГО НАПРЯЖЕНИЯ — 120+ beveled parts) + Adjacent Steel Maintenance Doorway
& Caged Glowing Red ВЫХОД Exit Lantern.

Output: res://assets/models/turbine_hall/hv_switchgear_6kv.glb

Coordinate convention (Godot Y-up after export_yup=True):
  Godot (0, 0, 0) = Rear concrete wall mounting plane at floor level (Y = 0.0)
  Godot +Z        = Projecting outward from wall into the Turbine Hall
  Godot +Y        = Up (floor = 0.0)
  Godot +X        = Right along wall (South when mounted on East wall rotated -90° Y)
  Godot -X        = Left along wall (North — Side Maintenance Doorway + ВЫХОД at X = -3.00)
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "hv_switchgear_6kv.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
col = scene.collection


def g2b(pt):
    """Convert Godot (x, y, z) -> Blender (x, -z, y) for export_yup=True."""
    return Vector((pt[0], -pt[2], pt[1]))


def make_mat(name, rgba, metallic=0.65, roughness=0.45):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_CHIPPED_GREEN = make_mat("mat_chipped_green", (0.14, 0.22, 0.18, 1.0), 0.28, 0.54)
MAT_DARK_GREEN = make_mat("mat_soviet_olive", (0.11, 0.17, 0.14, 1.0), 0.32, 0.56)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.84, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.80, 0.54)
MAT_BAKELITE = make_mat("mat_bakelite_black", (0.04, 0.04, 0.04, 1.0), 0.06, 0.28)
MAT_BAKELITE_RED = make_mat("mat_bakelite_red", (0.34, 0.05, 0.04, 1.0), 0.05, 0.30)
MAT_COPPER_BUS = make_mat("mat_copper_bus", (0.78, 0.38, 0.18, 1.0), 0.94, 0.24)
MAT_BRASS = make_mat("mat_brass", (0.76, 0.58, 0.24, 1.0), 0.92, 0.30)
MAT_PORCELAIN_WHITE = make_mat("mat_porcelain_white", (0.88, 0.86, 0.81, 1.0), 0.04, 0.16)
MAT_CERAMIC_BROWN = make_mat("mat_ceramic_brown", (0.30, 0.14, 0.09, 1.0), 0.06, 0.22)
MAT_CLOTH_CABLE = make_mat("mat_cloth_cable", (0.12, 0.11, 0.10, 1.0), 0.05, 0.86)
MAT_CLOTH_CABLE_ALT = make_mat("mat_cloth_cable_ochre", (0.28, 0.22, 0.14, 1.0), 0.05, 0.84)
MAT_HAZARD_YELLOW = make_mat("mat_hazard_yellow", (0.92, 0.62, 0.04, 1.0), 0.18, 0.42)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.74, 0.09, 0.08, 1.0), 0.22, 0.36)
MAT_PLACARD_WHITE = make_mat("mat_placard_white", (0.86, 0.83, 0.74, 1.0), 0.12, 0.42)
MAT_GAUGE_GLASS = make_mat("mat_gauge_glass", (0.76, 0.84, 0.82, 1.0), 0.10, 0.08)
MAT_EXIT_LENS_RED = make_mat("mat_exit_lens_red", (0.95, 0.12, 0.10, 1.0), 0.05, 0.20)
MAT_JEWEL_YELLOW = make_mat("mat_jewel_yellow", (0.95, 0.68, 0.08, 1.0), 0.05, 0.16)
MAT_JEWEL_GREEN = make_mat("mat_jewel_green", (0.14, 0.85, 0.34, 1.0), 0.05, 0.16)
MAT_JEWEL_RED = make_mat("mat_jewel_red", (0.95, 0.12, 0.10, 1.0), 0.05, 0.16)
MAT_CHROME = make_mat("mat_chrome", (0.82, 0.85, 0.88, 1.0), 0.96, 0.16)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.003, segments=2, smooth=True):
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


def add_empty(name, godot_loc, parent=None):
    emp = bpy.data.objects.new(name, None)
    col.objects.link(emp)
    emp.location = g2b(godot_loc)
    if parent:
        emp.parent = parent
    return emp


def add_box(name, godot_size, godot_loc, mat, godot_rot_deg=(0.0, 0.0, 0.0), parent=None, bevel=0.003):
    """Create box with Godot size (sx, sy, sz) at Godot position (x, y, z)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((godot_size[0], godot_size[2], godot_size[1])), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g2b(godot_loc)
    rx, ry, rz = [math.radians(a) for a in godot_rot_deg]
    # Godot (rx, ry, rz) -> Blender (rx, -rz, ry)
    obj.rotation_euler = Euler((rx, -rz, ry), "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cyl(name, r1, r2, length, godot_loc, mat, axis="Y_UP", verts=20, parent=None, bevel=0.002):
    """Create cylinder aligned to Godot axis: Y_UP (vertical), X_RUN (horizontal X), Z_RUN (outward Z)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=r1,
        radius2=r2,
        depth=length,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g2b(godot_loc)
    if axis == "Y_UP":
        obj.rotation_euler = Euler((0.0, 0.0, 0.0), "XYZ")
    elif axis == "X_RUN":
        obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
    elif axis == "Z_RUN":
        obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_swept_cable(name, godot_pts, radius, mat, segs=12, parent=None):
    """Build smooth swept cylindrical cable along Godot-space 3D waypoints."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    b_pts = [g2b(p) for p in godot_pts]
    rings = []
    for i, p in enumerate(b_pts):
        if i == 0:
            t = (b_pts[1] - b_pts[0]).normalized()
        elif i == len(b_pts) - 1:
            t = (b_pts[-1] - b_pts[-2]).normalized()
        else:
            t = ((b_pts[i + 1] - b_pts[i]).normalized() + (b_pts[i] - b_pts[i - 1]).normalized()).normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(t.dot(Vector((0.0, 0.0, 1.0)))) > 0.92 else Vector((0.0, 0.0, 1.0))
        u = ref.cross(t).normalized()
        v = t.cross(u).normalized()
        ring = []
        for s in range(segs):
            a = 2.0 * math.pi * s / segs
            vtx = p + (u * math.cos(a) + v * math.sin(a)) * radius
            ring.append(bm.verts.new(vtx))
        rings.append(ring)

    for i in range(len(rings) - 1):
        r0 = rings[i]
        r1 = rings[i + 1]
        for s in range(segs):
            ns = (s + 1) % segs
            bm.faces.new((r0[s], r0[ns], r1[ns], r1[s]))

    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0, smooth=True)


def add_triangle_prism(name, width, height, thickness, godot_loc, mat, parent=None, bevel=0.002):
    """Equilateral-style hazard warning triangle facing Godot +Z."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    hw = width * 0.5
    hh = height * 0.5
    ht = thickness * 0.5
    # Blender coords: X=godot_x, Y=-godot_z, Z=godot_y
    v_back = [
        bm.verts.new((-hw, ht, -hh)),
        bm.verts.new((hw, ht, -hh)),
        bm.verts.new((0.0, ht, hh)),
    ]
    v_front = [
        bm.verts.new((-hw, -ht, -hh)),
        bm.verts.new((hw, -ht, -hh)),
        bm.verts.new((0.0, -ht, hh)),
    ]
    bm.faces.new((v_back[0], v_back[2], v_back[1]))
    bm.faces.new((v_front[0], v_front[1], v_front[2]))
    for i in range(3):
        ni = (i + 1) % 3
        bm.faces.new((v_back[i], v_back[ni], v_front[ni], v_front[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = g2b(godot_loc)
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


root = add_empty("HVSwitchgear6kV_Root", (0.0, 0.0, 0.0))

# ==============================================================================
# 1. CABINET OUTER CARCASS, MOUNTING EARS, CONDUITS & LOUVERS (~32 parts)
#    Cabinet spans X = [-0.52, +0.52], Y = [0.92, 2.30], Z = [0.00, 0.42]
# ==============================================================================
CAB_W = 1.04
CAB_H = 1.38
CAB_D = 0.42
CAB_Y0 = 0.92
CAB_CY = CAB_Y0 + CAB_H * 0.5  # 1.61m
WALL_T = 0.032

# Rear structural wall plate + 4 gusseted heavy wall mounting ears flush to Z=0.0
add_box("Cabinet_BackPlate", (CAB_W, CAB_H, 0.028), (0.0, CAB_CY, 0.014), MAT_CHIPPED_GREEN, parent=root, bevel=0.004)
for sx in (-1.0, 1.0):
    for sy in (-1.0, 1.0):
        ex = sx * (CAB_W * 0.5 + 0.055)
        ey = CAB_CY + sy * (CAB_H * 0.5 - 0.14)
        add_box(f"Cabinet_MountEar_{int(sx)}_{int(sy)}", (0.11, 0.14, 0.024), (ex, ey, 0.012), MAT_CAST_IRON, parent=root, bevel=0.003)
        add_cyl(f"Cabinet_AnchorNut_{int(sx)}_{int(sy)}", 0.020, 0.020, 0.032, (ex + sx * 0.012, ey, 0.028), MAT_BRASS, axis="Z_RUN", verts=6, parent=root, bevel=0.001)

# Left, Right, Top, Bottom folded steel cabinet walls
add_box("Cabinet_WallL", (WALL_T, CAB_H, CAB_D), (-CAB_W * 0.5 + WALL_T * 0.5, CAB_CY, CAB_D * 0.5), MAT_CHIPPED_GREEN, parent=root, bevel=0.004)
add_box("Cabinet_WallR", (WALL_T, CAB_H, CAB_D), (CAB_W * 0.5 - WALL_T * 0.5, CAB_CY, CAB_D * 0.5), MAT_CHIPPED_GREEN, parent=root, bevel=0.004)
add_box("Cabinet_WallTop", (CAB_W, WALL_T, CAB_D), (0.0, CAB_Y0 + CAB_H - WALL_T * 0.5, CAB_D * 0.5), MAT_CHIPPED_GREEN, parent=root, bevel=0.004)
add_box("Cabinet_WallBot", (CAB_W, WALL_T, CAB_D), (0.0, CAB_Y0 + WALL_T * 0.5, CAB_D * 0.5), MAT_CHIPPED_GREEN, parent=root, bevel=0.004)

# Front door-frame rabbet flange & black EPDM perimeter rubber seal
add_box("Cabinet_SealTop", (CAB_W - 0.05, 0.020, 0.018), (0.0, CAB_Y0 + CAB_H - 0.036, CAB_D - 0.006), MAT_BAKELITE, parent=root, bevel=0.002)
add_box("Cabinet_SealBot", (CAB_W - 0.05, 0.020, 0.018), (0.0, CAB_Y0 + 0.036, CAB_D - 0.006), MAT_BAKELITE, parent=root, bevel=0.002)
add_box("Cabinet_SealL", (0.020, CAB_H - 0.08, 0.018), (-CAB_W * 0.5 + 0.036, CAB_CY, CAB_D - 0.006), MAT_BAKELITE, parent=root, bevel=0.002)
add_box("Cabinet_SealR", (0.020, CAB_H - 0.08, 0.018), (CAB_W * 0.5 - 0.036, CAB_CY, CAB_D - 0.006), MAT_BAKELITE, parent=root, bevel=0.002)

# Sloped top rain/condensate drip canopy hood
add_box("Cabinet_DripHood", (CAB_W + 0.06, 0.028, CAB_D + 0.07), (0.0, CAB_Y0 + CAB_H + 0.022, (CAB_D + 0.05) * 0.5), MAT_DARK_GREEN, godot_rot_deg=(4.5, 0.0, 0.0), parent=root, bevel=0.004)

# Side stamped ventilation louver slats (5 per side)
for side_x, tag in ((-CAB_W * 0.5 - 0.006, "L"), (CAB_W * 0.5 + 0.006, "R")):
    add_box(f"Cabinet_LouverFrame_{tag}", (0.014, 0.34, 0.24), (side_x, CAB_CY + 0.16, 0.20), MAT_DARK_STEEL, parent=root, bevel=0.002)
    for li in range(5):
        ly = CAB_CY + 0.03 + li * 0.062
        tilt = 26.0 if tag == "L" else -26.0
        add_box(f"Cabinet_LouverSlat_{tag}_{li}", (0.016, 0.026, 0.21), (side_x + (-0.006 if tag == "L" else 0.006), ly, 0.20), MAT_CHIPPED_GREEN, godot_rot_deg=(0.0, 0.0, tilt), parent=root, bevel=0.001)

# Twin top & bottom armored steel conduit risers + cast-iron gland collars + wall saddle clamps
for cx, ctag in ((-0.26, "L"), (0.26, "R")):
    # Top conduit rising flush along wall (Z=0.10) up to catwalk underside (Y=4.05) cleanly behind 550mm pipe!
    add_cyl(f"Conduit_TopGland_{ctag}", 0.056, 0.064, 0.06, (cx, CAB_Y0 + CAB_H + 0.03, 0.14), MAT_CAST_IRON, axis="Y_UP", verts=16, parent=root, bevel=0.002)
    add_cyl(f"Conduit_TopPipe_{ctag}", 0.034, 0.034, 1.72, (cx, CAB_Y0 + CAB_H + 0.90, 0.14), MAT_DARK_STEEL, axis="Y_UP", verts=16, parent=root, bevel=0.001)
    for clamp_y in (2.82, 3.62):
        add_box(f"Conduit_TopClamp_{ctag}_{int(clamp_y*10)}", (0.14, 0.045, 0.16), (cx, clamp_y, 0.08), MAT_CAST_IRON, parent=root, bevel=0.002)

    # Bottom armored conduit running cleanly down into concrete floor flange (Y=0.0..0.92)
    add_cyl(f"Conduit_BotGland_{ctag}", 0.056, 0.064, 0.06, (cx, CAB_Y0 - 0.03, 0.14), MAT_CAST_IRON, axis="Y_UP", verts=16, parent=root, bevel=0.002)
    add_cyl(f"Conduit_BotPipe_{ctag}", 0.034, 0.034, 0.90, (cx, 0.45, 0.14), MAT_DARK_STEEL, axis="Y_UP", verts=16, parent=root, bevel=0.001)
    add_cyl(f"Conduit_FloorFlange_{ctag}", 0.082, 0.088, 0.032, (cx, 0.016, 0.14), MAT_CAST_IRON, axis="Y_UP", verts=18, parent=root, bevel=0.002)

# Copper protective earth grounding strap down right wall to floor anchor
add_box("Cabinet_EarthStrap", (0.036, 0.92, 0.008), (0.45, 0.46, 0.022), MAT_COPPER_BUS, parent=root, bevel=0.001)
add_box("Cabinet_EarthAnchor", (0.095, 0.070, 0.036), (0.45, 0.035, 0.018), MAT_BRASS, parent=root, bevel=0.002)

# ==============================================================================
# 2. HINGED CHIPPED-GREEN STEEL DOOR (DoorHingePivot at left edge X=-0.52, Z=0.42)
#    Swings open around +Y from 0° (closed) to -112° (wide open toward North!)
# ==============================================================================
DOOR_HINGE = (-CAB_W * 0.5, CAB_CY, CAB_D)
door_pivot = add_empty("DoorHingePivot", DOOR_HINGE, parent=root)

# Door local coords relative to DoorHingePivot: X in [0.0, CAB_W], Y in [-CAB_H/2, +CAB_H/2], Z in [0.0, 0.038]
add_box("Door_MainLeaf", (CAB_W, CAB_H, 0.034), (CAB_W * 0.5, 0.0, 0.017), MAT_CHIPPED_GREEN, parent=door_pivot, bevel=0.004)
# Raised outer perimeter stamped bezel lip & interior stiffening frame ribs
add_box("Door_OuterLipTop", (CAB_W - 0.06, 0.042, 0.012), (CAB_W * 0.5, CAB_H * 0.5 - 0.045, 0.038), MAT_DARK_GREEN, parent=door_pivot, bevel=0.002)
add_box("Door_OuterLipBot", (CAB_W - 0.06, 0.042, 0.012), (CAB_W * 0.5, -CAB_H * 0.5 + 0.045, 0.038), MAT_DARK_GREEN, parent=door_pivot, bevel=0.002)
add_box("Door_InnerRibTop", (CAB_W - 0.14, 0.036, 0.022), (CAB_W * 0.5, 0.46, -0.010), MAT_DARK_GREEN, parent=door_pivot, bevel=0.002)
add_box("Door_InnerRibBot", (CAB_W - 0.14, 0.036, 0.022), (CAB_W * 0.5, -0.46, -0.010), MAT_DARK_GREEN, parent=door_pivot, bevel=0.002)
# Interior wiring schematic pocket holder welded to inside of door
add_box("Door_SchematicPocket", (0.36, 0.24, 0.016), (CAB_W * 0.5, -0.22, -0.010), MAT_PLACARD_WHITE, parent=door_pivot, bevel=0.002)
add_box("Door_SchematicFrame", (0.38, 0.024, 0.022), (CAB_W * 0.5, -0.34, -0.012), MAT_DARK_STEEL, parent=door_pivot, bevel=0.002)

# 3 Heavy Cast-Iron Barrel Pin Hinges along X=0.0 edge
for hi, hy in enumerate((-0.48, 0.0, 0.48)):
    add_cyl(f"Door_HingeBarrel_{hi}", 0.020, 0.020, 0.11, (0.0, hy, 0.016), MAT_CAST_IRON, axis="Y_UP", verts=14, parent=door_pivot, bevel=0.002)
    add_box(f"Door_HingeLeaf_{hi}", (0.065, 0.085, 0.012), (0.032, hy, 0.034), MAT_DARK_STEEL, parent=door_pivot, bevel=0.002)

# Heavy Rotary Bakelite + Chrome Cam-Latch T-Handle & Padlock Hasp on right edge (X = CAB_W - 0.08)
add_box("Door_LatchEscutcheon", (0.095, 0.22, 0.018), (CAB_W - 0.085, -0.02, 0.042), MAT_CAST_IRON, parent=door_pivot, bevel=0.002)
add_cyl("Door_LatchSpindle", 0.018, 0.018, 0.055, (CAB_W - 0.085, -0.02, 0.062), MAT_CHROME, axis="Z_RUN", verts=14, parent=door_pivot, bevel=0.001)
add_box("Door_LatchHandleArm", (0.034, 0.16, 0.026), (CAB_W - 0.085, -0.08, 0.086), MAT_BAKELITE, parent=door_pivot, bevel=0.003)
add_box("Door_PadlockHasp", (0.055, 0.042, 0.048), (CAB_W - 0.04, 0.14, 0.044), MAT_DARK_STEEL, parent=door_pivot, bevel=0.002)

# Riveted Yellow High-Voltage Warning Triangle (#ffb000) + Black Inner Trim & Raised 3D Lightning Bolt!
TRI_X = CAB_W * 0.5
TRI_Y = 0.24
add_triangle_prism("Door_HazardTri_Border", 0.34, 0.30, 0.010, (TRI_X, TRI_Y, 0.039), MAT_BAKELITE, parent=door_pivot, bevel=0.001)
add_triangle_prism("Door_HazardTri_Yellow", 0.29, 0.255, 0.010, (TRI_X, TRI_Y - 0.004, 0.043), MAT_HAZARD_YELLOW, parent=door_pivot, bevel=0.001)
# Raised 3D black high-voltage lightning bolt symbol inside triangle (crisp classic zigzag bolt)
add_box("Door_BoltSeg1", (0.022, 0.082, 0.008), (TRI_X + 0.010, TRI_Y + 0.028, 0.050), MAT_BAKELITE, godot_rot_deg=(0.0, 0.0, 26.0), parent=door_pivot, bevel=0.001)
add_box("Door_BoltSeg2", (0.056, 0.018, 0.008), (TRI_X + 0.002, TRI_Y - 0.004, 0.050), MAT_BAKELITE, godot_rot_deg=(0.0, 0.0, 12.0), parent=door_pivot, bevel=0.001)
add_box("Door_BoltSeg3", (0.020, 0.084, 0.008), (TRI_X - 0.008, TRI_Y - 0.042, 0.050), MAT_BAKELITE, godot_rot_deg=(0.0, 0.0, 26.0), parent=door_pivot, bevel=0.001)
add_triangle_prism("Door_BoltTip", 0.034, 0.030, 0.008, (TRI_X - 0.026, TRI_Y - 0.082, 0.050), MAT_BAKELITE, parent=door_pivot, bevel=0.0005)
bpy.data.objects["Door_BoltTip"].rotation_euler = Euler((0.0, math.radians(180.0), 0.0), "XYZ")

# Riveted White/Black Stamped Cyrillic Placard Backing Plate ("ВЫСОКОЕ НАПРЯЖЕНИЕ / 6 кВ")
PLAC_Y = -0.14
add_box("Door_PlacardFrameBlack", (0.64, 0.24, 0.010), (TRI_X, PLAC_Y, 0.039), MAT_BAKELITE, parent=door_pivot, bevel=0.002)
add_box("Door_PlacardPlateWhite", (0.59, 0.195, 0.010), (TRI_X, PLAC_Y, 0.043), MAT_PLACARD_WHITE, parent=door_pivot, bevel=0.001)
# Red top stripe inside placard
add_box("Door_PlacardRedBand", (0.57, 0.022, 0.006), (TRI_X, PLAC_Y + 0.072, 0.048), MAT_ALARM_RED, parent=door_pivot, bevel=0.001)

# Upper small cabinet ID nameplate ("ШКАФ ВЫСОКОГО НАПРЯЖЕНИЯ • 6 кВ")
add_box("Door_TopNameplate", (0.66, 0.095, 0.010), (TRI_X, 0.52, 0.039), MAT_DARK_STEEL, parent=door_pivot, bevel=0.002)

# ==============================================================================
# 3. 6kV SWITCHGEAR INTERIOR (~62 parts)
#    Insulating Bakelite backplane at Z = 0.055..0.082
# ==============================================================================
add_box("Interior_BakelitePanel", (0.90, 1.24, 0.026), (0.0, CAB_CY, 0.068), MAT_BAKELITE, parent=root, bevel=0.003)

# --- 3A. UPPER SECTION: Twin Recessed Analog Square Ammeters (Y = 2.04) + 3 Phase Pilot Jewels ---
for ax, atag in ((-0.25, "L"), (0.25, "R")):
    add_box(f"Ammeter_OuterBezel_{atag}", (0.21, 0.21, 0.048), (ax, 2.04, 0.104), MAT_BAKELITE, parent=root, bevel=0.004)
    add_box(f"Ammeter_InnerTrim_{atag}", (0.178, 0.178, 0.016), (ax, 2.04, 0.124), MAT_CHROME, parent=root, bevel=0.002)
    add_box(f"Ammeter_DialBack_{atag}", (0.164, 0.164, 0.008), (ax, 2.04, 0.114), MAT_PLACARD_WHITE, parent=root, bevel=0.001)
    add_box(f"Ammeter_Glass_{atag}", (0.168, 0.168, 0.004), (ax, 2.04, 0.130), MAT_GAUGE_GLASS, parent=root, bevel=0.0)
    add_cyl(f"Ammeter_ZeroScrew_{atag}", 0.009, 0.009, 0.016, (ax, 1.965, 0.130), MAT_BRASS, axis="Z_RUN", verts=10, parent=root, bevel=0.001)

# 3 Soviet GOST Phase Indicator Pilot Jewels centered between ammeters (L1 Yellow, L2 Green, L3 Red)
for jx, jmat, jtag in ((-0.055, MAT_JEWEL_YELLOW, "L1"), (0.0, MAT_JEWEL_GREEN, "L2"), (0.055, MAT_JEWEL_RED, "L3")):
    add_cyl(f"PhaseJewel_Bezel_{jtag}", 0.022, 0.022, 0.024, (jx, 2.04, 0.094), MAT_CHROME, axis="Z_RUN", verts=14, parent=root, bevel=0.002)
    add_cyl(f"PhaseJewel_Lens_{jtag}", 0.016, 0.012, 0.022, (jx, 2.04, 0.112), jmat, axis="Z_RUN", verts=14, parent=root, bevel=0.002)

# --- 3B. UPPER-MID SECTION: 3-Phase Copper Busbars + Ribbed Ceramic Standoffs + Arc Chutes ---
PHASE_XS = (-0.26, 0.0, 0.26)
for pi, px in enumerate(PHASE_XS):
    ptag = f"P{pi+1}"
    # Top live ceramic insulator standoff (3 ribbed porcelain sheds) + upper copper spring-jaw clip
    add_cyl(f"UpperInsulator_Core_{ptag}", 0.024, 0.028, 0.095, (px, 1.80, 0.125), MAT_CERAMIC_BROWN, axis="Z_RUN", verts=16, parent=root, bevel=0.002)
    for si, sz in enumerate((0.102, 0.126, 0.150)):
        add_cyl(f"UpperInsulator_Rib_{ptag}_{si}", 0.036, 0.032, 0.012, (px, 1.80, sz), MAT_CERAMIC_BROWN, axis="Z_RUN", verts=16, parent=root, bevel=0.001)
    # Upper live copper contact jaw (twin spring leaves)
    add_box(f"UpperJaw_Base_{ptag}", (0.068, 0.072, 0.022), (px, 1.80, 0.182), MAT_COPPER_BUS, parent=root, bevel=0.002)
    add_box(f"UpperJaw_LeafL_{ptag}", (0.010, 0.068, 0.078), (px - 0.018, 1.80, 0.222), MAT_COPPER_BUS, parent=root, bevel=0.001)
    add_box(f"UpperJaw_LeafR_{ptag}", (0.010, 0.068, 0.078), (px + 0.018, 1.80, 0.222), MAT_COPPER_BUS, parent=root, bevel=0.001)

    # Lower hinge ceramic insulator standoff + bottom copper knife-switch hinge pedestal
    add_cyl(f"LowerInsulator_Core_{ptag}", 0.024, 0.028, 0.095, (px, 1.50, 0.125), MAT_CERAMIC_BROWN, axis="Z_RUN", verts=16, parent=root, bevel=0.002)
    add_box(f"LowerHinge_Pedestal_{ptag}", (0.068, 0.066, 0.070), (px, 1.50, 0.200), MAT_COPPER_BUS, parent=root, bevel=0.002)
    add_cyl(f"LowerHinge_PivotBolt_{ptag}", 0.014, 0.014, 0.088, (px, 1.50, 0.220), MAT_BRASS, axis="X_RUN", verts=12, parent=root, bevel=0.001)

# Horizontal feeder copper busbars behind top jaws
for bi, by in enumerate((1.84, 1.76)):
    add_box(f"FeederCopperBus_{bi}", (0.74, 0.022, 0.010), (0.0, by, 0.168), MAT_COPPER_BUS, parent=root, bevel=0.001)

# Phenolic insulating arc-chute barrier fins between phases (L1|L2 and L2|L3)
for bx, btag in ((-0.13, "L"), (0.13, "R")):
    add_box(f"ArcChute_Barrier_{btag}", (0.016, 0.42, 0.24), (bx, 1.66, 0.20), MAT_BAKELITE_RED, parent=root, bevel=0.002)

# --- 3C. DRAGGABLE 3-PHASE COPPER KNIFE-SWITCH ASSEMBLY (KnifeSwitchPivot at (0.0, 1.50, 0.22)) ---
# Rotates around Godot +X from 0° (vertical CLOSED/ENGAGED into top jaws) to +68° (swung forward/down OPEN!)
KNIFE_PIVOT_LOC = (0.0, 1.50, 0.22)
knife_pivot = add_empty("KnifeSwitchPivot", KNIFE_PIVOT_LOC, parent=root)

for pi, px in enumerate(PHASE_XS):
    ptag = f"P{pi+1}"
    # Twin parallel heavy copper knife blades (0.32m tall from hinge up into top spring jaws!)
    add_box(f"KnifeBlade_L_{ptag}", (0.008, 0.33, 0.036), (px - 0.009, 0.165, 0.0), MAT_COPPER_BUS, parent=knife_pivot, bevel=0.001)
    add_box(f"KnifeBlade_R_{ptag}", (0.008, 0.33, 0.036), (px + 0.009, 0.165, 0.0), MAT_COPPER_BUS, parent=knife_pivot, bevel=0.001)
    # Brass blade clamping spacer stud near top of blade
    add_cyl(f"KnifeBlade_Clamp_{ptag}", 0.012, 0.012, 0.038, (px, 0.285, 0.012), MAT_BRASS, axis="X_RUN", verts=10, parent=knife_pivot, bevel=0.001)

# Insulated red Bakelite ganged 3-phase tie crossbar + cast-iron fork + knurled black Bakelite spaker grip!
add_box("KnifeSwitch_TieBar", (0.64, 0.034, 0.028), (0.0, 0.23, 0.044), MAT_BAKELITE_RED, parent=knife_pivot, bevel=0.003)
add_box("KnifeSwitch_ForkL", (0.020, 0.028, 0.075), (-0.11, 0.23, 0.088), MAT_CAST_IRON, parent=knife_pivot, bevel=0.002)
add_box("KnifeSwitch_ForkR", (0.020, 0.028, 0.075), (0.11, 0.23, 0.088), MAT_CAST_IRON, parent=knife_pivot, bevel=0.002)
add_cyl("KnifeSwitch_SpakerGrip", 0.024, 0.024, 0.28, (0.0, 0.23, 0.128), MAT_BAKELITE, axis="X_RUN", verts=16, parent=knife_pivot, bevel=0.003)
add_cyl("KnifeSwitch_GripCollarL", 0.030, 0.030, 0.018, (-0.125, 0.23, 0.128), MAT_HAZARD_YELLOW, axis="X_RUN", verts=14, parent=knife_pivot, bevel=0.001)
add_cyl("KnifeSwitch_GripCollarR", 0.030, 0.030, 0.018, (0.125, 0.23, 0.128), MAT_HAZARD_YELLOW, axis="X_RUN", verts=14, parent=knife_pivot, bevel=0.001)

# --- 3D. LOWER-MID SECTION: Twin White Porcelain Cylindrical HV Fuses (ПК-6, Y = 1.24) ---
for fi, fx in enumerate((-0.20, 0.20)):
    ftag = f"F{fi+1}"
    # Upper & lower copper spring-clip fuse holders mounted on brown ceramic standoffs
    for fy_off, end_tag in ((0.145, "Top"), (-0.145, "Bot")):
        add_cyl(f"Fuse_Standoff_{ftag}_{end_tag}", 0.022, 0.025, 0.075, (fx, 1.24 + fy_off, 0.115), MAT_CERAMIC_BROWN, axis="Z_RUN", verts=14, parent=root, bevel=0.002)
        add_box(f"Fuse_Clip_{ftag}_{end_tag}", (0.095, 0.044, 0.068), (fx, 1.24 + fy_off, 0.175), MAT_COPPER_BUS, parent=root, bevel=0.002)
    # Glazed white porcelain cylindrical HV fuse barrel (R = 0.042m, L = 0.24m) + brass end ferrules + red striker pin!
    add_cyl(f"Fuse_PorcelainBarrel_{ftag}", 0.042, 0.042, 0.22, (fx, 1.24, 0.185), MAT_PORCELAIN_WHITE, axis="Y_UP", verts=22, parent=root, bevel=0.002)
    add_cyl(f"Fuse_BrassCapTop_{ftag}", 0.045, 0.045, 0.056, (fx, 1.24 + 0.135, 0.185), MAT_BRASS, axis="Y_UP", verts=22, parent=root, bevel=0.002)
    add_cyl(f"Fuse_BrassCapBot_{ftag}", 0.045, 0.045, 0.056, (fx, 1.24 - 0.135, 0.185), MAT_BRASS, axis="Y_UP", verts=22, parent=root, bevel=0.002)
    add_cyl(f"Fuse_RedStriker_{ftag}", 0.012, 0.012, 0.024, (fx, 1.24 + 0.172, 0.185), MAT_ALARM_RED, axis="Y_UP", verts=12, parent=root, bevel=0.001)

# Central RT-40 Overload Relay Module mounted cleanly between the twin porcelain fuses
add_box("Relay_RT40_Housing", (0.14, 0.17, 0.10), (0.0, 1.24, 0.132), MAT_BAKELITE, parent=root, bevel=0.003)
add_box("Relay_RT40_Coil", (0.085, 0.095, 0.055), (0.0, 1.24, 0.165), MAT_COPPER_BUS, parent=root, bevel=0.002)
add_box("Relay_RT40_GlassCover", (0.12, 0.15, 0.012), (0.0, 1.24, 0.192), MAT_GAUGE_GLASS, parent=root, bevel=0.001)

# --- 3E. BOTTOM SECTION: 6-Pole Terminal Block & Curved Braided Cloth-Insulated HV Cables ---
add_box("TerminalBlock_Body", (0.68, 0.075, 0.068), (0.0, 1.00, 0.125), MAT_BAKELITE, parent=root, bevel=0.003)
for ti in range(6):
    tx = -0.275 + ti * 0.11
    add_cyl(f"Terminal_BrassLug_{ti}", 0.015, 0.015, 0.032, (tx, 1.00, 0.168), MAT_BRASS, axis="Z_RUN", verts=10, parent=root, bevel=0.001)

# 6 Swept Braided Cloth-Insulated HV Cables connecting knife hinges -> fuses -> terminal block -> bottom cable glands!
cable_routes = [
    ("Cable_L1_Feed", [(-0.26, 1.50, 0.17), (-0.34, 1.40, 0.16), (-0.36, 1.18, 0.15), (-0.275, 1.00, 0.15)], MAT_CLOTH_CABLE),
    ("Cable_L2_Feed", [(0.0, 1.50, 0.17), (-0.06, 1.40, 0.12), (-0.06, 1.12, 0.12), (-0.055, 1.00, 0.15)], MAT_CLOTH_CABLE_ALT),
    ("Cable_L3_Feed", [(0.26, 1.50, 0.17), (0.34, 1.40, 0.16), (0.36, 1.18, 0.15), (0.275, 1.00, 0.15)], MAT_CLOTH_CABLE),
    ("Cable_FuseL_Out", [(-0.20, 1.09, 0.17), (-0.20, 1.04, 0.16), (-0.165, 1.00, 0.15)], MAT_CLOTH_CABLE_ALT),
    ("Cable_FuseR_Out", [(0.20, 1.09, 0.17), (0.20, 1.04, 0.16), (0.165, 1.00, 0.15)], MAT_CLOTH_CABLE_ALT),
    ("Cable_AmmeterLoom", [(-0.25, 1.94, 0.11), (-0.40, 1.88, 0.11), (-0.42, 1.45, 0.11), (-0.38, 1.04, 0.12)], MAT_CLOTH_CABLE),
]
for cname, cpts, cmat in cable_routes:
    add_swept_cable(cname, cpts, 0.015, cmat, segs=12, parent=root)

# ==============================================================================
# 4. SIDE MAINTENANCE DOORWAY & GLOWING RED CAGED "ВЫХОД" EXIT SIGN
#    Centered at Godot X = -3.00 (North along East wall, cleanly clear of Pipe Bracket 1 & Col 2!)
# ==============================================================================
DOOR_X = -3.00
doorway_root = add_empty("SideMaintenanceDoorway", (DOOR_X, 0.0, 0.0), parent=root)

# Heavy Welded Steel Doorway Channel Frame (W = 1.24m, H = 2.20m) flush against wall Z=0.0
add_box("MaintDoor_JambL", (0.11, 2.22, 0.14), (-0.57, 1.11, 0.07), MAT_CAST_IRON, parent=doorway_root, bevel=0.004)
add_box("MaintDoor_JambR", (0.11, 2.22, 0.14), (0.57, 1.11, 0.07), MAT_CAST_IRON, parent=doorway_root, bevel=0.004)
add_box("MaintDoor_Header", (1.25, 0.12, 0.15), (0.0, 2.20, 0.075), MAT_CAST_IRON, parent=doorway_root, bevel=0.004)
add_box("MaintDoor_Threshold", (1.24, 0.045, 0.16), (0.0, 0.0225, 0.08), MAT_DARK_STEEL, parent=doorway_root, bevel=0.003)

# Recessed Riveted Steel Maintenance Door Slab + Kickplate + Stiffener + Lever Handle
add_box("MaintDoor_Slab", (1.03, 2.10, 0.065), (0.0, 1.09, 0.045), MAT_DARK_GREEN, parent=doorway_root, bevel=0.004)
add_box("MaintDoor_Kickplate", (0.98, 0.36, 0.014), (0.0, 0.24, 0.082), MAT_DARK_STEEL, parent=doorway_root, bevel=0.002)
add_box("MaintDoor_MidRail", (0.98, 0.09, 0.018), (0.0, 1.12, 0.084), MAT_CAST_IRON, parent=doorway_root, bevel=0.002)
add_box("MaintDoor_SignPlate", (0.48, 0.12, 0.010), (0.0, 1.66, 0.082), MAT_PLACARD_WHITE, parent=doorway_root, bevel=0.002)
# 3 Steel Barrel Hinges on Left + Lever Handle on Right
for mhi, mhy in enumerate((0.36, 1.12, 1.88)):
    add_cyl(f"MaintDoor_Hinge_{mhi}", 0.018, 0.018, 0.10, (-0.51, mhy, 0.095), MAT_CAST_IRON, axis="Y_UP", verts=12, parent=doorway_root, bevel=0.002)
add_box("MaintDoor_LockPlate", (0.065, 0.20, 0.016), (0.41, 1.04, 0.084), MAT_CAST_IRON, parent=doorway_root, bevel=0.002)
add_cyl("MaintDoor_HandleStem", 0.015, 0.015, 0.065, (0.41, 1.06, 0.112), MAT_CHROME, axis="Z_RUN", verts=12, parent=doorway_root, bevel=0.001)
add_box("MaintDoor_HandleLever", (0.14, 0.026, 0.022), (0.35, 1.06, 0.140), MAT_CHROME, parent=doorway_root, bevel=0.003)

# --- GLOWING RED CAGED "ВЫХОД" EXIT SIGN LANTERN (centered above doorway at Y = 2.46m!) ---
EXIT_Y = 2.46
add_box("ExitSign_BackMount", (0.64, 0.25, 0.022), (0.0, EXIT_Y, 0.011), MAT_CAST_IRON, parent=doorway_root, bevel=0.003)
add_box("ExitSign_Housing", (0.58, 0.22, 0.13), (0.0, EXIT_Y, 0.075), MAT_DARK_STEEL, parent=doorway_root, bevel=0.004)
add_box("ExitSign_CrimsonLens", (0.52, 0.165, 0.018), (0.0, EXIT_Y, 0.138), MAT_EXIT_LENS_RED, parent=doorway_root, bevel=0.002)
# Conduit power stub feeding exit lantern from wall
add_cyl("ExitSign_ConduitStub", 0.016, 0.016, 0.22, (0.34, EXIT_Y, 0.06), MAT_DARK_STEEL, axis="X_RUN", verts=10, parent=doorway_root, bevel=0.001)
add_box("ExitSign_JunctionBox", (0.09, 0.09, 0.07), (0.46, EXIT_Y, 0.035), MAT_CAST_IRON, parent=doorway_root, bevel=0.002)

# Welded Dark-Steel Protective Wire Guard Cage around the glowing red ВЫХОД lantern!
# Bars frame top/bottom & sides cleanly so the Cyrillic "ВЫХОД" letters remain 100% readable!
for c_y in (EXIT_Y - 0.095, EXIT_Y - 0.068, EXIT_Y + 0.068, EXIT_Y + 0.095):
    add_cyl(f"ExitSign_CageBarH_{int((c_y - EXIT_Y)*100)}", 0.0045, 0.0045, 0.60, (0.0, c_y, 0.168), MAT_CAST_IRON, axis="X_RUN", verts=8, parent=doorway_root, bevel=0.0)
for c_x in (-0.29, -0.225, 0.225, 0.29):
    add_cyl(f"ExitSign_CageBarV_{int(c_x*100)}", 0.0045, 0.0045, 0.21, (c_x, EXIT_Y, 0.168), MAT_CAST_IRON, axis="Y_UP", verts=8, parent=doorway_root, bevel=0.0)
# 4 Cage stand-off struts tying wire guard cleanly back into lantern housing
for cx_s in (-0.29, 0.29):
    for cy_s in (-0.095, 0.095):
        add_cyl(f"ExitSign_CageStrut_{int(cx_s*10)}_{int(cy_s*100)}", 0.006, 0.006, 0.055, (cx_s, EXIT_Y + cy_s, 0.142), MAT_CAST_IRON, axis="Z_RUN", verts=8, parent=doorway_root, bevel=0.0)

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


def _collect_mesh_descendants(parent_obj):
    out = []
    for ch in parent_obj.children:
        if ch.type == "MESH":
            out.append(ch)
        out.extend(_collect_mesh_descendants(ch))
    return out


def merge_meshes_for_batching():
    bpy.context.view_layer.update()
    door_meshes = set(_collect_mesh_descendants(door_pivot))
    knife_meshes = set(_collect_mesh_descendants(knife_pivot))
    all_meshes = _collect_mesh_descendants(root)

    by_mat = {}
    for obj in all_meshes:
        if obj in door_meshes or obj in knife_meshes or obj.name.startswith("Ammeter_Glass_"):
            continue
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)

    for mname, objs in by_mat.items():
        _join_objects(objs, f"HV_Static_{mname}", root)

    _join_objects(list(door_meshes), "HV_DoorMesh", door_pivot)
    _join_objects(list(knife_meshes), "HV_KnifeMesh", knife_pivot)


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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct beveled CAD parts.")
