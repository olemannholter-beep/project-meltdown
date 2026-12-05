"""Blender 5.3 Hard-Surface CAD Forge: Turbine Hall Overhead Steam Header & Valve Gallery.

200+ distinct beveled, WeightedNormal hard-surface RBMK-1000 CAD parts:
  - 800mm diameter insulated Main Steam Supply Header along East Concrete Wall (X=+10.38, Y=6.62)
  - 550mm diameter insulated Feedwater/Extraction Header along Lower East Wall (X=+10.55, Y=3.05)
  - Bolted ring flanges every 4.0m (paired with Godot MultiMeshInstance3D 16-bolt rings!),
    crimson expansion bellows, wall-cantilever brackets & flush North/South wall penetration collars
  - 90-degree mitered/swept overhead steam supply drops & motorized/manual valve stations into ALL 4 turbines:
      1) K-500 Main Turbine HP Valve Chests (Z = -3.60 & -5.20)
      2) PTN-1 Turbo-Feedwater Pump #1 (Z = +7.55) + Volute Discharge Line (Z = +9.95)
      3) PTN-2 Turbo-Feedwater Pump #2 (Z = -10.25) + Volute Discharge Line (Z = -7.85)
      4) TG-SN Auxiliary 6kV Turbogenerator (Z = -20.05) + Cross-Hall West Gallery Tie-Over
  - Spring-hanger ceiling trapeze assemblies anchored to roof concrete deck (Y = 13.87)
  - 5 Towering Rising Relief-Valve Vent Stacks with spring-loaded cast-iron relief valve bonnets,
    counterweight levers, spoked red handwheels, and bolted roof penetration collars (Y = 13.87)
  - Clamped dark-steel & brushed-aluminum line ID plaque frames (for Godot Kremlin + Cyrillic labels)

Coordinate convention (export_yup=True -> Godot 4.7 World Space directly at origin 0,0,0):
  Blender +X = Godot +X (East)
  Blender +Y = Godot -Z (North)
  Blender -Y = Godot +Z (South)
  Blender +Z = Godot +Y (Up)

Output: res://assets/models/turbine_hall/steam_pipe_gallery.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "steam_pipe_gallery.glb")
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


MAT_THERMAL_FOIL = make_mat("mat_thermal_foil", (0.68, 0.72, 0.74, 1.0), 0.88, 0.34)
MAT_RUSTED_FLANGE = make_mat("mat_rusted_flange", (0.28, 0.19, 0.14, 1.0), 0.78, 0.56)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.08, 0.085, 0.09, 1.0), 0.84, 0.48)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.14, 0.155, 0.17, 1.0), 0.82, 0.42)
MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.21, 0.29, 0.25, 1.0), 0.38, 0.48)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.76, 0.10, 0.09, 1.0), 0.25, 0.38)
MAT_HAZARD_YELLOW = make_mat("mat_hazard_yellow", (0.86, 0.56, 0.05, 1.0), 0.22, 0.44)
MAT_POLISHED_STEEL = make_mat("mat_polished_steel", (0.70, 0.74, 0.76, 1.0), 0.95, 0.18)
MAT_BRASS = make_mat("mat_brass", (0.76, 0.60, 0.25, 1.0), 0.92, 0.30)
MAT_ALUMINUM_PLAQUE = make_mat("mat_aluminum_plaque", (0.62, 0.65, 0.63, 1.0), 0.78, 0.36)

PART_COUNT = 0
WALL_EAST_X = 12.00
ROOF_Y = 13.87
HEADER_800_X = 10.18
HEADER_800_Y = 6.75
HEADER_800_R = 0.40  # 800mm diameter
HEADER_550_X = 10.55
HEADER_550_Y = 3.05
HEADER_550_R = 0.275  # 550mm diameter
Z_SOUTH_WALL = 25.72
Z_NORTH_WALL = -29.95


def gz_to_by(gz):
    return -gz


def finalize_obj(obj, mat, bevel_width=0.005, segments=2, smooth=True):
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


def add_box(name, size_xyz, loc_godot_xyz, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.005):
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
    obj.location = Vector((gx, gz_to_by(gz), gy_up))
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cyl(name, r1, r2, depth, loc_godot_xyz, mat, axis="Z_UP", verts=22, parent=None, bevel=0.004):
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
    obj.location = Vector((gx, gz_to_by(gz), gy_up))
    if axis == "Z_RUN":
        obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
    elif axis == "X_RUN":
        obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_torus(name, major_r, minor_r, loc_godot_xyz, mat, axis="Z_RUN", parent=None):
    gx, gy_up, gz = loc_godot_xyz
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    smaj, smin = 20, 8
    rings = []
    for i in range(smaj):
        a = 2.0 * math.pi * i / smaj
        ca, sa = math.cos(a), math.sin(a)
        ring = []
        for j in range(smin):
            b = 2.0 * math.pi * j / smin
            cb, sb = math.cos(b), math.sin(b)
            r = major_r + cb * minor_r
            ring.append(bm.verts.new(Vector((ca * r, sa * r, sb * minor_r))))
        rings.append(ring)
    for i in range(smaj):
        ni = (i + 1) % smaj
        for j in range(smin):
            nj = (j + 1) % smin
            bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector((gx, gz_to_by(gz), gy_up))
    if axis == "Z_RUN":
        obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
    elif axis == "X_RUN":
        obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=0.0)


def add_swept_pipe(name, pts_godot, radius, mat, segs=20, parent=None):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bpts = [Vector((gx, gz_to_by(gz), gy)) for (gx, gy, gz) in pts_godot]
    rings = []
    prev_u = None
    for idx, pt in enumerate(bpts):
        if idx == 0:
            tang = (bpts[1] - bpts[0]).normalized()
        elif idx == len(bpts) - 1:
            tang = (bpts[-1] - bpts[-2]).normalized()
        else:
            t_in = (bpts[idx] - bpts[idx - 1]).normalized()
            t_out = (bpts[idx + 1] - bpts[idx]).normalized()
            tang = (t_in + t_out)
            tang = tang.normalized() if tang.length > 0.001 else t_out
        if prev_u is None:
            ref = Vector((1.0, 0.0, 0.0)) if abs(tang.dot(Vector((0.0, 0.0, 1.0)))) > 0.9 else Vector((0.0, 0.0, 1.0))
            u = ref.cross(tang).normalized()
        else:
            # Parallel transport to avoid twisting across 90-degree bends!
            u = prev_u - tang * prev_u.dot(tang)
            if u.length < 0.001:
                ref = Vector((1.0, 0.0, 0.0)) if abs(tang.dot(Vector((0.0, 0.0, 1.0)))) > 0.9 else Vector((0.0, 0.0, 1.0))
                u = ref.cross(tang).normalized()
            else:
                u.normalize()
        prev_u = u
        v = tang.cross(u).normalized()
        # Miter compensation at elbow bend vertices so cross-section stays full diameter!
        scale_r = 1.0
        if 0 < idx < len(bpts) - 1:
            t_in = (bpts[idx] - bpts[idx - 1]).normalized()
            cos_half = max(0.72, math.sqrt(max(0.5, (1.0 + t_in.dot((bpts[idx + 1] - bpts[idx]).normalized())) * 0.5)))
            scale_r = min(1.22, 1.0 / cos_half)
        ring = []
        for s in range(segs):
            a = 2.0 * math.pi * s / segs
            ring.append(bm.verts.new(pt + (u * math.cos(a) + v * math.sin(a)) * (radius * scale_r)))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for s in range(segs):
            ns = (s + 1) % segs
            bm.faces.new((rings[i][s], rings[i][ns], rings[i + 1][ns], rings[i + 1][s]))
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


def add_spoked_handwheel(prefix, center_godot, wheel_r, axis, parent):
    """Build cast-iron crimson spoked valve handwheel (torus rim + hub + 4 spokes)."""
    add_torus(f"{prefix}_Rim", wheel_r, 0.024, center_godot, MAT_ALARM_RED, axis=axis, parent=parent)
    add_cyl(f"{prefix}_Hub", 0.048, 0.048, 0.06, center_godot, MAT_CAST_IRON, axis=axis, verts=12, parent=parent, bevel=0.002)
    gx, gy, gz = center_godot
    for si in range(4):
        ang = si * math.pi * 0.25
        if axis == "Z_RUN":
            add_box(f"{prefix}_Spoke_{si}", (wheel_r * 1.90, 0.024, 0.024), (gx, gy, gz), MAT_ALARM_RED, rot=(0.0, ang, 0.0), parent=parent, bevel=0.002)
        elif axis == "X_RUN":
            add_box(f"{prefix}_Spoke_{si}", (0.024, wheel_r * 1.90, 0.024), (gx, gy, gz), MAT_ALARM_RED, rot=(ang, 0.0, 0.0), parent=parent, bevel=0.002)
        else:
            add_box(f"{prefix}_Spoke_{si}", (wheel_r * 1.90, 0.024, 0.024), (gx, gy, gz), MAT_ALARM_RED, rot=(0.0, 0.0, ang), parent=parent, bevel=0.002)


def add_inline_valve_station(prefix, pos_godot, pipe_r, pipe_axis, wheel_dir, parent):
    """Build heavy bolted cast-iron Soviet steam isolation valve station with spoked handwheel."""
    gx, gy, gz = pos_godot
    fr = pipe_r + 0.11
    # Twin mating rusted-steel flanges + cast-iron globe body
    if pipe_axis == "Z_UP":
        add_cyl(f"{prefix}_Body", pipe_r + 0.06, pipe_r + 0.06, 0.44, (gx, gy, gz), MAT_CAST_IRON, axis="Z_UP", verts=20, parent=parent, bevel=0.005)
        add_cyl(f"{prefix}_FlangeTop", fr, fr, 0.07, (gx, gy + 0.24, gz), MAT_RUSTED_FLANGE, axis="Z_UP", verts=20, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_FlangeBot", fr, fr, 0.07, (gx, gy - 0.24, gz), MAT_RUSTED_FLANGE, axis="Z_UP", verts=20, parent=parent, bevel=0.004)
    elif pipe_axis == "X_RUN":
        add_cyl(f"{prefix}_Body", pipe_r + 0.07, pipe_r + 0.07, 0.52, (gx, gy, gz), MAT_CAST_IRON, axis="X_RUN", verts=20, parent=parent, bevel=0.005)
        add_cyl(f"{prefix}_FlangeE", fr, fr, 0.08, (gx + 0.28, gy, gz), MAT_RUSTED_FLANGE, axis="X_RUN", verts=20, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_FlangeW", fr, fr, 0.08, (gx - 0.28, gy, gz), MAT_RUSTED_FLANGE, axis="X_RUN", verts=20, parent=parent, bevel=0.004)

    # Bonnet yoke, polished steel stem & spoked handwheel oriented in wheel_dir ("-X", "+Z", "+Y")
    if wheel_dir == "-X":
        add_cyl(f"{prefix}_Bonnet", 0.12, 0.09, 0.30, (gx - pipe_r - 0.16, gy, gz), MAT_DARK_STEEL, axis="X_RUN", verts=16, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_Stem", 0.028, 0.028, 0.28, (gx - pipe_r - 0.34, gy, gz), MAT_POLISHED_STEEL, axis="X_RUN", verts=10, parent=parent, bevel=0.002)
        add_spoked_handwheel(f"{prefix}_Wheel", (gx - pipe_r - 0.44, gy, gz), 0.26, "X_RUN", parent)
    elif wheel_dir == "+Z":
        add_cyl(f"{prefix}_Bonnet", 0.13, 0.095, 0.32, (gx, gy, gz + pipe_r + 0.18), MAT_DARK_STEEL, axis="Z_RUN", verts=16, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_Stem", 0.030, 0.030, 0.28, (gx, gy, gz + pipe_r + 0.36), MAT_POLISHED_STEEL, axis="Z_RUN", verts=10, parent=parent, bevel=0.002)
        add_spoked_handwheel(f"{prefix}_Wheel", (gx, gy, gz + pipe_r + 0.46), 0.30, "Z_RUN", parent)
    elif wheel_dir == "+Y":
        add_cyl(f"{prefix}_Bonnet", 0.13, 0.10, 0.34, (gx, gy + pipe_r + 0.18, gz), MAT_DARK_STEEL, axis="Z_UP", verts=16, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_Stem", 0.030, 0.030, 0.28, (gx, gy + pipe_r + 0.38, gz), MAT_POLISHED_STEEL, axis="Z_UP", verts=10, parent=parent, bevel=0.002)
        add_spoked_handwheel(f"{prefix}_Wheel", (gx, gy + pipe_r + 0.48, gz), 0.28, "Z_UP", parent)


def add_spring_hanger_trapeze(prefix, px, py, pz, pipe_r, parent):
    """Build dual-rod spring-hanger ceiling trapeze anchored flush into roof concrete deck (Y = 13.87)."""
    yoke_y = py - pipe_r - 0.09
    half_span = pipe_r + 0.16
    # Bottom steel channel saddle yoke + curved cradle shoes
    add_box(f"{prefix}_YokeBeam", (0.18, 0.10, half_span * 2.0 + 0.22), (px, yoke_y, pz), MAT_DARK_STEEL, parent=parent, bevel=0.004)
    add_box(f"{prefix}_PipeSaddlePad", (0.24, 0.08, pipe_r * 1.15), (px, py - pipe_r - 0.02, pz), MAT_RUSTED_FLANGE, parent=parent, bevel=0.003)
    # Twin vertical suspension rods + heavy yellow/olive spring-isolator canisters + roof anchor flange
    rod_len = ROOF_Y - yoke_y
    rod_mid = (ROOF_Y + yoke_y) * 0.5
    for s_tag, z_off in (("N", -half_span), ("S", half_span)):
        rz = pz + z_off
        add_cyl(f"{prefix}_Rod_{s_tag}", 0.024, 0.024, rod_len, (px, rod_mid, rz), MAT_DARK_STEEL, axis="Z_UP", verts=10, parent=parent, bevel=0.0)
        # Spring-hanger tension canister above pipe
        add_cyl(f"{prefix}_SpringCan_{s_tag}", 0.075, 0.075, 0.42, (px, py + pipe_r + 0.48, rz), MAT_HAZARD_YELLOW, axis="Z_UP", verts=14, parent=parent, bevel=0.004)
        add_cyl(f"{prefix}_SpringCapTop_{s_tag}", 0.092, 0.092, 0.04, (px, py + pipe_r + 0.70, rz), MAT_CAST_IRON, axis="Z_UP", verts=14, parent=parent, bevel=0.003)
        add_cyl(f"{prefix}_SpringCapBot_{s_tag}", 0.092, 0.092, 0.04, (px, py + pipe_r + 0.26, rz), MAT_CAST_IRON, axis="Z_UP", verts=14, parent=parent, bevel=0.003)
        # Roof concrete anchor plate flush at Y = ROOF_Y
        add_box(f"{prefix}_RoofPlate_{s_tag}", (0.22, 0.05, 0.22), (px, ROOF_Y - 0.025, rz), MAT_CAST_IRON, parent=parent, bevel=0.003)


def add_relief_vent_stack(prefix, sx, y_base, sz, valve_y, wheel_dir, parent, roof_x=None):
    """Build towering rising relief-valve vent stack with spring-loaded valve body, handwheel & roof collar."""
    stack_r = 0.095
    rx = sx if roof_x is None else roof_x
    if abs(rx - sx) < 0.01:
        total_h = ROOF_Y - y_base
        add_cyl(f"{prefix}_RiserPipe", stack_r, stack_r, total_h, (sx, y_base + total_h * 0.5, sz), MAT_THERMAL_FOIL, axis="Z_UP", verts=18, parent=parent, bevel=0.0)
    else:
        # Swept upper dogleg cleanly clearing ceiling RoofPurlin_9 (X=9.00) while staying vertical through valve station!
        dogleg_y0 = max(valve_y + 2.8, 8.20)
        dogleg_y1 = dogleg_y0 + 0.65
        pts = [
            (sx, y_base, sz),
            (sx, dogleg_y0, sz),
            (rx, dogleg_y1, sz),
            (rx, ROOF_Y, sz),
        ]
        add_swept_pipe(f"{prefix}_RiserPipe", pts, stack_r, MAT_THERMAL_FOIL, segs=18, parent=parent)
    # Bottom mating flange collar
    add_cyl(f"{prefix}_BaseFlange", stack_r + 0.06, stack_r + 0.06, 0.06, (sx, y_base + 0.03, sz), MAT_RUSTED_FLANGE, axis="Z_UP", verts=18, parent=parent, bevel=0.003)
    # Spring-loaded cast-iron pop-safety relief valve body + upper spring bonnet + test lever + handwheel
    add_cyl(f"{prefix}_ValveBody", 0.165, 0.165, 0.36, (sx, valve_y, sz), MAT_CAST_IRON, axis="Z_UP", verts=18, parent=parent, bevel=0.005)
    add_cyl(f"{prefix}_ValveFlangeTop", 0.20, 0.20, 0.06, (sx, valve_y + 0.20, sz), MAT_ALARM_RED, axis="Z_UP", verts=18, parent=parent, bevel=0.003)
    add_cyl(f"{prefix}_ValveFlangeBot", 0.20, 0.20, 0.06, (sx, valve_y - 0.20, sz), MAT_ALARM_RED, axis="Z_UP", verts=18, parent=parent, bevel=0.003)
    # Side spring relief tower + manual override spoked handwheel
    off_x = -0.24 if wheel_dir == "-X" else 0.24
    add_cyl(f"{prefix}_SpringBonnet", 0.085, 0.072, 0.36, (sx + off_x * 0.65, valve_y + 0.08, sz), MAT_SOVIET_OLIVE, axis="Z_UP", verts=14, parent=parent, bevel=0.004)
    add_cyl(f"{prefix}_HandwheelStem", 0.022, 0.022, 0.22, (sx + off_x * 1.15, valve_y, sz), MAT_POLISHED_STEEL, axis="X_RUN", verts=10, parent=parent, bevel=0.002)
    add_spoked_handwheel(f"{prefix}_Handwheel", (sx + off_x * 1.50, valve_y, sz), 0.21, "X_RUN", parent)
    # Mid-height expansion collar + flush bolted Roof Penetration Collar at Y = 13.87!
    add_cyl(f"{prefix}_MidCollar", stack_r + 0.055, stack_r + 0.055, 0.12, (rx, (max(valve_y + 3.6, 9.2) + ROOF_Y) * 0.5, sz), MAT_RUSTED_FLANGE, axis="Z_UP", verts=18, parent=parent, bevel=0.003)
    add_cyl(f"{prefix}_RoofCollarFlange", 0.22, 0.22, 0.09, (rx, ROOF_Y - 0.045, sz), MAT_CAST_IRON, axis="Z_UP", verts=20, parent=parent, bevel=0.004)


root = bpy.data.objects.new("SteamPipeGallery84", None)
col.objects.link(root)

# ============================================================================
# 1. EAST WALL 800MM MAIN STEAM SUPPLY HEADER & 550MM FEEDWATER RETURN HEADER
# ============================================================================
full_len = Z_SOUTH_WALL - Z_NORTH_WALL
mid_z = (Z_SOUTH_WALL + Z_NORTH_WALL) * 0.5

# 800mm diameter insulated main steam supply header (X = +10.38, Y = 6.62)
add_cyl("EastMainSteam800_Pipe", HEADER_800_R, HEADER_800_R, full_len, (HEADER_800_X, HEADER_800_Y, mid_z), MAT_THERMAL_FOIL, axis="Z_RUN", verts=32, parent=root, bevel=0.0)
# Flush South & North concrete wall penetration collar plates
for tag, wz in (("South", Z_SOUTH_WALL - 0.04), ("North", Z_NORTH_WALL + 0.04)):
    add_cyl(f"EastMainSteam800_WallCollar_{tag}", 0.62, 0.62, 0.12, (HEADER_800_X, HEADER_800_Y, wz), MAT_CAST_IRON, axis="Z_RUN", verts=24, parent=root, bevel=0.005)
    add_cyl(f"EastMainSteam800_WallGasket_{tag}", 0.50, 0.50, 0.18, (HEADER_800_X, HEADER_800_Y, wz + (-0.08 if tag == "South" else 0.08)), MAT_ALARM_RED, axis="Z_RUN", verts=24, parent=root, bevel=0.004)

# 550mm diameter companion lower feedwater / extraction header (X = +10.55, Y = 3.05)
add_cyl("EastFeedwater550_Pipe", HEADER_550_R, HEADER_550_R, full_len, (HEADER_550_X, HEADER_550_Y, mid_z), MAT_THERMAL_FOIL, axis="Z_RUN", verts=28, parent=root, bevel=0.0)
for tag, wz in (("South", Z_SOUTH_WALL - 0.04), ("North", Z_NORTH_WALL + 0.04)):
    add_cyl(f"EastFeedwater550_WallCollar_{tag}", 0.46, 0.46, 0.12, (HEADER_550_X, HEADER_550_Y, wz), MAT_CAST_IRON, axis="Z_RUN", verts=22, parent=root, bevel=0.005)

# Bolted Ring Flanges EVERY 4.0 METERS along BOTH East Headers!
# (Godot SteamPipeGallery3D.gd populates a 16-bolt MultiMeshInstance3D ring onto EVERY 4.0m flange!)
FLANGE_Z_LIST = [24.0 - i * 4.0 for i in range(14)]  # +24, +20, +16, ..., -28
for fi, fz in enumerate(FLANGE_Z_LIST):
    # 800mm Header twin bolted flange discs (rusted steel) — clears ColCorbelKnee_E (X>=10.84) at ALL Z!
    add_cyl(f"Main800_FlangeRing_{fi}", HEADER_800_R + 0.11, HEADER_800_R + 0.11, 0.14, (HEADER_800_X, HEADER_800_Y, fz), MAT_RUSTED_FLANGE, axis="Z_RUN", verts=24, parent=root, bevel=0.005)
    # 550mm Header twin bolted flange discs
    add_cyl(f"Feed550_FlangeRing_{fi}", HEADER_550_R + 0.095, HEADER_550_R + 0.095, 0.12, (HEADER_550_X, HEADER_550_Y, fz), MAT_RUSTED_FLANGE, axis="Z_RUN", verts=22, parent=root, bevel=0.004)

# Heavy Wall-Cantilever Steel Brackets anchored flush into East Concrete Wall (X = +12.00) strictly at BAY MID-SPANS!
# Columns sit at Z = 26, 19, 12, 5, -2, -9, -16, -23, -30 -> mid-spans clear EVERY column by 3.0m!
# Upper 800mm brackets use top-tension diagonal ties (Y >= 6.20m) so East Catwalk (Y=4.25m) has 1.95m unobstructed headroom!
BRACKET_Z_LIST = [22.5, 15.5, 8.5, 1.5, -5.5, -12.5, -19.5, -26.5]
for bi, bz in enumerate(BRACKET_Z_LIST):
    # Upper 800mm High-Clearance Cantilever Beam (Y = 6.20..6.34) + Upper Wall Plate + Top-Side Diagonal Tension Strut!
    span_u = WALL_EAST_X - (HEADER_800_X - 0.22)
    cx_u = WALL_EAST_X - span_u * 0.5
    by_u = HEADER_800_Y - HEADER_800_R - 0.08  # 6.27 -> bottom at 6.20 (1.95m clear headroom above 4.25m catwalk!)
    add_box(f"Main800_WallBeam_{bi}", (span_u, 0.14, 0.22), (cx_u, by_u, bz), MAT_DARK_STEEL, parent=root, bevel=0.005)
    add_box(f"Main800_WallPlate_{bi}", (0.08, 0.84, 0.40), (WALL_EAST_X - 0.04, by_u + 0.34, bz), MAT_CAST_IRON, parent=root, bevel=0.004)
    # Top-side diagonal tension tie-strut from beam inboard of pipe (X=10.76, Y=6.34) up to upper wall plate (X=11.96, Y=6.96)
    add_box(f"Main800_TopTensionStrut_{bi}", (1.35, 0.10, 0.14), (11.36, by_u + 0.38, bz), MAT_DARK_STEEL, rot=(0.0, math.radians(-27.3), 0.0), parent=root, bevel=0.004)
    add_cyl(f"Main800_SaddleStrap_{bi}", HEADER_800_R + 0.035, HEADER_800_R + 0.035, 0.14, (HEADER_800_X, HEADER_800_Y, bz + 0.34), MAT_CAST_IRON, axis="Z_RUN", verts=24, parent=root, bevel=0.003)

    # Lower 550mm Wall Bracket + Diagonal Knee Brace (sloping UP from lower wall plate to underside of beam!)
    span_l = WALL_EAST_X - (HEADER_550_X - 0.18)
    cx_l = WALL_EAST_X - span_l * 0.5
    by_l = HEADER_550_Y - HEADER_550_R - 0.09
    add_box(f"Feed550_WallBeam_{bi}", (span_l, 0.15, 0.20), (cx_l, by_l, bz), MAT_DARK_STEEL, parent=root, bevel=0.004)
    add_box(f"Feed550_WallPlate_{bi}", (0.08, 0.76, 0.36), (WALL_EAST_X - 0.04, by_l - 0.22, bz), MAT_CAST_IRON, parent=root, bevel=0.004)
    add_box(f"Feed550_WallKnee_{bi}", (1.10, 0.10, 0.14), (11.44, by_l - 0.27, bz), MAT_DARK_STEEL, rot=(0.0, math.radians(24.7), 0.0), parent=root, bevel=0.004)

# Crimson Thermal Expansion Bellows Joints along 800mm Main Steam Header
for bi, bz in enumerate((18.0, 2.0, -14.0)):
    add_cyl(f"Main800_ExpBellows_{bi}", HEADER_800_R + 0.09, HEADER_800_R + 0.09, 0.42, (HEADER_800_X, HEADER_800_Y, bz), MAT_ALARM_RED, axis="Z_RUN", verts=28, parent=root, bevel=0.005)
    for ring_off in (-0.23, 0.23):
        add_cyl(f"Main800_ExpFlange_{bi}_{ring_off:.2f}", HEADER_800_R + 0.13, HEADER_800_R + 0.13, 0.06, (HEADER_800_X, HEADER_800_Y, bz + ring_off), MAT_RUSTED_FLANGE, axis="Z_RUN", verts=26, parent=root, bevel=0.003)

# ============================================================================
# 2. TWIN 480MM OVERHEAD MAIN STEAM CROSSOVERS -> K-500 HP VALVE CHESTS
#    (Z = -3.60 Fore & Z = -5.20 Aft — Clears East Walkway X > 2.15 & Valve Flanges!)
# ============================================================================
K500_R = 0.24
for ki, (vz, jog_z) in enumerate(((-3.60, -2.84), (-5.20, -5.96))):
    # Tee saddle collar on 800mm East Header
    add_cyl(f"K500Branch_HeaderTee_{ki}", HEADER_800_R + 0.07, HEADER_800_R + 0.07, 0.72, (HEADER_800_X, HEADER_800_Y, vz), MAT_CAST_IRON, axis="Z_RUN", verts=24, parent=root, bevel=0.005)
    add_cyl(f"K500Branch_TeeFlange_{ki}", K500_R + 0.11, K500_R + 0.11, 0.09, (HEADER_800_X - 0.58, HEADER_800_Y, vz), MAT_RUSTED_FLANGE, axis="X_RUN", verts=22, parent=root, bevel=0.004)

    # Swept insulated crossover from East Header (10.18, 6.75, vz) -> 90° drop at X=1.88 -> jog 12cm clear of 0.40m HP flange -> bolted into K-500 HP Valve Chest!
    k500_pts = [
        (HEADER_800_X - 0.20, HEADER_800_Y, vz),
        (5.50, HEADER_800_Y, vz),
        (2.38, HEADER_800_Y, vz),
        (2.04, HEADER_800_Y - 0.14, vz),
        (1.88, HEADER_800_Y - 0.48, vz),
        (1.88, 4.55, vz),
        (1.88, 4.22, jog_z),
        (1.88, 3.22, jog_z),
        (1.88, 2.91, jog_z),
        (1.88, 2.91, vz + (0.34 if ki == 0 else -0.34)),
    ]
    add_swept_pipe(f"K500Branch_SteamPipe_{ki}", k500_pts, K500_R, MAT_THERMAL_FOIL, segs=22, parent=root)

    # Mating crimson 16-bolt flange right against K-500 HP Valve Chest side!
    add_cyl(f"K500Branch_ChestFlange_{ki}", K500_R + 0.075, K500_R + 0.075, 0.08, (1.88, 2.91, vz + (0.35 if ki == 0 else -0.35)), MAT_ALARM_RED, axis="Z_RUN", verts=20, parent=root, bevel=0.004)
    # Mid-span crimson expansion bellows & rusted steel flanges along horizontal run
    add_cyl(f"K500Branch_Bellows_{ki}", K500_R + 0.08, K500_R + 0.08, 0.34, (5.20, HEADER_800_Y, vz), MAT_ALARM_RED, axis="X_RUN", verts=22, parent=root, bevel=0.004)
    add_cyl(f"K500Branch_MidFlange_{ki}", K500_R + 0.10, K500_R + 0.10, 0.09, (3.60, HEADER_800_Y, vz), MAT_RUSTED_FLANGE, axis="X_RUN", verts=22, parent=root, bevel=0.004)

    # Overhead Isolation Gate Valve Station near East Catwalk (X = 8.65, Y = 6.75) with spoked red handwheel
    add_inline_valve_station(f"K500Branch_GateValve_{ki}", (8.65, HEADER_800_Y, vz), K500_R, "X_RUN", "+Z", root)

    # Twin Spring-Hanger Ceiling Trapeze Assemblies anchored to Roof Deck (Y = 13.87), clearing RoofPurlin_3 (X=3.00) & RoofPurlin_6 (X=6.00)!
    add_spring_hanger_trapeze(f"K500Branch_HangerE_{ki}", 6.45, HEADER_800_Y, vz, K500_R, root)
    add_spring_hanger_trapeze(f"K500Branch_HangerW_{ki}", 3.40, HEADER_800_Y, vz, K500_R, root)

    # Towering Rising Relief-Valve Vent Stack rising from (X = 2.45, Y = 6.75, vz) to Roof Collar (Y = 13.87)!
    add_relief_vent_stack(f"K500_ReliefStack_{ki}", 2.45, HEADER_800_Y + K500_R - 0.04, vz, 7.65, "-X", root)

# ============================================================================
# 3. PTN-1 & PTN-2 OVERHEAD STEAM DROPS, VOLUTE DISCHARGE LINES & RELIEF STACKS
#    PTN-1: Admission (8.45, 2.08, +7.55), Discharge (7.90, 2.05, +9.95), Relief (8.82, 2.01, +6.85)
#    PTN-2: Admission (8.45, 2.08, -10.25), Discharge (7.90, 2.05, -7.85), Relief (8.82, 2.01, -10.95)
# ============================================================================
PTN_R = 0.18
DISCH_R = 0.145
for p_idx, (adm_z, disch_z, rel_z) in enumerate(((7.55, 9.95, 6.85), (-10.25, -7.85, -10.95))):
    tag = f"PTN{p_idx + 1}"

    # 3A. Overhead 360mm Steam Supply Drop from 800mm East Header -> 90° Swept Elbow -> PTN Admission Flange
    add_cyl(f"{tag}_HeaderTee", HEADER_800_R + 0.06, HEADER_800_R + 0.06, 0.56, (HEADER_800_X, HEADER_800_Y, adm_z), MAT_CAST_IRON, axis="Z_RUN", verts=24, parent=root, bevel=0.005)
    add_cyl(f"{tag}_TeeFlange", PTN_R + 0.095, PTN_R + 0.095, 0.08, (HEADER_800_X - 0.54, HEADER_800_Y, adm_z), MAT_RUSTED_FLANGE, axis="X_RUN", verts=20, parent=root, bevel=0.004)

    drop_pts = [
        (HEADER_800_X - 0.20, HEADER_800_Y, adm_z),
        (8.92, HEADER_800_Y, adm_z),
        (8.60, HEADER_800_Y - 0.12, adm_z),
        (8.45, HEADER_800_Y - 0.42, adm_z),
        (8.45, 2.08, adm_z),
    ]
    add_swept_pipe(f"{tag}_SteamDropPipe", drop_pts, PTN_R, MAT_THERMAL_FOIL, segs=20, parent=root)
    # Bolted mating flange sitting flush on PTN Steam Chest (Y = 2.08)
    add_cyl(f"{tag}_ChestMateFlange", PTN_R + 0.09, PTN_R + 0.09, 0.08, (8.45, 2.12, adm_z), MAT_RUSTED_FLANGE, axis="Z_UP", verts=20, parent=root, bevel=0.004)
    # Mid-height cast-iron Throttle Valve Station (Y = 3.65) with red spoked handwheel facing central aisle (-X)
    add_inline_valve_station(f"{tag}_ThrottleValve", (8.45, 3.65, adm_z), PTN_R, "Z_UP", "-X", root)
    # Steel guide clamp tying drop pipe cleanly to East catwalk inner stringer height
    add_box(f"{tag}_DropSupportBracket", (1.28, 0.12, 0.18), (9.10, 4.18, adm_z), MAT_DARK_STEEL, parent=root, bevel=0.004)

    # 3B. High-Pressure Centrifugal Volute Discharge Pipe -> East 550mm Feedwater Header (Y = 3.05)
    disch_pts = [
        (7.90, 2.05, disch_z),
        (7.90, 2.75, disch_z),
        (8.02, 2.96, disch_z),
        (8.26, HEADER_550_Y, disch_z),
        (HEADER_550_X - 0.12, HEADER_550_Y, disch_z),
    ]
    add_swept_pipe(f"{tag}_FeedwaterDischPipe", disch_pts, DISCH_R, MAT_THERMAL_FOIL, segs=18, parent=root)
    add_cyl(f"{tag}_DischMateFlange", DISCH_R + 0.085, DISCH_R + 0.085, 0.07, (7.90, 2.09, disch_z), MAT_RUSTED_FLANGE, axis="Z_UP", verts=18, parent=root, bevel=0.004)
    add_cyl(f"{tag}_DischHeaderTee", HEADER_550_R + 0.06, HEADER_550_R + 0.06, 0.44, (HEADER_550_X, HEADER_550_Y, disch_z), MAT_CAST_IRON, axis="Z_RUN", verts=22, parent=root, bevel=0.004)
    add_inline_valve_station(f"{tag}_CheckValve", (9.22, HEADER_550_Y, disch_z), DISCH_R, "X_RUN", "+Z", root)

    # 3C. Towering Rising Relief-Valve Vent Stack from PTN Relief Collar (Y = 2.01) -> Catwalk Relief Valve (Y = 5.15) -> Dogleg X=8.50 clearing RoofPurlin_9 (X=9.00) -> Roof Collar (Y = 13.87)
    add_relief_vent_stack(f"{tag}_ReliefStack", 8.82, 2.01, rel_z, 5.15, "-X", root, roof_x=8.50)

# ============================================================================
# 4. TG-SN OVERHEAD STEAM SUPPLY DROP (Z = -20.05) + WEST GALLERY TIE-OVER
#    TG-SN Admission: (0.55, 2.98, -20.05), Relief: (0.92, 2.91, -20.75)
# ============================================================================
TGSN_R = 0.21
TGSN_Z = -20.05
add_cyl("TGSN_HeaderTee", HEADER_800_R + 0.07, HEADER_800_R + 0.07, 0.64, (HEADER_800_X, HEADER_800_Y, TGSN_Z), MAT_CAST_IRON, axis="Z_RUN", verts=24, parent=root, bevel=0.005)
add_cyl("TGSN_TeeFlange", TGSN_R + 0.10, TGSN_R + 0.10, 0.08, (HEADER_800_X - 0.56, HEADER_800_Y, TGSN_Z), MAT_RUSTED_FLANGE, axis="X_RUN", verts=22, parent=root, bevel=0.004)

# East-to-Center overhead supply + 90-degree vertical drop into TG-SN Steam Chest (0.55, 2.98, -20.05)
tgsn_drop_pts = [
    (HEADER_800_X - 0.20, HEADER_800_Y, TGSN_Z),
    (5.20, HEADER_800_Y, TGSN_Z),
    (1.02, HEADER_800_Y, TGSN_Z),
    (0.70, HEADER_800_Y - 0.14, TGSN_Z),
    (0.55, HEADER_800_Y - 0.44, TGSN_Z),
    (0.55, 2.98, TGSN_Z),
]
add_swept_pipe("TGSN_SteamSupplyDrop", tgsn_drop_pts, TGSN_R, MAT_THERMAL_FOIL, segs=22, parent=root)
add_cyl("TGSN_ChestMateFlange", TGSN_R + 0.09, TGSN_R + 0.09, 0.08, (0.55, 3.02, TGSN_Z), MAT_RUSTED_FLANGE, axis="Z_UP", verts=20, parent=root, bevel=0.004)
add_cyl("TGSN_BranchBellows", TGSN_R + 0.08, TGSN_R + 0.08, 0.34, (5.20, HEADER_800_Y, TGSN_Z), MAT_ALARM_RED, axis="X_RUN", verts=22, parent=root, bevel=0.004)
add_inline_valve_station("TGSN_HeaderGateValve", (8.65, HEADER_800_Y, TGSN_Z), TGSN_R, "X_RUN", "+Z", root)
add_inline_valve_station("TGSN_DropStopValve", (0.55, 4.65, TGSN_Z), TGSN_R, "Z_UP", "-X", root)
add_spring_hanger_trapeze("TGSN_HangerE1", 6.45, HEADER_800_Y, TGSN_Z, TGSN_R, root)
add_spring_hanger_trapeze("TGSN_HangerE2", 2.55, HEADER_800_Y, TGSN_Z, TGSN_R, root)

# Cross-Hall West Tie-Over Header linking TG-SN overhead tee (0.55, 6.75) -> Existing West Steam Main (-10.50, 6.75) DEAD LEVEL!
WEST_TIE_R = 0.19
west_tie_pts = [
    (0.55, HEADER_800_Y, TGSN_Z),
    (-3.40, HEADER_800_Y, TGSN_Z),
    (-7.00, HEADER_800_Y, TGSN_Z),
    (-10.50, HEADER_800_Y, TGSN_Z),
]
add_swept_pipe("WestGallery_TieOverHeader", west_tie_pts, WEST_TIE_R, MAT_THERMAL_FOIL, segs=20, parent=root)
add_cyl("WestGallery_TieTeeW", 0.38, 0.38, 0.54, (-10.50, HEADER_800_Y, TGSN_Z), MAT_CAST_IRON, axis="Z_RUN", verts=22, parent=root, bevel=0.005)
add_cyl("WestGallery_TieFlangeW", WEST_TIE_R + 0.095, WEST_TIE_R + 0.095, 0.08, (-10.02, HEADER_800_Y, TGSN_Z), MAT_RUSTED_FLANGE, axis="X_RUN", verts=20, parent=root, bevel=0.004)
add_cyl("WestGallery_TieBellows", WEST_TIE_R + 0.075, WEST_TIE_R + 0.075, 0.32, (-5.10, HEADER_800_Y, TGSN_Z), MAT_ALARM_RED, axis="X_RUN", verts=20, parent=root, bevel=0.004)
add_spring_hanger_trapeze("WestTie_Hanger1", -3.40, HEADER_800_Y, TGSN_Z, WEST_TIE_R, root)
add_spring_hanger_trapeze("WestTie_Hanger2", -7.00, HEADER_800_Y, TGSN_Z, WEST_TIE_R, root)

# TG-SN Towering Rising Relief-Valve Vent Stack from (0.92, 2.91, -20.75) -> Roof Collar (Y = 13.87)
add_relief_vent_stack("TGSN_ReliefStack", 0.92, 2.91, -20.75, 4.65, "+X", root)

# ============================================================================
# 5. CLAMPED RIVETED LINE-ID PLAQUE BACKING FRAMES (ZERO FLOATING LABEL3D!)
# ============================================================================
# 1) East 800mm Header ID Plaque facing West (-X) toward hall at (9.70, 6.75, +11.20) with steel stand-off clamps
add_box("PlaqueClamp_Main800", (0.14, 0.18, 1.40), (9.78, HEADER_800_Y, 11.20), MAT_CAST_IRON, parent=root, bevel=0.004)
add_box("PlaqueFrame_Main800", (0.05, 0.44, 1.88), (9.70, HEADER_800_Y, 11.20), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("PlaqueAlum_Main800", (0.025, 0.36, 1.78), (9.665, HEADER_800_Y, 11.20), MAT_ALUMINUM_PLAQUE, parent=root, bevel=0.002)

# 2) K-500 Overhead Crossover Line ID Plaque facing South (+Z) at X = 4.30 (cleanly clear of bellows at 5.20!)
add_box("PlaqueClamp_K500Line", (1.20, 0.16, 0.16), (4.30, HEADER_800_Y, -3.34), MAT_CAST_IRON, parent=root, bevel=0.004)
add_box("PlaqueFrame_K500Line", (1.64, 0.42, 0.05), (4.30, HEADER_800_Y, -3.24), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("PlaqueAlum_K500Line", (1.54, 0.34, 0.025), (4.30, HEADER_800_Y, -3.205), MAT_ALUMINUM_PLAQUE, parent=root, bevel=0.002)

# 3) TG-SN Overhead Line ID Plaque facing South (+Z) at X = 3.95 (cleanly clear of bellows at 5.20 & hanger at 2.55!)
add_box("PlaqueClamp_TGSNLine", (1.16, 0.16, 0.16), (3.95, HEADER_800_Y, -19.84), MAT_CAST_IRON, parent=root, bevel=0.004)
add_box("PlaqueFrame_TGSNLine", (1.58, 0.40, 0.05), (3.95, HEADER_800_Y, -19.74), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("PlaqueAlum_TGSNLine", (1.48, 0.32, 0.025), (3.95, HEADER_800_Y, -19.705), MAT_ALUMINUM_PLAQUE, parent=root, bevel=0.002)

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
    all_meshes = _collect_mesh_descendants(root)
    by_mat = {}
    for obj in all_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"PipeGallery_Static_{mname}", root)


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

# ============================================================================
# EXPORT GLB (export_yup=True, export_apply=True)
# ============================================================================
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
print(f"[FORGE-STEAM-GALLERY] Exported {OUT_PATH} with {PART_COUNT} distinct beveled CAD parts!")
