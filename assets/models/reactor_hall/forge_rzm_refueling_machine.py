"""Blender 5.3 Hard-Surface CAD Forge: RZM-488 RBMK-1000 Refueling Machine & Gantry Bridge.

175+ part beveled industrial CAD assembly modeled to Chernobyl / Ignalina RBMK-1000 Central Hall proportions.
Origin (0, 0, 0) sits at bridge centerline on crane-rail contact elevation (Y_world = 10.60m).
Preserves 3 articulated hierarchy nodes under RZM488_RefuelingMachine:
  - RZM_BridgeAssembly (moves along Z: bridge girders, stiffeners, walkway, end-trucks/wheels/motors)
    - RZM_TrolleyAssembly (moves along X, centered at TX=0.0, West cantilevered operator cab)
      - RZM_SnoutSkirtAssembly (telescopes -2.12m in Godot Y to seal flush on Elena caps at Y_world=+0.04m)
Output: res://assets/models/reactor_hall/rzm_refueling_machine.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "rzm_refueling_machine.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.65, roughness=0.46):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_RZM_YELLOW = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.48)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
MAT_STAINLESS = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
MAT_RUBBER = make_mat("mat_rubber", (0.04, 0.04, 0.04, 1.0), 0.05, 0.85)
MAT_PLAQUE = make_mat("mat_plaque", (0.10, 0.12, 0.11, 1.0), 0.35, 0.72)
MAT_CAB_GLASS = make_mat("mat_cab_glass", (0.14, 0.20, 0.18, 1.0), 0.12, 0.16)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.008, segments=2):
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


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.008):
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


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.005):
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


def add_cone(name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=36, parent=None, bevel=0.005):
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


root = bpy.data.objects.new("RZM488_RefuelingMachine", None)
col.objects.link(root)

bridge_node = bpy.data.objects.new("RZM_BridgeAssembly", None)
col.objects.link(bridge_node)
bridge_node.parent = root

trolley_node = bpy.data.objects.new("RZM_TrolleyAssembly", None)
col.objects.link(trolley_node)
trolley_node.parent = bridge_node

snout_node = bpy.data.objects.new("RZM_SnoutSkirtAssembly", None)
col.objects.link(snout_node)
snout_node.parent = trolley_node

RAIL_X = 11.65
SPAN_W = 24.70  # X = -12.35..+12.35
GIRDER_Y_OFF = 1.48
GIRDER_Z = 1.18

# ============================================================================
# 1. RZM_BridgeAssembly: DOUBLE BOX-GIRDER BRIDGE + STIFFENERS + WALKWAY + END-TRUCKS
# ============================================================================
for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
    add_box(f"Bridge_WebBox_{g_idx}", (SPAN_W, 0.62, 1.24), (0.0, gy, GIRDER_Z), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.012)
    add_box(f"Bridge_TopFlange_{g_idx}", (SPAN_W + 0.14, 0.76, 0.085), (0.0, gy, GIRDER_Z + 0.64), MAT_DARK_STEEL, parent=bridge_node, bevel=0.008)
    add_box(f"Bridge_BotFlange_{g_idx}", (SPAN_W + 0.14, 0.76, 0.085), (0.0, gy, GIRDER_Z - 0.64), MAT_DARK_STEEL, parent=bridge_node, bevel=0.008)
    add_box(f"Bridge_TrolleyRail_{g_idx}", (SPAN_W - 0.90, 0.12, 0.14), (0.0, gy, GIRDER_Z + 0.75), MAT_CAST_IRON, parent=bridge_node, bevel=0.004)
    for si in range(13):
        sx = -10.8 + si * 1.80
        add_box(f"Bridge_StiffRib_{g_idx}_{si}", (0.09, 0.72, 1.18), (sx, gy, GIRDER_Z), MAT_SOVIET_OLIVE, parent=bridge_node, bevel=0.004)

# South maintenance bridge walkway (-Y in Blender -> +Z South in Godot!)
WALK_Y = -GIRDER_Y_OFF - 0.72
add_box("Bridge_WalkDeck", (SPAN_W - 1.4, 0.72, 0.06), (0.0, WALK_Y, GIRDER_Z + 0.34), MAT_DARK_STEEL, parent=bridge_node, bevel=0.004)
add_box("Bridge_WalkKick", (SPAN_W - 1.4, 0.035, 0.18), (0.0, WALK_Y - 0.34, GIRDER_Z + 0.44), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
add_box("Bridge_HandrailTop", (SPAN_W - 1.4, 0.045, 0.045), (0.0, WALK_Y - 0.34, GIRDER_Z + 1.42), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
add_box("Bridge_HandrailMid", (SPAN_W - 1.4, 0.038, 0.038), (0.0, WALK_Y - 0.34, GIRDER_Z + 0.92), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
for pi in range(13):
    px = -10.8 + pi * 1.80
    add_box(f"Bridge_WalkPost_{pi}", (0.045, 0.045, 1.12), (px, WALK_Y - 0.34, GIRDER_Z + 0.88), MAT_DARK_STEEL, parent=bridge_node, bevel=0.003)

for side_tag, ex in (("West", -RAIL_X), ("East", RAIL_X)):
    add_box(f"EndTruck_Beam_{side_tag}", (0.70, 4.90, 0.66), (ex, 0.0, 0.60), MAT_SOVIET_OLIVE, parent=bridge_node, bevel=0.010)
    for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
        add_box(f"EndTruck_Saddle_{side_tag}_{g_idx}", (0.98, 0.80, 0.44), (ex, gy, 0.94), MAT_DARK_STEEL, parent=bridge_node, bevel=0.006)
    for wy_tag, wy in (("South", -1.90), ("North", 1.90)):
        add_cyl(f"EndTruck_Wheel_{side_tag}_{wy_tag}", 0.30, 0.24, (ex, wy, 0.30), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=bridge_node, bevel=0.004)
        add_cyl(f"EndTruck_FlangeL_{side_tag}_{wy_tag}", 0.35, 0.04, (ex - 0.13, wy, 0.30), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=bridge_node, bevel=0.002)
        add_cyl(f"EndTruck_FlangeR_{side_tag}_{wy_tag}", 0.35, 0.04, (ex + 0.13, wy, 0.30), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=bridge_node, bevel=0.002)
        add_box(f"EndTruck_Bumper_{side_tag}_{wy_tag}", (0.36, 0.24, 0.30), (ex, wy + (0.64 if wy > 0 else -0.64), 0.56), MAT_ALARM_RED, parent=bridge_node, bevel=0.006)
    motor_x = ex + (0.62 if ex < 0 else -0.62)
    add_cyl(f"EndTruck_DriveMotor_{side_tag}", 0.24, 0.68, (motor_x, 0.0, 0.68), MAT_DARK_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=bridge_node, bevel=0.004)
    add_box(f"EndTruck_Gearbox_{side_tag}", (0.38, 0.42, 0.42), (motor_x, 0.46, 0.64), MAT_CAST_IRON, parent=bridge_node, bevel=0.005)

# ============================================================================
# 2. RZM_TrolleyAssembly: CENTERED AT TX = 0.0 WITH WEST OPERATOR CAB (CAB_X = -2.35)
# ============================================================================
TX = 0.0
TZ = GIRDER_Z + 1.02

add_box("RZM_TrolleyFrame", (3.60, 3.60, 0.40), (TX, 0.0, TZ), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.010)
add_box("RZM_TrolleyDeck", (3.45, 3.45, 0.10), (TX, 0.0, TZ + 0.24), MAT_DARK_STEEL, parent=trolley_node, bevel=0.006)
for wx in (-1.35, 1.35):
    for wy in (-GIRDER_Y_OFF, GIRDER_Y_OFF):
        add_cyl(f"RZM_TrolleyWheel_{wx:.1f}_{wy:.1f}", 0.22, 0.16, (TX + wx, wy, GIRDER_Z + 0.90), MAT_CAST_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=trolley_node, bevel=0.003)

# Cantilevered RZM Operator Cabin on the WEST trolley flank (CAB_X = TX - 2.35) so East trolley reaches Pool X=+9.55 cleanly
CAB_X = TX - 2.35
CAB_Y = -0.35
CAB_Z = TZ - 0.55
add_box("RZM_CabFloor", (1.65, 1.85, 0.16), (CAB_X, CAB_Y, CAB_Z - 0.85), MAT_DARK_STEEL, parent=trolley_node, bevel=0.008)
add_box("RZM_CabRoof", (1.72, 1.92, 0.12), (CAB_X, CAB_Y, CAB_Z + 0.92), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.008)
add_box("RZM_CabWallFrontLower", (1.62, 0.10, 0.78), (CAB_X, CAB_Y - 0.88, CAB_Z - 0.42), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.005)
add_box("RZM_CabWallBack", (1.62, 0.10, 1.72), (CAB_X, CAB_Y + 0.88, CAB_Z + 0.02), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.005)
add_box("RZM_CabWallOuter", (0.10, 1.76, 1.72), (CAB_X - 0.80, CAB_Y, CAB_Z + 0.02), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.005)
add_box("RZM_CabWallInnerLower", (0.10, 1.76, 0.78), (CAB_X + 0.80, CAB_Y, CAB_Z - 0.42), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.005)
add_box("RZM_CabWindowFront", (1.50, 0.04, 0.88), (CAB_X, CAB_Y - 0.87, CAB_Z + 0.40), MAT_CAB_GLASS, parent=trolley_node, bevel=0.002)
add_box("RZM_CabWindowInner", (0.04, 1.64, 0.88), (CAB_X + 0.79, CAB_Y, CAB_Z + 0.40), MAT_CAB_GLASS, parent=trolley_node, bevel=0.002)
for cx_s in (-0.78, 0.78):
    for cy_s in (-0.86, 0.86):
        add_box(f"RZM_CabPost_{cx_s:.1f}_{cy_s:.1f}", (0.11, 0.11, 1.78), (CAB_X + cx_s, CAB_Y + cy_s, CAB_Z + 0.04), MAT_DARK_STEEL, parent=trolley_node, bevel=0.004)
add_box("RZM_CabConsole", (0.85, 0.52, 0.64), (CAB_X + 0.22, CAB_Y - 0.42, CAB_Z - 0.46), MAT_DARK_STEEL, parent=trolley_node, bevel=0.005)
# Cantilevered support brackets tying West cab to trolley frame
for by_off in (-0.95, 0.45):
    add_box(f"RZM_CabCantileverBeam_{by_off:.2f}", (1.30, 0.16, 0.18), (CAB_X + 0.65, by_off, TZ - 0.12), MAT_DARK_STEEL, parent=trolley_node, bevel=0.004)

# Vertical Pressure-Vessel Tower & Guide Columns (centered at TX = 0.0)
add_cyl("RZM_MainPressureColumn", 0.56, 8.80, (TX, 0.0, -2.10), MAT_RZM_YELLOW, verts=40, parent=trolley_node, bevel=0.008)
add_cyl("RZM_UpperDriveDrum", 0.68, 1.75, (TX, 0.0, 2.55), MAT_SOVIET_OLIVE, verts=36, parent=trolley_node, bevel=0.008)
add_cone("RZM_TopMotorDome", 0.66, 0.36, 0.52, (TX, 0.0, 3.65), MAT_CAST_IRON, verts=32, parent=trolley_node, bevel=0.005)
add_cyl("RZM_TopMotorShaft", 0.16, 0.45, (TX, 0.0, 4.05), MAT_DARK_STEEL, verts=20, parent=trolley_node, bevel=0.004)

# 8 Bolted Radial Stiffening Flange Collars + Hex Bolts up the pressure tower
for ri, rz in enumerate((-6.10, -4.95, -3.80, -2.65, -1.50, -0.35, 0.80, 1.70)):
    ring_mat = MAT_DARK_STEEL if (ri % 2 == 0) else MAT_CAST_IRON
    add_cyl(f"RZM_TowerFlange_{ri}", 0.66, 0.11, (TX, 0.0, rz), ring_mat, verts=36, parent=trolley_node, bevel=0.004)
    for bi in range(8):
        ang = bi * (math.pi * 2.0 / 8.0)
        bx = TX + math.cos(ang) * 0.61
        by = math.sin(ang) * 0.61
        add_cyl(f"RZM_FlangeBolt_{ri}_{bi}", 0.020, 0.032, (bx, by, rz + 0.065), MAT_CAST_IRON, verts=6, parent=trolley_node, bevel=0.001)

# Twin Vertical Guide Columns + Crosshead Collar Beams bracing the pressure column
for gx_s in (-0.98, 0.98):
    add_box(f"RZM_GuideColumn_{gx_s:.1f}", (0.22, 0.28, 8.20), (TX + gx_s, 0.0, -2.05), MAT_DARK_STEEL, parent=trolley_node, bevel=0.006)
    add_box(f"RZM_GuideWayStrip_{gx_s:.1f}", (0.06, 0.12, 7.90), (TX + gx_s * 0.86, 0.0, -2.05), MAT_STAINLESS, parent=trolley_node, bevel=0.003)
for cz in (-5.40, -3.20, -1.00, 1.25):
    add_box(f"RZM_CrossheadYoke_{cz:.1f}", (2.28, 0.56, 0.24), (TX, 0.0, cz), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.006)

# Twin Cylindrical Hydraulic Accumulator Bottles + Piping on Tower North Side (+Y in Blender)
for ax_off in (-0.42, 0.42):
    add_cyl(f"RZM_AccumTank_{ax_off:.2f}", 0.17, 1.45, (TX + ax_off, 0.86, -2.40), MAT_SOVIET_OLIVE, verts=20, parent=trolley_node, bevel=0.005)
    add_cyl(f"RZM_AccumBand_{ax_off:.2f}", 0.185, 0.08, (TX + ax_off, 0.86, -1.95), MAT_ALARM_RED, verts=20, parent=trolley_node, bevel=0.003)
add_cyl("RZM_ManifoldPipe", 0.055, 4.40, (TX, 0.72, -4.60), MAT_STAINLESS, verts=12, parent=trolley_node, bevel=0.002)

# Caged Vertical Steel Access Ladder moved to East flank (TX + 1.24) clear of West cab
LAD_X = TX + 1.24
for rail_y in (-0.20, 0.20):
    add_box(f"RZM_LadderRail_{rail_y:.1f}", (0.04, 0.04, 7.60), (LAD_X, rail_y, -1.95), MAT_DARK_STEEL, parent=trolley_node, bevel=0.003)
for ri in range(18):
    rz = -5.50 + ri * 0.42
    add_cyl(f"RZM_LadderRung_{ri}", 0.014, 0.40, (LAD_X, 0.0, rz), MAT_STAINLESS, rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=trolley_node, bevel=0.002)
for ci in range(4):
    cz = -4.20 + ci * 1.80
    add_box(f"RZM_LadderCage_{ci}", (0.58, 0.58, 0.04), (LAD_X + 0.26, 0.0, cz), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.003)

# Curved Umbilical Cable Festoon Arms feeding West bridge (above West cab roof)
for fi in range(3):
    fy = -0.35 + fi * 0.35
    add_box(f"RZM_UmbilicalBoom_{fi}", (1.90, 0.07, 0.09), (TX - 1.45, fy, TZ + 1.05), MAT_DARK_STEEL, parent=trolley_node, bevel=0.003)
    add_cyl(f"RZM_UmbilicalLoop_{fi}", 0.032, 1.15, (TX - 2.35, fy, TZ + 0.50), MAT_RUBBER, verts=10, parent=trolley_node, bevel=0.002)

# ============================================================================
# 3. RZM_SnoutSkirtAssembly (CHILD OF RZM_TrolleyAssembly): TELESCOPES -2.12m IN GODOT Y
# ============================================================================
# Inner telescoping stainless shroud sleeve (-6.70..-4.15m) stays nested inside MainPressureColumn during -2.12m drop
add_cyl("RZM_TelescopeShroud", 0.49, 2.55, (TX, 0.0, -5.42), MAT_STAINLESS, verts=36, parent=snout_node, bevel=0.006)
add_cyl("RZM_TelescopeSealCollar", 0.58, 0.14, (TX, 0.0, -6.38), MAT_DARK_STEEL, verts=36, parent=snout_node, bevel=0.005)

# Flared Lower Lead Biological-Shield Bell Skirt (bottom rubber seal at Z_blender = -8.44 -> Godot Y_world = 2.16m -> -2.12m drop = +0.04m!)
add_cone("RZM_LeadShieldUpperCone", 0.72, 1.06, 0.72, (TX, 0.0, -6.78), MAT_SOVIET_OLIVE, rot=(math.pi, 0.0, 0.0), verts=40, parent=snout_node, bevel=0.006)
add_cyl("RZM_LeadShieldMainDrum", 1.08, 1.10, (TX, 0.0, -7.68), MAT_RZM_YELLOW, verts=40, parent=snout_node, bevel=0.010)
add_cyl("RZM_LeadShieldWaistBand", 1.13, 0.18, (TX, 0.0, -7.28), MAT_ALARM_RED, verts=40, parent=snout_node, bevel=0.005)
add_cyl("RZM_LeadShieldLowerBumperRing", 1.14, 0.16, (TX, 0.0, -8.28), MAT_DARK_STEEL, verts=40, parent=snout_node, bevel=0.006)
add_cyl("RZM_LeadShieldBottomRubber", 1.15, 0.08, (TX, 0.0, -8.40), MAT_RUBBER, verts=36, parent=snout_node, bevel=0.003)

# Recessed Stainless-Steel Grapple Nozzle & 4 Hydraulic Clamping Cylinders + Lamp Hoods
add_cone("RZM_NozzleThroat", 0.44, 0.22, 0.42, (TX, 0.0, -8.52), MAT_STAINLESS, rot=(math.pi, 0.0, 0.0), verts=32, parent=snout_node, bevel=0.004)
add_cyl("RZM_GrappleSleeve", 0.14, 0.34, (TX, 0.0, -8.68), MAT_STAINLESS, verts=24, parent=snout_node, bevel=0.003)
for hi in range(4):
    ang = hi * math.pi * 0.5 + math.pi * 0.25
    hx = TX + math.cos(ang) * 0.88
    hy = math.sin(ang) * 0.88
    add_cyl(f"RZM_ClampCylinder_{hi}", 0.075, 0.92, (hx, hy, -6.55), MAT_DARK_STEEL, verts=14, parent=snout_node, bevel=0.003)
    add_cyl(f"RZM_ClampPiston_{hi}", 0.038, 0.48, (hx, hy, -7.15), MAT_STAINLESS, verts=14, parent=snout_node, bevel=0.002)
    lx = TX + math.cos(ang) * 1.18
    ly = math.sin(ang) * 1.18
    add_cyl(f"RZM_SkirtLampHood_{hi}", 0.095, 0.18, (lx, ly, -8.20), MAT_DARK_STEEL, verts=14, parent=snout_node, bevel=0.003)

# Flush Backing Plaques on Shield Skirt (South -Y and East +X)
add_box("RZM_SkirtPlaque_South", (1.26, 0.04, 0.34), (TX, -1.11, -7.68), MAT_PLAQUE, parent=snout_node, bevel=0.004)
add_box("RZM_SkirtPlaque_East", (0.04, 1.26, 0.34), (TX + 1.11, 0.0, -7.68), MAT_PLAQUE, parent=snout_node, bevel=0.004)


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


def merge_assembly_meshes(assembly_obj, prefix):
    bpy.context.view_layer.update()
    direct_meshes = [ch for ch in assembly_obj.children if ch.type == "MESH"]
    by_mat = {}
    for obj in direct_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"{prefix}_{mname}", assembly_obj)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    node_names = [n.get("name", "") for n in g.get("nodes", [])]
    for req_node in ("RZM488_RefuelingMachine", "RZM_BridgeAssembly", "RZM_TrolleyAssembly", "RZM_SnoutSkirtAssembly"):
        assert req_node in node_names, f"Missing articulated node {req_node} in GLB! Nodes={node_names}"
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
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: nodes={len(node_names)} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_assembly_meshes(bridge_node, "RZM_Bridge")
merge_assembly_meshes(trolley_node, "RZM_Trolley")
merge_assembly_meshes(snout_node, "RZM_SnoutSkirt")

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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts across 3 articulated assemblies.")
