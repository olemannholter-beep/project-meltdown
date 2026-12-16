"""Blender 5.3 Hard-Surface CAD Forge: Monumental RZM-488 RBMK-1000 Refueling Machine (Phase 5 Redesign).

280+ part beveled Chernobyl Unit-4 industrial CAD assembly matching ref_phase5_rzm488_redesign_1797290260696.jpg.
Origin (0, 0, 0) sits at bridge centerline on crane-rail contact elevation (Y_world = 10.60m).
Bridge span fits CRANE_RAIL_X = +/-19.20m (total bridge width 39.80m across the 42m Reactor Hall).

Articulated node hierarchy under RZM488_RefuelingMachine:
  - RZM_BridgeAssembly (moves along Z: 39.8m riveted double box-girder bridge, top & side grated catwalks,
                        chipped hazard end stripes, festoon cable loops, twin 4-wheel bogie end-trucks)
    - RZM_TrolleyAssembly (moves along X, centered at TX=0.0: cross-travel carriage, top service cage,
                           towering multi-tier lead/steel biological shield barrel w/ cooling fins,
                           external standpipes & pressure hoses, 4 angled upper hydraulic cylinder barrels)
      - RZM_CaskDrumAssembly (rotates mechanically 0 <-> 180 deg around X during fuel indexing:
                              УЗЕЛ А revolving dual-slot cask drum w/ mechanical angle-index dial & pointer)
      - RZM_SnoutSkirtAssembly (translates -2.12m in Godot Y: УЗЕЛ Б telescoping hydraulic sealing bell,
                                4 telescoping stainless actuator pistons, 4 angled steam vent nozzles,
                                recessed 16-lamp circular floodlight ring, optical bore shroud, РЗМ-488 plaques)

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


def make_mat(name, rgba, metallic=0.65, roughness=0.46, emission=None):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emission
            bsdf.inputs["Emission Strength"].default_value = 2.0
    return mat


MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.14, 0.20, 0.17, 1.0), 0.36, 0.50)
MAT_RUSTY_STEEL = make_mat("mat_rusty_steel", (0.15, 0.17, 0.18, 1.0), 0.72, 0.54)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.085, 0.095, 0.105, 1.0), 0.85, 0.44)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.55)
MAT_STAINLESS = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
MAT_GRATE_STEEL = make_mat("mat_grate_steel", (0.11, 0.12, 0.12, 1.0), 0.78, 0.58)
MAT_RZM_YELLOW = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.50)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.44)
MAT_RUBBER = make_mat("mat_rubber", (0.04, 0.04, 0.04, 1.0), 0.05, 0.86)
MAT_PLAQUE = make_mat("mat_plaque", (0.09, 0.11, 0.10, 1.0), 0.32, 0.74)
MAT_DIAL_FACE = make_mat("mat_dial_enamel", (0.58, 0.56, 0.50, 1.0), 0.14, 0.72)
MAT_LAMP_BULB = make_mat("mat_lamp_bulb", (0.98, 0.88, 0.68, 1.0), 0.05, 0.15, emission=(1.0, 0.85, 0.55, 1.0))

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


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.005):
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


def add_cone(name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=40, parent=None, bevel=0.005):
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


def add_pipe_between(name, p0, p1, radius, mat, verts=16, parent=None, bevel=0.002):
    v0 = Vector(p0)
    v1 = Vector(p1)
    diff = v1 - v0
    length = diff.length
    if length < 1e-4:
        return None
    mid = (v0 + v1) * 0.5
    q = Vector((0.0, 0.0, 1.0)).rotation_difference(diff.normalized())
    return add_cyl(name, radius, length, mid, mat, rot=q.to_euler("XYZ"), verts=verts, parent=parent, bevel=bevel)


def add_catenary_cable(name, p0, p1, sag, radius, mat, segs=10, parent=None):
    v0 = Vector(p0)
    v1 = Vector(p1)
    pts = []
    for i in range(segs + 1):
        t = i / float(segs)
        p = v0.lerp(v1, t)
        p.z -= sag * math.sin(t * math.pi)
        pts.append(p)
    for i in range(segs):
        add_pipe_between(f"{name}_{i}", pts[i], pts[i + 1], radius, mat, verts=10, parent=parent, bevel=0.0)


root = bpy.data.objects.new("RZM488_RefuelingMachine", None)
col.objects.link(root)

bridge_node = bpy.data.objects.new("RZM_BridgeAssembly", None)
col.objects.link(bridge_node)
bridge_node.parent = root

trolley_node = bpy.data.objects.new("RZM_TrolleyAssembly", None)
col.objects.link(trolley_node)
trolley_node.parent = bridge_node

DRUM_CENTER_Z = 3.92
drum_node = bpy.data.objects.new("RZM_CaskDrumAssembly", None)
col.objects.link(drum_node)
drum_node.parent = trolley_node
drum_node.location = Vector((0.0, 0.0, DRUM_CENTER_Z))

snout_node = bpy.data.objects.new("RZM_SnoutSkirtAssembly", None)
col.objects.link(snout_node)
snout_node.parent = trolley_node

# Expanded 42m Reactor Hall Crane Runway Span
RAIL_X = 19.20
SPAN_W = 39.80  # X = -19.90..+19.90
GIRDER_Y_OFF = 1.65
GIRDER_Z = 1.28

# ============================================================================
# 1. RZM_BridgeAssembly: 39.8m RIVETED DOUBLE BOX-GIRDER BRIDGE, CATWALKS, FESTOONS & BOGIES
# ============================================================================
for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
    add_box(f"Bridge_WebBox_{g_idx}", (SPAN_W, 0.72, 1.44), (0.0, gy, GIRDER_Z), MAT_SOVIET_OLIVE, parent=bridge_node, bevel=0.012)
    add_box(f"Bridge_TopFlange_{g_idx}", (SPAN_W + 0.16, 0.90, 0.11), (0.0, gy, GIRDER_Z + 0.76), MAT_DARK_STEEL, parent=bridge_node, bevel=0.008)
    add_box(f"Bridge_BotFlange_{g_idx}", (SPAN_W + 0.16, 0.90, 0.11), (0.0, gy, GIRDER_Z - 0.76), MAT_DARK_STEEL, parent=bridge_node, bevel=0.008)
    add_box(f"Bridge_TrolleyRail_{g_idx}", (SPAN_W - 1.10, 0.14, 0.16), (0.0, gy, GIRDER_Z + 0.89), MAT_CAST_IRON, parent=bridge_node, bevel=0.004)
    # Recessed longitudinal stiffener chords along outer girder faces
    out_sign = -1.0 if gy < 0.0 else 1.0
    add_box(f"Bridge_ChordStripTop_{g_idx}", (SPAN_W - 0.80, 0.05, 0.12), (0.0, gy + out_sign * 0.37, GIRDER_Z + 0.56), MAT_DARK_STEEL, parent=bridge_node, bevel=0.004)
    add_box(f"Bridge_ChordStripBot_{g_idx}", (SPAN_W - 0.80, 0.05, 0.12), (0.0, gy + out_sign * 0.37, GIRDER_Z - 0.56), MAT_DARK_STEEL, parent=bridge_node, bevel=0.004)

    for si in range(19):
        sx = -18.0 + si * 2.00
        add_box(f"Bridge_StiffRib_{g_idx}_{si}", (0.11, 0.82, 1.38), (sx, gy, GIRDER_Z), MAT_RUSTY_STEEL if (si % 3 == 0) else MAT_DARK_STEEL, parent=bridge_node, bevel=0.004)
        # Splice rivet gussets on outer girder flange junctions
        if si % 2 == 0:
            add_box(f"Bridge_Gusset_{g_idx}_{si}", (0.34, 0.04, 0.32), (sx, gy + out_sign * 0.38, GIRDER_Z + 0.54), MAT_CAST_IRON, parent=bridge_node, bevel=0.003)

    # Chipped Hazard Yellow/Black End Warning Stripe Blocks at +/-16.2..+/-18.6m
    for end_sign in (-1.0, 1.0):
        add_box(f"Bridge_EndGusset_{g_idx}_{int(end_sign)}", (1.60, 0.80, 0.38), (end_sign * 18.6, gy, GIRDER_Z - 0.58), MAT_CAST_IRON, parent=bridge_node, bevel=0.006)
        for hi in range(6):
            hx = end_sign * (15.8 + hi * 0.44)
            hmat = MAT_RZM_YELLOW if (hi % 2 == 0) else MAT_CAST_IRON
            add_box(f"Bridge_HazardChevron_{g_idx}_{int(end_sign)}_{hi}", (0.30, 0.04, 0.92), (hx, gy + out_sign * 0.375, GIRDER_Z), hmat, rot=(0.0, math.radians(28.0 * end_sign), 0.0), parent=bridge_node, bevel=0.003)

# Central Signboard Plates (ПРОЛЕТ 39.8м) on South (-Y_b) and North (+Y_b) bridge faces
for side_tag, sy_s in (("South", -GIRDER_Y_OFF - 0.39), ("North", GIRDER_Y_OFF + 0.39)):
    add_box(f"Bridge_SpanPlaqueBack_{side_tag}", (5.60, 0.04, 0.72), (0.0, sy_s, GIRDER_Z), MAT_DARK_STEEL, parent=bridge_node, bevel=0.004)
    add_box(f"Bridge_SpanPlaqueFace_{side_tag}", (5.40, 0.03, 0.60), (0.0, sy_s + (-0.015 if sy_s < 0 else 0.015), GIRDER_Z), MAT_PLAQUE, parent=bridge_node, bevel=0.003)

# Lateral end cross-ties & mid-span tie diaphragms
for tie_x in (-18.4, -15.6, 15.6, 18.4):
    add_box(f"Bridge_CrossTie_{int(tie_x)}", (0.58, GIRDER_Y_OFF * 2.0, 0.58), (tie_x, 0.0, GIRDER_Z - 0.25), MAT_DARK_STEEL, parent=bridge_node, bevel=0.006)

# Dual Side Grated Maintenance Catwalks (South -Y_b and North +Y_b) with Handrails & Toe-Boards
for c_tag, c_sign in (("South", -1.0), ("North", 1.0)):
    walk_y = c_sign * (GIRDER_Y_OFF + 0.84)
    rail_y = walk_y + c_sign * 0.41
    add_box(f"Bridge_WalkDeck_{c_tag}", (SPAN_W - 2.0, 0.82, 0.055), (0.0, walk_y, GIRDER_Z + 0.42), MAT_GRATE_STEEL, parent=bridge_node, bevel=0.004)
    add_box(f"Bridge_WalkKick_{c_tag}", (SPAN_W - 2.0, 0.036, 0.18), (0.0, rail_y, GIRDER_Z + 0.52), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
    add_box(f"Bridge_HandrailTop_{c_tag}", (SPAN_W - 2.0, 0.048, 0.048), (0.0, rail_y, GIRDER_Z + 1.54), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
    add_box(f"Bridge_HandrailMid_{c_tag}", (SPAN_W - 2.0, 0.038, 0.038), (0.0, rail_y, GIRDER_Z + 1.02), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.003)
    for pi in range(19):
        px = -18.0 + pi * 2.00
        add_box(f"Bridge_WalkPost_{c_tag}_{pi}", (0.048, 0.048, 1.16), (px, rail_y, GIRDER_Z + 0.98), MAT_DARK_STEEL, parent=bridge_node, bevel=0.003)
        if pi % 2 == 0:
            add_box(f"Bridge_WalkBracket_{c_tag}_{pi}", (0.06, 0.82, 0.08), (px, walk_y - c_sign * 0.04, GIRDER_Z + 0.34), MAT_CAST_IRON, parent=bridge_node, bevel=0.003)

# Suspended Festoon Power Cable Loops hanging beneath the girders (matching ref image!)
for f_tag, fy_off in (("S", -GIRDER_Y_OFF - 0.18), ("N", GIRDER_Y_OFF + 0.58)):
    add_box(f"Bridge_FestoonRail_{f_tag}", (SPAN_W - 3.0, 0.10, 0.12), (0.0, fy_off, GIRDER_Z - 0.88), MAT_CAST_IRON, parent=bridge_node, bevel=0.004)
    for fi in range(8):
        fx0 = -16.0 + fi * 4.0
        fx1 = fx0 + 4.0
        add_box(f"Bridge_FestoonTrolley_{f_tag}_{fi}", (0.12, 0.12, 0.12), (fx0, fy_off, GIRDER_Z - 0.96), MAT_RZM_YELLOW, parent=bridge_node, bevel=0.002)
        add_catenary_cable(f"Bridge_FestoonCable_{f_tag}_{fi}", (fx0, fy_off, GIRDER_Z - 1.02), (fx1, fy_off, GIRDER_Z - 1.02), 0.72, 0.032, MAT_RUBBER, segs=6, parent=bridge_node)

# Heavy Twin 4-Wheel Bogie End-Trucks at +/-RAIL_X = +/-19.20m
for side_tag, ex in (("West", -RAIL_X), ("East", RAIL_X)):
    add_box(f"EndTruck_Beam_{side_tag}", (0.86, 5.60, 0.76), (ex, 0.0, 0.64), MAT_SOVIET_OLIVE, parent=bridge_node, bevel=0.010)
    for g_idx, gy in enumerate((-GIRDER_Y_OFF, GIRDER_Y_OFF)):
        add_box(f"EndTruck_Saddle_{side_tag}_{g_idx}", (1.14, 0.92, 0.52), (ex, gy, 1.04), MAT_DARK_STEEL, parent=bridge_node, bevel=0.006)
    for wy_tag, wy in (("S_Out", -2.35), ("S_In", -1.50), ("N_In", 1.50), ("N_Out", 2.35)):
        add_cyl(f"EndTruck_Wheel_{side_tag}_{wy_tag}", 0.32, 0.24, (ex, wy, 0.32), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=32, parent=bridge_node, bevel=0.004)
        add_cyl(f"EndTruck_FlangeL_{side_tag}_{wy_tag}", 0.37, 0.04, (ex - 0.13, wy, 0.32), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=32, parent=bridge_node, bevel=0.002)
        add_cyl(f"EndTruck_FlangeR_{side_tag}_{wy_tag}", 0.37, 0.04, (ex + 0.13, wy, 0.32), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=32, parent=bridge_node, bevel=0.002)
    for b_tag, by in (("South", -2.96), ("North", 2.96)):
        add_box(f"EndTruck_Bumper_{side_tag}_{b_tag}", (0.44, 0.30, 0.36), (ex, by, 0.60), MAT_ALARM_RED, parent=bridge_node, bevel=0.006)
    motor_x = ex + (0.72 if ex < 0 else -0.72)
    add_cyl(f"EndTruck_DriveMotor_{side_tag}", 0.28, 0.78, (motor_x, 0.0, 0.72), MAT_DARK_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, parent=bridge_node, bevel=0.004)
    add_box(f"EndTruck_Gearbox_{side_tag}", (0.46, 0.48, 0.48), (motor_x, 0.56, 0.68), MAT_CAST_IRON, parent=bridge_node, bevel=0.005)
    add_box(f"EndTruck_ElectricalBox_{side_tag}", (0.36, 0.68, 0.82), (ex + (0.50 if ex > 0 else -0.50), -0.95, 1.38), MAT_SOVIET_OLIVE, parent=bridge_node, bevel=0.005)

# ============================================================================
# 2. RZM_TrolleyAssembly: CARRIAGE, TOP GRATED PLATFORM, MULTI-TIER SHIELD TOWER,
#    COOLING FINS, STANDPIPES, HOSES & 4 ANGLED HYDRAULIC CYLINDERS
# ============================================================================
TX = 0.0
TZ = GIRDER_Z + 1.12

add_box("RZM_TrolleyFrame", (4.20, 4.20, 0.48), (TX, 0.0, TZ), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.010)
add_box("RZM_TrolleyDeck", (4.00, 4.00, 0.10), (TX, 0.0, TZ + 0.28), MAT_GRATE_STEEL, parent=trolley_node, bevel=0.006)
for wx in (-1.55, 1.55):
    for wy in (-GIRDER_Y_OFF, GIRDER_Y_OFF):
        add_cyl(f"RZM_TrolleyWheel_{wx:.1f}_{wy:.1f}", 0.24, 0.18, (TX + wx, wy, GIRDER_Z + 1.05), MAT_CAST_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, parent=trolley_node, bevel=0.003)

# Upper Trunnion Cradle Pillow-Blocks flanking RZM_CaskDrumAssembly (axis along X!)
for cx_s in (-1.22, 1.22):
    add_box(f"RZM_DrumTrunnionTower_{cx_s:.2f}", (0.34, 1.85, 1.48), (TX + cx_s, 0.0, DRUM_CENTER_Z - 0.48), MAT_SOVIET_OLIVE, parent=trolley_node, bevel=0.008)
    add_box(f"RZM_DrumTrunnionCap_{cx_s:.2f}", (0.38, 0.72, 0.36), (TX + cx_s, 0.0, DRUM_CENTER_Z + 0.08), MAT_CAST_IRON, parent=trolley_node, bevel=0.005)
    add_cyl(f"RZM_DrumBearingBoss_{cx_s:.2f}", 0.34, 0.44, (TX + cx_s, 0.0, DRUM_CENTER_Z), MAT_DARK_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=32, parent=trolley_node, bevel=0.004)
for side_y in (-1.12, 1.12):
    add_box(f"RZM_DrumSideRib_{side_y:.2f}", (2.20, 0.16, 1.10), (TX, side_y, DRUM_CENTER_Z - 0.42), MAT_RUSTY_STEEL, parent=trolley_node, bevel=0.006)

# Upper Service Platform Cage sitting atop the Revolving Cask Drum (Z_b = 5.10..6.16 -> Y_world 15.7..16.76m)
PLAT_Z = 5.14
for col_x in (-1.45, 1.45):
    for col_y in (-1.45, 1.45):
        add_box(f"RZM_TopPlatLeg_{col_x:.2f}_{col_y:.2f}", (0.14, 0.14, 2.48), (TX + col_x, col_y, PLAT_Z - 1.24), MAT_DARK_STEEL, parent=trolley_node, bevel=0.004)
add_box("RZM_TopPlatDeck", (3.20, 3.20, 0.08), (TX, 0.0, PLAT_Z), MAT_GRATE_STEEL, parent=trolley_node, bevel=0.004)
add_box("RZM_TopPlatKickN", (3.20, 0.04, 0.18), (TX, 1.58, PLAT_Z + 0.11), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.003)
add_box("RZM_TopPlatKickS", (3.20, 0.04, 0.18), (TX, -1.58, PLAT_Z + 0.11), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.003)
add_box("RZM_TopPlatKickE", (0.04, 3.20, 0.18), (TX + 1.58, 0.0, PLAT_Z + 0.11), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.003)
add_box("RZM_TopPlatKickW", (0.04, 3.20, 0.18), (TX - 1.58, 0.0, PLAT_Z + 0.11), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.003)
for rz_h in (0.56, 1.06):
    add_box(f"RZM_TopRailN_{rz_h:.2f}", (3.20, 0.042, 0.042), (TX, 1.58, PLAT_Z + rz_h), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.002)
    add_box(f"RZM_TopRailS_{rz_h:.2f}", (3.20, 0.042, 0.042), (TX, -1.58, PLAT_Z + rz_h), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.002)
    add_box(f"RZM_TopRailE_{rz_h:.2f}", (0.042, 3.20, 0.042), (TX + 1.58, 0.0, PLAT_Z + rz_h), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.002)
    add_box(f"RZM_TopRailW_{rz_h:.2f}", (0.042, 3.20, 0.042), (TX - 1.58, 0.0, PLAT_Z + rz_h), MAT_RZM_YELLOW, parent=trolley_node, bevel=0.002)
for px in (-1.58, 0.0, 1.58):
    for py in (-1.58, 0.0, 1.58):
        if px == 0.0 and py == 0.0:
            continue
        add_box(f"RZM_TopPlatPost_{px:.1f}_{py:.1f}", (0.046, 0.046, 1.12), (TX + px, py, PLAT_Z + 0.56), MAT_DARK_STEEL, parent=trolley_node, bevel=0.002)

# Multi-Tier Stepped Biological Shield Barrel (Z_b = +2.35 down to -5.50)
add_cyl("RZM_UpperDrumCollar", 1.32, 0.52, (TX, 0.0, 2.15), MAT_DARK_STEEL, verts=48, parent=trolley_node, bevel=0.008)
add_cyl("RZM_UpperShieldTier", 1.24, 2.40, (TX, 0.0, 0.72), MAT_RUSTY_STEEL, verts=48, parent=trolley_node, bevel=0.008)
add_cyl("RZM_MainShieldBarrel", 1.16, 4.95, (TX, 0.0, -2.92), MAT_SOVIET_OLIVE, verts=48, parent=trolley_node, bevel=0.010)
add_cone("RZM_LowerShoulderCone", 1.26, 1.14, 0.58, (TX, 0.0, -5.55), MAT_DARK_STEEL, verts=48, parent=trolley_node, bevel=0.006)

# 6 Heavy Bolted Radiation Flange Rings up the Shield Tower (bolts spawned via Godot MultiMeshInstance3D)
for fi, fz in enumerate((-5.32, -4.15, -2.65, -1.15, 0.25, 1.65)):
    rad = 1.32 if fz > -0.2 else 1.24
    fmat = MAT_CAST_IRON if (fi % 2 == 0) else MAT_DARK_STEEL
    add_cyl(f"RZM_ShieldFlangeRing_{fi}", rad, 0.16, (TX, 0.0, fz), fmat, verts=48, parent=trolley_node, bevel=0.005)

# 16 Radial Vertical Cooling Fins around the Upper-Mid Shield Barrel (Z_b = -2.55..-1.25)
for fin_i in range(16):
    ang = fin_i * (math.pi * 2.0) / 16.0
    fx = TX + math.cos(ang) * 1.21
    fy = math.sin(ang) * 1.21
    add_box(f"RZM_CoolingFin_{fin_i}", (0.18, 0.042, 1.18), (fx, fy, -1.90), MAT_CAST_IRON, rot=(0.0, 0.0, ang), parent=trolley_node, bevel=0.003)

# External Vertical Standpipes, Flanged Elbows, Valve Boxes & Braided Pressure Hoses
for sp_i, ang_deg in enumerate((-148.0, -32.0, 32.0, 148.0)):
    ang = math.radians(ang_deg)
    sx = TX + math.cos(ang) * 1.44
    sy = math.sin(ang) * 1.44
    add_cyl(f"RZM_Standpipe_{sp_i}", 0.072, 6.20, (sx, sy, -1.95), MAT_RUSTY_STEEL, verts=16, parent=trolley_node, bevel=0.003)
    for jz in (-4.80, -3.20, -1.50, 0.40):
        add_cyl(f"RZM_StandpipeCollar_{sp_i}_{jz:.1f}", 0.105, 0.07, (sx, sy, jz), MAT_CAST_IRON, verts=16, parent=trolley_node, bevel=0.002)
        add_pipe_between(f"RZM_StandpipeStrut_{sp_i}_{jz:.1f}", (TX + math.cos(ang) * 1.14, math.sin(ang) * 1.14, jz), (sx, sy, jz), 0.042, MAT_DARK_STEEL, verts=12, parent=trolley_node)
    # Top & bottom elbow transitions back into the shield barrel
    add_pipe_between(f"RZM_StandpipeTopElbow_{sp_i}", (sx, sy, 1.15), (TX + math.cos(ang) * 1.15, math.sin(ang) * 1.15, 1.45), 0.068, MAT_CAST_IRON, verts=14, parent=trolley_node)
    add_pipe_between(f"RZM_StandpipeBotElbow_{sp_i}", (sx, sy, -5.05), (TX + math.cos(ang) * 1.15, math.sin(ang) * 1.15, -5.35), 0.068, MAT_CAST_IRON, verts=14, parent=trolley_node)

# Recessed Radiator Louver Panels & Hydraulic Valve Boxes on South & West Shield Faces
for p_tag, p_ang_deg in (("South", -90.0), ("West", 180.0), ("East", 0.0)):
    pa = math.radians(p_ang_deg)
    px = TX + math.cos(pa) * 1.18
    py = math.sin(pa) * 1.18
    add_box(f"RZM_ShieldServiceBox_{p_tag}", (0.14, 0.64, 0.88), (px, py, -3.40), MAT_DARK_STEEL, rot=(0.0, 0.0, pa), parent=trolley_node, bevel=0.004)
    for li in range(5):
        lz = -3.68 + li * 0.14
        add_box(f"RZM_ShieldLouver_{p_tag}_{li}", (0.16, 0.48, 0.045), (px + math.cos(pa) * 0.03, py + math.sin(pa) * 0.03, lz), MAT_CAST_IRON, rot=(0.0, 0.0, pa), parent=trolley_node, bevel=0.002)

# Curved Braided Pressure Hoses sweeping along Lower Barrel
for hi, h_ang_deg in enumerate((-125.0, -55.0, 55.0, 125.0)):
    ha = math.radians(h_ang_deg)
    p_top = (TX + math.cos(ha) * 1.24, math.sin(ha) * 1.24, -3.90)
    p_mid = (TX + math.cos(ha) * 1.48, math.sin(ha) * 1.48, -4.65)
    p_bot = (TX + math.cos(ha) * 1.24, math.sin(ha) * 1.24, -5.25)
    add_pipe_between(f"RZM_BraidedHoseA_{hi}", p_top, p_mid, 0.036, MAT_RUBBER, verts=12, parent=trolley_node)
    add_pipe_between(f"RZM_BraidedHoseB_{hi}", p_mid, p_bot, 0.036, MAT_RUBBER, verts=12, parent=trolley_node)

# 4 Thick Coaxial Telescoping Hydraulic Actuator Cylinder Barrels on Upper Shoulder (matching УЗЕЛ Б!)
# Centerline at r = 1.34m, vertical so pistons slide coaxially across full 2.12m snout stroke with zero detachment!
HYD_R = 1.34
for hi in range(4):
    ang = hi * math.pi * 0.5 + math.pi * 0.25
    ca, sa = math.cos(ang), math.sin(ang)
    hx = TX + ca * HYD_R
    hy = sa * HYD_R
    # Upper clevis bracket tying cylinder head into shield barrel
    add_pipe_between(f"RZM_HydUpperArm_{hi}", (TX + ca * 1.12, sa * 1.12, -4.45), (hx, hy, -4.55), 0.105, MAT_CAST_IRON, verts=16, parent=trolley_node)
    add_box(f"RZM_HydUpperClevis_{hi}", (0.24, 0.24, 0.30), (hx, hy, -4.52), MAT_CAST_IRON, rot=(0.0, 0.0, ang), parent=trolley_node, bevel=0.004)
    # Closed top cap + vertical hydraulic cylinder barrel (-4.55 .. -6.92) + lower gland collar
    add_cyl(f"RZM_HydCylinderCap_{hi}", 0.128, 0.22, (hx, hy, -4.40), MAT_CAST_IRON, verts=24, parent=trolley_node, bevel=0.004)
    add_cyl(f"RZM_HydCylinderBarrel_{hi}", 0.115, 2.38, (hx, hy, -5.73), MAT_DARK_STEEL, verts=24, parent=trolley_node, bevel=0.004)
    add_cyl(f"RZM_HydCylinderGland_{hi}", 0.138, 0.18, (hx, hy, -6.90), MAT_CAST_IRON, verts=24, parent=trolley_node, bevel=0.003)
    # Mid-span stabilizer brace tying cylinder barrel to lower shoulder cone
    add_pipe_between(f"RZM_HydMidBrace_{hi}", (TX + ca * 1.16, sa * 1.16, -5.55), (hx, hy, -5.55), 0.068, MAT_DARK_STEEL, verts=12, parent=trolley_node)

# ============================================================================
# 3. RZM_CaskDrumAssembly (УЗЕЛ А): VISIBLE UPPER REVOLVING DUAL-SLOT FUEL CASK DRUM
#    Axis along X (West -X face points directly at West Observation Booth window!)
# ============================================================================
add_cyl("RZM_DrumMainBarrel", 0.98, 2.08, (0.0, 0.0, 0.0), MAT_RUSTY_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=48, parent=drum_node, bevel=0.008)
for rx_off in (-0.82, -0.35, 0.35, 0.82):
    add_cyl(f"RZM_DrumBarrelBand_{rx_off:.2f}", 1.04, 0.11, (rx_off, 0.0, 0.0), MAT_DARK_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=48, parent=drum_node, bevel=0.004)

# West (-X) & East (+X) Circular Angle-Index Dial Faces + Recessed Dual-Slot Sector Cutouts + Degree Ticks + Pointer
for d_tag, dx_sign in (("West", -1.0), ("East", 1.0)):
    fx = dx_sign * 1.06
    add_cyl(f"RZM_DrumEndRim_{d_tag}", 1.04, 0.08, (fx, 0.0, 0.0), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=48, parent=drum_node, bevel=0.004)
    add_cyl(f"RZM_DrumDialPlate_{d_tag}", 0.88, 0.04, (fx + dx_sign * 0.035, 0.0, 0.0), MAT_DIAL_FACE, rot=(0.0, math.pi * 0.5, 0.0), verts=40, parent=drum_node, bevel=0.002)
    # 12 radial index bolts + 12 dark perimeter degree tick bars around dial ring
    for bi in range(12):
        ang = bi * (math.pi * 2.0) / 12.0
        ca_b, sa_b = math.cos(ang), math.sin(ang)
        add_cyl(f"RZM_DrumFaceBolt_{d_tag}_{bi}", 0.024, 0.06, (fx + dx_sign * 0.04, ca_b * 0.94, sa_b * 0.94), MAT_STAINLESS, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=drum_node, bevel=0.001)
        tick_len = 0.14 if (bi % 3 == 0) else 0.08
        tick_w = 0.036 if (bi % 3 == 0) else 0.022
        add_box(f"RZM_DrumDialTick_{d_tag}_{bi}", (0.016, tick_w, tick_len), (fx + dx_sign * 0.056, ca_b * 0.78, sa_b * 0.78), MAT_CAST_IRON, rot=(ang, 0.0, 0.0), parent=drum_node, bevel=0.001)
    # Dual-Slot Sector Pocket Cutouts (Slot A = -40 deg Spent Red, Slot B = +40 deg Fresh Yellow) matching УЗЕЛ А!
    for s_tag, s_ang_deg, s_mat in (("SlotA", -38.0, MAT_ALARM_RED), ("SlotB", 38.0, MAT_RZM_YELLOW)):
        sa_r = math.radians(s_ang_deg)
        sy_c = math.sin(sa_r) * 0.44
        sz_c = math.cos(sa_r) * 0.44
        add_box(f"RZM_Drum{s_tag}Recess_{d_tag}", (0.025, 0.24, 0.38), (fx + dx_sign * 0.058, sy_c, sz_c), MAT_CAST_IRON, rot=(sa_r, 0.0, 0.0), parent=drum_node, bevel=0.003)
        add_box(f"RZM_Drum{s_tag}Tag_{d_tag}", (0.020, 0.15, 0.26), (fx + dx_sign * 0.066, sy_c, sz_c), s_mat, rot=(sa_r, 0.0, 0.0), parent=drum_node, bevel=0.002)
    # Central axle hub + High-Contrast Dark Steel & Crimson Angle-Index Pointer Needle
    add_cyl(f"RZM_DrumCenterHub_{d_tag}", 0.17, 0.12, (fx + dx_sign * 0.07, 0.0, 0.0), MAT_DARK_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=drum_node, bevel=0.003)
    add_box(f"RZM_DrumPointerBody_{d_tag}", (0.032, 0.085, 0.78), (fx + dx_sign * 0.105, 0.0, 0.28), MAT_CAST_IRON, parent=drum_node, bevel=0.003)
    add_box(f"RZM_DrumPointerTip_{d_tag}", (0.034, 0.065, 0.22), (fx + dx_sign * 0.108, 0.0, 0.68), MAT_ALARM_RED, parent=drum_node, bevel=0.002)

# ============================================================================
# 4. RZM_SnoutSkirtAssembly (УЗЕЛ Б): TELESCOPING HYDRAULIC SEALING BELL / SNOUT
#    Child of RZM_TrolleyAssembly; translates -2.12m in Godot Y to seal Elena at Y_world=+0.04m!
# ============================================================================
# Inner telescoping stainless sleeve long enough to stay inside main shield barrel across full 2.12m stroke
add_cyl("RZM_TelescopeInnerBarrel", 0.78, 3.80, (TX, 0.0, -4.85), MAT_STAINLESS, verts=40, parent=snout_node, bevel=0.006)
add_cyl("RZM_TelescopeSealCollar", 0.88, 0.20, (TX, 0.0, -6.58), MAT_DARK_STEEL, verts=40, parent=snout_node, bevel=0.005)

# 4 Thick Coaxial Stainless Hydraulic Piston Rods (stay >= 0.55m inside Cylinder Gland even at full -2.12m stroke!)
for hi in range(4):
    ang = hi * math.pi * 0.5 + math.pi * 0.25
    ca, sa = math.cos(ang), math.sin(ang)
    hx = TX + ca * HYD_R
    hy = sa * HYD_R
    add_cyl(f"RZM_HydPistonRod_{hi}", 0.066, 3.04, (hx, hy, -5.74), MAT_STAINLESS, verts=20, parent=snout_node, bevel=0.003)
    add_pipe_between(f"RZM_HydLowerArm_{hi}", (TX + ca * 0.96, sa * 0.96, -7.24), (hx, hy, -7.24), 0.095, MAT_CAST_IRON, verts=16, parent=snout_node)
    add_box(f"RZM_HydLowerClevis_{hi}", (0.22, 0.22, 0.24), (hx, hy, -7.24), MAT_CAST_IRON, rot=(0.0, 0.0, ang), parent=snout_node, bevel=0.004)

# Heavy Stepped Biological Sealing Bell / Snout Skirt (Z_b = -6.72..-8.44)
add_cyl("RZM_SnoutUpperCollar", 1.04, 0.24, (TX, 0.0, -6.72), MAT_CAST_IRON, verts=48, parent=snout_node, bevel=0.006)
add_cone("RZM_SnoutFlaredCone", 1.22, 1.02, 0.62, (TX, 0.0, -7.12), MAT_RUSTY_STEEL, verts=48, parent=snout_node, bevel=0.006)
add_cyl("RZM_SnoutMainBell", 1.22, 0.88, (TX, 0.0, -7.82), MAT_SOVIET_OLIVE, verts=48, parent=snout_node, bevel=0.008)
add_cyl("RZM_SnoutWaistFlange", 1.28, 0.16, (TX, 0.0, -7.42), MAT_DARK_STEEL, verts=48, parent=snout_node, bevel=0.005)
add_cyl("RZM_SnoutLowerRim", 1.28, 0.18, (TX, 0.0, -8.30), MAT_CAST_IRON, verts=48, parent=snout_node, bevel=0.006)
add_cyl("RZM_SnoutRubberSeal", 1.24, 0.08, (TX, 0.0, -8.40), MAT_RUBBER, verts=40, parent=snout_node, bevel=0.003)

# 4 External Angled Steam Vent Nozzles w/ Bolted Flanges (matching УЗЕЛ Б!)
for vi in range(4):
    ang = vi * math.pi * 0.5 + math.pi * 0.25
    vx0 = TX + math.cos(ang) * 1.14
    vy0 = math.sin(ang) * 1.14
    vx1 = TX + math.cos(ang) * 1.56
    vy1 = math.sin(ang) * 1.56
    add_pipe_between(f"RZM_SteamVentPipe_{vi}", (vx0, vy0, -7.95), (vx1, vy1, -8.15), 0.115, MAT_CAST_IRON, verts=20, parent=snout_node, bevel=0.004)
    add_pipe_between(f"RZM_SteamVentFlange_{vi}", (vx1 - math.cos(ang) * 0.04, vy1 - math.sin(ang) * 0.04, -8.13), (vx1 + math.cos(ang) * 0.02, vy1 + math.sin(ang) * 0.02, -8.16), 0.165, MAT_DARK_STEEL, verts=20, parent=snout_node, bevel=0.003)

# Recessed Circular Floodlight Ring (16 Emissive Lamp Lenses around Snout Bottom Rim, matching УЗЕЛ Б!)
for li in range(16):
    ang = li * (math.pi * 2.0) / 16.0
    lx = TX + math.cos(ang) * 1.06
    ly = math.sin(ang) * 1.06
    add_cyl(f"RZM_FloodBezel_{li}", 0.088, 0.06, (lx, ly, -8.39), MAT_DARK_STEEL, verts=14, parent=snout_node, bevel=0.002)
    add_cyl(f"RZM_FloodLens_{li}", 0.066, 0.04, (lx, ly, -8.41), MAT_LAMP_BULB, verts=14, parent=snout_node, bevel=0.001)

# Optical Bore Camera Shroud mounted on North face (clear of South РЗМ-488 stencil plaque!) + Inner Stainless Grapple Throat
add_box("RZM_BoreCameraShroud", (0.28, 0.34, 0.30), (TX, 1.32, -8.14), MAT_DARK_STEEL, parent=snout_node, bevel=0.004)
add_cyl("RZM_BoreCameraLens", 0.085, 0.10, (TX, 1.36, -8.28), MAT_STAINLESS, verts=16, parent=snout_node, bevel=0.002)
add_cone("RZM_NozzleThroat", 0.50, 0.24, 0.40, (TX, 0.0, -8.50), MAT_STAINLESS, rot=(math.pi, 0.0, 0.0), verts=32, parent=snout_node, bevel=0.004)
add_cyl("RZM_GrappleSleeve", 0.15, 0.30, (TX, 0.0, -8.64), MAT_STAINLESS, verts=24, parent=snout_node, bevel=0.003)

# Recessed Cast-Iron Mounting Pads for РЗМ-488 Plaques on South (-Y_b), West (-X_b), and East (+X_b) Skirts
add_box("RZM_SkirtPlaquePad_South", (1.36, 0.03, 0.42), (TX, -1.225, -7.82), MAT_CAST_IRON, parent=snout_node, bevel=0.004)
add_box("RZM_SkirtPlaquePad_East", (0.03, 1.36, 0.42), (TX + 1.225, 0.0, -7.82), MAT_CAST_IRON, parent=snout_node, bevel=0.004)
add_box("RZM_SkirtPlaquePad_West", (0.03, 1.36, 0.42), (TX - 1.225, 0.0, -7.82), MAT_CAST_IRON, parent=snout_node, bevel=0.004)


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
    for req_node in (
        "RZM488_RefuelingMachine",
        "RZM_BridgeAssembly",
        "RZM_TrolleyAssembly",
        "RZM_CaskDrumAssembly",
        "RZM_SnoutSkirtAssembly",
    ):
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
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={PART_COUNT} nodes={len(node_names)} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert PART_COUNT >= 160, f"Expected >= 160 CAD parts, got {PART_COUNT}"
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_assembly_meshes(bridge_node, "RZM_Bridge")
merge_assembly_meshes(trolley_node, "RZM_Trolley")
merge_assembly_meshes(drum_node, "RZM_CaskDrum")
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
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts across 4 articulated assemblies.")
