"""Blender 5.3 Hard-Surface CAD Forge: Compact Auxiliary Steam Turbine Skids (PTN-1/2 & TG-SN).

Exports two distinct 110+ part beveled, WeightedNormal hard-surface RBMK-1000 CAD assemblies:
  1. aux_turbine_ptn.glb  — Turbo-Feedwater Pump Unit (Питательный Турбонасос ПТН-1 / ПТН-2)
     with multi-stage centrifugal high-pressure feedwater volute pump, tie-rods & discharge flange.
  2. aux_turbine_tgsn.glb — Auxiliary House-Load 6kV Turbogenerator (ТГ-СН)
     with compact ribbed 6kV generator stator barrel, cooler louvers, exciter cowl & 3-phase copper busbars.

Shared exact local coordinate frame (Origin Y_godot = 0.0 sits flush on top of concrete plinth/island):
  - Machined steel skid bedplate: X = -1.13..+1.13, Y = 0.0..0.18, Z = -2.80..+2.80
  - Coaxial shaft centerline: X = 0.0, Y = 1.00
  - Steam Admission Top Flange:   (X = +0.55, Y = 1.63, Z = -0.85), radius 0.27m
  - Relief Valve Collar:          (X = +0.92, Y = 1.56, Z = -1.55), radius 0.14m
  - Volute Discharge Flange (PTN):(X =  0.00, Y = 1.60, Z = +1.55), radius 0.23m
  - Beacon Crown Plinth Top:      (X =  0.00, Y = 1.86, Z = -1.25)
  - Fore Nameplate Aluminum Face: (X =  0.00, Y = 0.56, Z = +2.745) facing +Z
  - Side Nameplate Aluminum Face: (X = -0.955, Y = 1.38, Z = -1.25) facing -X (West)
                                  and (X = +0.955, Y = 1.38, Z = +1.53) facing +X (East, TG-SN)

Coordinate convention (export_yup=True -> Godot 4.7):
  Blender +X = Godot +X (East)
  Blender +Y = Godot -Z (North / Aft)
  Blender -Y = Godot +Z (South / Fore)
  Blender +Z = Godot +Y (Up)
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_DIR = os.path.abspath(os.path.dirname(__file__))
SHAFT_Y = 1.00


def gz_to_by(gz):
    return -gz


def build_variant(variant_name, out_filename):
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

    part_count = [0]

    def finalize_obj(obj, mat, bevel_width=0.005, segments=2, smooth=True):
        part_count[0] += 1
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
        if axis == "SHAFT":
            obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
        elif axis == "X_SIDE":
            obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
        if parent:
            obj.parent = parent
        return finalize_obj(obj, mat, bevel_width=bevel)

    def add_torus_wheel(name, major_r, minor_r, loc_godot_xyz, mat, axis="SHAFT", parent=None):
        gx, gy_up, gz = loc_godot_xyz
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        segs_maj = 20
        segs_min = 8
        rings = []
        for i in range(segs_maj):
            a = 2.0 * math.pi * i / segs_maj
            ca, sa = math.cos(a), math.sin(a)
            ring = []
            for j in range(segs_min):
                b = 2.0 * math.pi * j / segs_min
                cb, sb = math.cos(b), math.sin(b)
                r = major_r + cb * minor_r
                pt = Vector((ca * r, sa * r, sb * minor_r))
                ring.append(bm.verts.new(pt))
            rings.append(ring)
        for i in range(segs_maj):
            ni = (i + 1) % segs_maj
            for j in range(segs_min):
                nj = (j + 1) % segs_min
                bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        col.objects.link(obj)
        obj.location = Vector((gx, gz_to_by(gz), gy_up))
        if axis == "SHAFT":
            obj.rotation_euler = Euler((math.pi * 0.5, 0.0, 0.0), "XYZ")
        elif axis == "X_SIDE":
            obj.rotation_euler = Euler((0.0, math.pi * 0.5, 0.0), "XYZ")
        if parent:
            obj.parent = parent
        return finalize_obj(obj, mat, bevel_width=0.0)

    def add_extruded_profile(name, pts_xy_godot, z_aft, z_fore, mat, parent=None, bevel=0.008):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        by0 = gz_to_by(z_fore)
        by1 = gz_to_by(z_aft)
        v_fore = [bm.verts.new((px, by0, py)) for (px, py) in pts_xy_godot]
        v_aft = [bm.verts.new((px, by1, py)) for (px, py) in pts_xy_godot]
        n = len(pts_xy_godot)
        for i in range(n):
            ni = (i + 1) % n
            bm.faces.new((v_fore[i], v_fore[ni], v_aft[ni], v_aft[i]))
        bm.faces.new(list(reversed(v_fore)))
        bm.faces.new(v_aft)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        col.objects.link(obj)
        if parent:
            obj.parent = parent
        return finalize_obj(obj, mat, bevel_width=bevel)

    def add_gusset_triangle(name, x_in, x_out, y_bot, y_top, gz, thick, mat, parent=None):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        by = gz_to_by(gz)
        ht = thick * 0.5
        p0 = (x_in, by - ht, y_bot)
        p1 = (x_out, by - ht, y_bot)
        p2 = (x_in, by - ht, y_top)
        q0 = (x_in, by + ht, y_bot)
        q1 = (x_out, by + ht, y_bot)
        q2 = (x_in, by + ht, y_top)
        vp = [bm.verts.new(p) for p in (p0, p1, p2)]
        vq = [bm.verts.new(q) for q in (q0, q1, q2)]
        bm.faces.new((vp[0], vp[1], vp[2]))
        bm.faces.new((vq[2], vq[1], vq[0]))
        for i in range(3):
            ni = (i + 1) % 3
            bm.faces.new((vp[i], vq[i], vq[ni], vp[ni]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        col.objects.link(obj)
        if parent:
            obj.parent = parent
        return finalize_obj(obj, mat, bevel_width=0.004)

    def add_swept_pipe(name, pts_godot, radius, mat, segs=16, parent=None):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bpts = [Vector((gx, gz_to_by(gz), gy)) for (gx, gy, gz) in pts_godot]
        rings = []
        for idx, pt in enumerate(bpts):
            if idx == 0:
                tang = (bpts[1] - bpts[0]).normalized()
            elif idx == len(bpts) - 1:
                tang = (bpts[-1] - bpts[-2]).normalized()
            else:
                tang = ((bpts[idx + 1] - bpts[idx]).normalized() + (bpts[idx] - bpts[idx - 1]).normalized()).normalized()
            ref = Vector((1.0, 0.0, 0.0)) if abs(tang.dot(Vector((0.0, 0.0, 1.0)))) > 0.92 else Vector((0.0, 0.0, 1.0))
            u = ref.cross(tang).normalized()
            v = tang.cross(u).normalized()
            ring = []
            for s in range(segs):
                a = 2.0 * math.pi * s / segs
                ring.append(bm.verts.new(pt + (u * math.cos(a) + v * math.sin(a)) * radius))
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

    root = bpy.data.objects.new(f"AuxTurbineSkid_{variant_name}", None)
    col.objects.link(root)

    static_root = bpy.data.objects.new("Aux_StaticBody", None)
    col.objects.link(static_root)
    static_root.parent = root

    rotor_root = bpy.data.objects.new("Aux_RotatingRotor", None)
    col.objects.link(rotor_root)
    rotor_root.location = Vector((0.0, 0.0, SHAFT_Y))
    rotor_root.parent = root

    rails_root = bpy.data.objects.new("Aux_PerimeterRailings", None)
    col.objects.link(rails_root)
    rails_root.parent = root

    # ========================================================================
    # 1. WELDED I-BEAM SKID BEDPLATE & DRIP PAN (Y = 0.0 .. 0.18, L = 5.60m)
    # ========================================================================
    add_box("Skid_BasePlate", (2.26, 0.06, 5.60), (0.0, 0.03, 0.0), MAT_CAST_IRON, parent=static_root, bevel=0.006)
    add_box("Skid_UpperDeck", (2.06, 0.12, 5.44), (0.0, 0.12, 0.0), MAT_DARK_STEEL, parent=static_root, bevel=0.006)
    # Longitudinal side I-beam rails & cross-channel webs
    for sx_s in (-1.0, 1.0):
        add_box(f"Skid_SideBeam_{int(sx_s)}", (0.14, 0.18, 5.56), (sx_s * 1.03, 0.09, 0.0), MAT_CAST_IRON, parent=static_root, bevel=0.005)
        add_box(f"Skid_HazardTrim_{int(sx_s)}", (0.04, 0.06, 5.52), (sx_s * 1.12, 0.15, 0.0), MAT_HAZARD_YELLOW, parent=static_root, bevel=0.003)
        # 5 welded anchor pad lugs per side
        for li in range(5):
            lz = -2.40 + li * 1.20
            add_box(f"Skid_AnchorLug_{int(sx_s)}_{li}", (0.18, 0.045, 0.24), (sx_s * 1.14, 0.0225, lz), MAT_DARK_STEEL, parent=static_root, bevel=0.003)

    # Fore & Aft end bumper channels + lifting jack eyes
    for ez in (-2.76, 2.76):
        add_box(f"Skid_EndChannel_{ez:.1f}", (2.28, 0.18, 0.10), (0.0, 0.09, ez), MAT_CAST_IRON, parent=static_root, bevel=0.005)
        for lx in (-0.88, 0.88):
            add_cyl(f"Skid_LiftEye_{ez:.1f}_{lx:.1f}", 0.065, 0.065, 0.08, (lx, 0.14, ez + (0.06 if ez > 0 else -0.06)), MAT_HAZARD_YELLOW, axis="SHAFT", verts=14, parent=static_root, bevel=0.003)

    # Fore Stamped Aluminum Nameplate Pedestal (Z = +2.68, facing South +Z doorway!)
    add_box("Fore_PlaquePedestal", (1.12, 0.64, 0.22), (0.0, 0.48, 2.60), MAT_CAST_IRON, parent=static_root, bevel=0.008)
    add_box("Fore_PlaqueCapBar", (1.16, 0.05, 0.26), (0.0, 0.82, 2.60), MAT_HAZARD_YELLOW, parent=static_root, bevel=0.004)
    add_box("Fore_PlaqueFrame", (0.96, 0.44, 0.04), (0.0, 0.56, 2.715), MAT_BRASS, parent=static_root, bevel=0.004)
    # Front face at Z = +2.745!
    add_box("Fore_PlaqueAlumPlate", (0.88, 0.36, 0.02), (0.0, 0.56, 2.735), MAT_ALUMINUM_PLAQUE, parent=static_root, bevel=0.002)
    for rx in (-0.40, 0.40):
        for ry in (0.42, 0.70):
            add_cyl(f"Fore_PlaqueRivet_{rx:.2f}_{ry:.2f}", 0.011, 0.011, 0.018, (rx, ry, 2.744), MAT_BRASS, axis="SHAFT", verts=8, parent=static_root, bevel=0.001)

    # ========================================================================
    # 2. COMPACT ARCHED SOVIET OLIVE STEAM TURBINE CASING (Z = -2.15 .. -0.35)
    # ========================================================================
    T_Z0 = -2.15
    T_Z1 = -0.35
    T_ZC = (T_Z0 + T_Z1) * 0.5  # -1.25
    T_LEN = T_Z1 - T_Z0  # 1.80m

    # Tapered lower exhaust cradle (Y = 0.18 .. 0.92)
    lower_prof = [
        (-0.88, 0.18),
        (0.88, 0.18),
        (0.88, 0.30),
        (0.80, 0.92),
        (-0.80, 0.92),
        (-0.88, 0.30),
    ]
    add_extruded_profile("Turb_LowerExhaustSkirt", lower_prof, T_Z0, T_Z1, MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.008)

    # Horizontal split-flange bolting ledges (X = ±0.98, Y = 0.92 .. 1.08 -> Godot MultiMesh M36 hex bolts!)
    add_box("Turb_SplitFlangeLower", (1.96, 0.075, T_LEN + 0.08), (0.0, 0.955, T_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.005)
    add_box("Turb_SplitFlangeUpper", (1.96, 0.075, T_LEN + 0.08), (0.0, 1.045, T_ZC), MAT_SOVIET_OLIVE, parent=static_root, bevel=0.005)

    # Arched Soviet Olive Upper Steam Casing Hood (Y = 1.08 .. 1.82)
    upper_prof = [(-0.82, 1.08), (0.82, 1.08)]
    for si in range(19):
        ang = math.pi * float(si) / 18.0
        ax = math.cos(ang) * 0.80
        ay = min(1.08 + math.sin(ang) * 0.76, 1.80)
        upper_prof.append((ax, ay))
    add_extruded_profile("Turb_UpperArchedHood", upper_prof, T_Z0 + 0.04, T_Z1 - 0.04, MAT_SOVIET_OLIVE, parent=static_root, bevel=0.008)

    # 4 External Curved Stiffening Arch Ribs
    rib_prof = [(-0.88, 1.08), (0.88, 1.08)]
    for si in range(19):
        ang = math.pi * float(si) / 18.0
        rx = math.cos(ang) * 0.87
        ry = min(1.08 + math.sin(ang) * 0.82, 1.86)
        rib_prof.append((rx, ry))
    for ri in range(4):
        rz = T_Z0 + 0.24 + ri * ((T_LEN - 0.48) / 3.0)
        add_extruded_profile(f"Turb_StiffeningArch_{ri}", rib_prof, rz - 0.045, rz + 0.045, MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.004)

    # Top Crown Beacon Mounting Plinth (top surface at Y = 1.86, center Z = -1.25)
    add_box("Turb_CrownBeaconPlinth", (0.48, 0.14, 0.56), (0.0, 1.79, T_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.006)
    add_box("Turb_CrownBeaconPad", (0.38, 0.04, 0.40), (0.0, 1.86, T_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.004)

    # Fore & Aft Shaft Labyrinth Gland Housings + Aft Thrust Bearing Cap
    add_cyl("Turb_ShaftGlandFore", 0.28, 0.24, 0.18, (0.0, SHAFT_Y, T_Z1 + 0.05), MAT_CAST_IRON, axis="SHAFT", verts=20, parent=static_root, bevel=0.004)
    add_cyl("Turb_ShaftGlandAft", 0.30, 0.26, 0.24, (0.0, SHAFT_Y, T_Z0 - 0.08), MAT_CAST_IRON, axis="SHAFT", verts=20, parent=static_root, bevel=0.004)
    add_box("Turb_AftBearingPedestal", (0.76, 0.86, 0.38), (0.0, 0.61, -2.42), MAT_CAST_IRON, parent=static_root, bevel=0.008)
    add_cyl("Turb_AftBearingCap", 0.26, 0.26, 0.36, (0.0, SHAFT_Y, -2.42), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=20, parent=static_root, bevel=0.005)
    add_cyl("Turb_AftTachDome", 0.14, 0.12, 0.16, (0.0, SHAFT_Y, -2.65), MAT_BRASS, axis="SHAFT", verts=16, parent=static_root, bevel=0.003)

    # Side Gusset Brackets & Bolted Inspection Hatches
    for s_tag, sign in (("W", -1.0), ("E", 1.0)):
        for gi in range(4):
            gz = T_Z0 + 0.24 + gi * ((T_LEN - 0.48) / 3.0)
            add_gusset_triangle(f"Turb_SkirtGusset_{s_tag}_{gi}", sign * 0.80, sign * 0.96, 0.18, 0.92, gz, 0.055, MAT_CAST_IRON, parent=static_root)
        # Forged lifting trunnions on turbine shoulders
        add_cyl(f"Turb_LiftTrunnion_{s_tag}", 0.075, 0.068, 0.22, (sign * 0.84, 1.50, T_ZC), MAT_CAST_IRON, axis="X_SIDE", verts=14, parent=static_root, bevel=0.004)

    # West-Flank Brushed Aluminum Side Plaque Backing Plate (grounded flush via cast-iron standoff into skirt; front face at X = -0.905!)
    add_box("Turb_WestPlaqueBracket", (0.10, 0.32, 0.74), (-0.825, 0.62, T_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.004)
    add_box("Turb_WestPlaqueFrame", (0.04, 0.36, 0.82), (-0.865, 0.62, T_ZC), MAT_BRASS, parent=static_root, bevel=0.004)
    add_box("Turb_WestPlaqueAlum", (0.02, 0.30, 0.74), (-0.895, 0.62, T_ZC), MAT_ALUMINUM_PLAQUE, parent=static_root, bevel=0.002)
    for rz_off in (-0.33, 0.33):
        for ry in (0.50, 0.74):
            add_cyl(f"Turb_WestPlaqueRivet_{rz_off:.2f}_{ry:.2f}", 0.010, 0.010, 0.016, (-0.904, ry, T_ZC + rz_off), MAT_BRASS, axis="X_SIDE", verts=8, parent=static_root, bevel=0.001)

    # ========================================================================
    # 3. EAST STEAM ADMISSION CHEST, THROTTLE HANDWHEEL & RELIEF COLLAR
    # ========================================================================
    # Main Steam Admission Chest at (X = +0.55, Z = -0.85), top crimson flange EXACTLY at Y = 1.63!
    add_cyl("SteamChest_Body", 0.24, 0.24, 0.64, (0.55, 1.24, -0.85), MAT_CAST_IRON, axis="Z_UP", verts=20, parent=static_root, bevel=0.006)
    add_cyl("SteamChest_InletNeck", 0.18, 0.18, 0.36, (0.32, 1.26, -0.85), MAT_CAST_IRON, axis="X_SIDE", verts=18, parent=static_root, bevel=0.004)
    add_cyl("SteamChest_TopFlange", 0.27, 0.27, 0.08, (0.55, 1.59, -0.85), MAT_ALARM_RED, axis="Z_UP", verts=20, parent=static_root, bevel=0.004)
    # Front-mounted Hydraulic Throttle Servo + Red Spoked Override Handwheel
    add_cyl("SteamChest_ServoCyl", 0.13, 0.13, 0.32, (0.55, 1.24, -0.50), MAT_DARK_STEEL, axis="SHAFT", verts=16, parent=static_root, bevel=0.004)
    add_cyl("SteamChest_ValveStem", 0.024, 0.024, 0.18, (0.55, 1.24, -0.32), MAT_BRASS, axis="SHAFT", verts=10, parent=static_root, bevel=0.002)
    add_torus_wheel("SteamChest_HandwheelRim", 0.16, 0.022, (0.55, 1.24, -0.22), MAT_ALARM_RED, axis="SHAFT", parent=static_root)
    for sp in range(4):
        ang = sp * math.pi * 0.25
        add_box(f"SteamChest_WheelSpoke_{sp}", (0.30, 0.022, 0.022), (0.55, 1.24, -0.22), MAT_ALARM_RED, rot=(0.0, ang, 0.0), parent=static_root, bevel=0.002)

    # Secondary East Relief-Valve Stub Collar at (X = +0.92, Y = 1.56, Z = -1.55) for towering relief vent stack!
    add_cyl("ReliefStub_ElbowArm", 0.10, 0.10, 0.42, (0.72, 1.38, -1.55), MAT_CAST_IRON, axis="X_SIDE", verts=16, parent=static_root, bevel=0.004)
    add_cyl("ReliefStub_Riser", 0.10, 0.10, 0.20, (0.92, 1.46, -1.55), MAT_CAST_IRON, axis="Z_UP", verts=16, parent=static_root, bevel=0.004)
    add_cyl("ReliefStub_Flange", 0.145, 0.145, 0.05, (0.92, 1.56, -1.55), MAT_ALARM_RED, axis="Z_UP", verts=16, parent=static_root, bevel=0.003)

    # West-side Exhaust Drain Manifold Pipe descending cleanly into bedplate collar
    add_swept_pipe(
        "Turb_WestExhaustDrainPipe",
        [(-0.74, 0.84, -1.65), (-0.98, 0.84, -1.65), (-1.02, 0.65, -1.65), (-1.02, 0.18, -1.65)],
        0.095,
        MAT_THERMAL_FOIL,
        segs=16,
        parent=static_root,
    )
    add_cyl("Turb_WestExhaustFloorCollar", 0.15, 0.15, 0.06, (-1.02, 0.21, -1.65), MAT_CAST_IRON, axis="Z_UP", verts=16, parent=static_root, bevel=0.003)

    # ========================================================================
    # 4. GEARED COUPLING BOX & GOVERNOR DOME (Z = -0.05 .. +0.60)
    # ========================================================================
    add_box("Gearbox_LowerHousing", (0.96, 0.82, 0.66), (0.0, 0.59, 0.26), MAT_CAST_IRON, parent=static_root, bevel=0.008)
    add_box("Gearbox_UpperCover", (0.88, 0.56, 0.60), (0.0, 1.24, 0.26), MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.008)
    add_box("Gearbox_MidFlange", (1.06, 0.08, 0.72), (0.0, 1.00, 0.26), MAT_DARK_STEEL, parent=static_root, bevel=0.004)
    # Top inspection hatch + mechanical overspeed governor dome
    add_box("Gearbox_TopHatch", (0.54, 0.06, 0.42), (0.0, 1.54, 0.26), MAT_CAST_IRON, parent=static_root, bevel=0.004)
    add_cyl("Gearbox_GovernorDome", 0.16, 0.14, 0.28, (0.28, 1.66, 0.26), MAT_SOVIET_OLIVE, axis="Z_UP", verts=18, parent=static_root, bevel=0.004)
    add_cyl("Gearbox_GovernorCap", 0.18, 0.10, 0.08, (0.28, 1.82, 0.26), MAT_BRASS, axis="Z_UP", verts=16, parent=static_root, bevel=0.003)
    # Gearbox cooling ribs on East flank
    for rbi in range(5):
        ry = 0.36 + rbi * 0.11
        add_box(f"Gearbox_CoolRib_E_{rbi}", (0.08, 0.035, 0.56), (0.50, ry, 0.26), MAT_CAST_IRON, parent=static_root, bevel=0.002)

    # ========================================================================
    # 5. CAST-IRON SHELL-AND-TUBE OIL COOLER CYLINDER & LUBE PIPING (WEST FLANK)
    # ========================================================================
    OC_X = -0.82
    OC_Y = 0.52
    OC_Z = 0.38
    add_cyl("OilCooler_ShellDrum", 0.22, 0.22, 1.18, (OC_X, OC_Y, OC_Z), MAT_CAST_IRON, axis="SHAFT", verts=22, parent=static_root, bevel=0.005)
    add_cyl("OilCooler_BonnetFore", 0.25, 0.22, 0.14, (OC_X, OC_Y, OC_Z + 0.64), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=20, parent=static_root, bevel=0.004)
    add_cyl("OilCooler_BonnetAft", 0.25, 0.22, 0.14, (OC_X, OC_Y, OC_Z - 0.64), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=20, parent=static_root, bevel=0.004)
    add_cyl("OilCooler_FlangeFore", 0.28, 0.28, 0.05, (OC_X, OC_Y, OC_Z + 0.56), MAT_DARK_STEEL, axis="SHAFT", verts=20, parent=static_root, bevel=0.003)
    add_cyl("OilCooler_FlangeAft", 0.28, 0.28, 0.05, (OC_X, OC_Y, OC_Z - 0.56), MAT_DARK_STEEL, axis="SHAFT", verts=20, parent=static_root, bevel=0.003)
    # Twin saddle cradles grounded flush to bedplate deck (Y = 0.18)
    for sz in (OC_Z - 0.36, OC_Z + 0.36):
        add_box(f"OilCooler_Saddle_{sz:.2f}", (0.36, 0.34, 0.10), (OC_X, 0.35, sz), MAT_DARK_STEEL, parent=static_root, bevel=0.004)
    # Lube-oil supply & return steel pipes connecting oil cooler into gearbox + brass pressure tap
    add_swept_pipe("OilCooler_PipeSupply", [(OC_X, OC_Y + 0.22, OC_Z - 0.25), (OC_X, 0.88, OC_Z - 0.25), (-0.46, 0.88, OC_Z - 0.25)], 0.036, MAT_BRASS, segs=12, parent=static_root)
    add_swept_pipe("OilCooler_PipeReturn", [(OC_X, OC_Y + 0.22, OC_Z + 0.18), (OC_X, 0.82, OC_Z + 0.18), (-0.46, 0.82, OC_Z + 0.18)], 0.036, MAT_BRASS, segs=12, parent=static_root)
    add_cyl("OilCooler_PipeCollarA", 0.062, 0.062, 0.04, (-0.48, 0.88, OC_Z - 0.25), MAT_CAST_IRON, axis="X_SIDE", verts=12, parent=static_root, bevel=0.002)
    add_cyl("OilCooler_PipeCollarB", 0.062, 0.062, 0.04, (-0.48, 0.82, OC_Z + 0.18), MAT_CAST_IRON, axis="X_SIDE", verts=12, parent=static_root, bevel=0.002)

    # ========================================================================
    # 6. FORE DRIVEN UNIT: PTN CENTRIFUGAL VOLUTE PUMP  vs.  TG-SN 6kV GENERATOR
    # ========================================================================
    if variant_name == "PTN":
        # High-Pressure Multi-Stage Centrifugal Feedwater Volute Pump (Z = +0.92 .. +2.24, center +1.55)
        P_ZC = 1.55
        add_box("Pump_LowerFootCradle", (1.36, 0.64, 1.24), (0.0, 0.50, P_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.008)
        # Main forged high-pressure barrel casing
        add_cyl("Pump_ForgedBarrel", 0.58, 0.58, 1.12, (0.0, SHAFT_Y, P_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=36, parent=static_root, bevel=0.008)
        # Massive Fore & Aft Forged Cover Flanges
        add_cyl("Pump_ForeForgedCover", 0.72, 0.72, 0.14, (0.0, SHAFT_Y, P_ZC + 0.56), MAT_CAST_IRON, axis="SHAFT", verts=36, parent=static_root, bevel=0.006)
        add_cyl("Pump_AftForgedCover", 0.72, 0.72, 0.14, (0.0, SHAFT_Y, P_ZC - 0.56), MAT_CAST_IRON, axis="SHAFT", verts=36, parent=static_root, bevel=0.006)
        # 8 Heavy External High-Pressure Tension Tie-Rods spanning cover-to-cover
        for ti in range(8):
            ang = 2.0 * math.pi * ti / 8.0 + math.pi / 8.0
            tx = math.cos(ang) * 0.65
            ty = SHAFT_Y + math.sin(ang) * 0.65
            add_cyl(f"Pump_TieRod_{ti}", 0.028, 0.028, 1.38, (tx, ty, P_ZC), MAT_POLISHED_STEEL, axis="SHAFT", verts=10, parent=static_root, bevel=0.002)
            add_cyl(f"Pump_TieNutF_{ti}", 0.040, 0.040, 0.048, (tx, ty, P_ZC + 0.65), MAT_DARK_STEEL, axis="SHAFT", verts=6, parent=static_root, bevel=0.002)
            add_cyl(f"Pump_TieNutA_{ti}", 0.040, 0.040, 0.048, (tx, ty, P_ZC - 0.65), MAT_DARK_STEEL, axis="SHAFT", verts=6, parent=static_root, bevel=0.002)

        # Scroll Volute Discharge Snail Housing rising to exact top Discharge Flange at (0.0, 1.60, +1.55)!
        volute_prof = [
            (-0.42, 1.12),
            (0.42, 1.12),
            (0.36, 1.48),
            (0.24, 1.56),
            (-0.24, 1.56),
            (-0.36, 1.48),
        ]
        add_extruded_profile("Pump_VoluteDischargeScroll", volute_prof, P_ZC - 0.24, P_ZC + 0.24, MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.008)
        add_cyl("Pump_DischargeNeck", 0.17, 0.17, 0.22, (0.0, 1.48, P_ZC), MAT_CAST_IRON, axis="Z_UP", verts=20, parent=static_root, bevel=0.004)
        add_cyl("Pump_DischargeFlange", 0.23, 0.23, 0.06, (0.0, 1.59, P_ZC), MAT_ALARM_RED, axis="Z_UP", verts=20, parent=static_root, bevel=0.004)

        # East-side Suction Intake Volute & Grounded Suction Manifold Collar (bolts flush to bedplate!)
        add_swept_pipe(
            "Pump_SuctionIntakePipe",
            [(0.52, 0.96, P_ZC + 0.22), (0.86, 0.96, P_ZC + 0.22), (0.88, 0.72, P_ZC + 0.22), (0.88, 0.18, P_ZC + 0.22)],
            0.145,
            MAT_CAST_IRON,
            segs=18,
            parent=static_root,
        )
        add_cyl("Pump_SuctionBaseCollar", 0.21, 0.21, 0.07, (0.88, 0.215, P_ZC + 0.22), MAT_DARK_STEEL, axis="Z_UP", verts=18, parent=static_root, bevel=0.004)

        # Fore Thrust Bearing Housing & Brass Oil Cup (Z = +2.32)
        add_cyl("Pump_ForeThrustHub", 0.28, 0.22, 0.24, (0.0, SHAFT_Y, P_ZC + 0.74), MAT_CAST_IRON, axis="SHAFT", verts=20, parent=static_root, bevel=0.005)
        add_cyl("Pump_ForeOilSightCup", 0.055, 0.055, 0.10, (0.0, SHAFT_Y + 0.26, P_ZC + 0.74), MAT_BRASS, axis="Z_UP", verts=12, parent=static_root, bevel=0.002)

    else:
        # Compact 6kV Auxiliary House-Load Turbogenerator Barrel (ТГ-СН, Z = +0.88 .. +2.18, center +1.53)
        G_Z0 = 0.88
        G_Z1 = 2.18
        G_ZC = (G_Z0 + G_Z1) * 0.5  # 1.53
        G_LEN = G_Z1 - G_Z0  # 1.30m

        add_box("Gen6kV_LowerCradle", (1.52, 0.66, G_LEN - 0.06), (0.0, 0.51, G_ZC), MAT_CAST_IRON, parent=static_root, bevel=0.008)
        add_cyl("Gen6kV_StatorBarrel", 0.74, 0.74, G_LEN, (0.0, SHAFT_Y, G_ZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=36, parent=static_root, bevel=0.008)
        for ri in range(5):
            rz = G_Z0 + 0.14 + ri * ((G_LEN - 0.28) / 4.0)
            add_cyl(f"Gen6kV_StiffRib_{ri}", 0.80, 0.80, 0.075, (0.0, SHAFT_Y, rz), MAT_SOVIET_DARK_OLIVE, axis="SHAFT", verts=36, parent=static_root, bevel=0.004)
        for tag, ez, sgn in (("Fore", G_Z1, 1.0), ("Aft", G_Z0, -1.0)):
            add_cyl(f"Gen6kV_EndShield_{tag}", 0.70, 0.60, 0.14, (0.0, SHAFT_Y, ez + sgn * 0.07), MAT_CAST_IRON, axis="SHAFT", verts=36, parent=static_root, bevel=0.005)
            add_cyl(f"Gen6kV_EndFlange_{tag}", 0.77, 0.77, 0.06, (0.0, SHAFT_Y, ez), MAT_DARK_STEEL, axis="SHAFT", verts=36, parent=static_root, bevel=0.004)

        # Dual Air-Cooler Louver Stacks (East & West)
        for s_tag, sign in (("W", -1.0), ("E", 1.0)):
            lx = sign * 0.80
            add_box(f"Gen6kV_CoolerBox_{s_tag}", (0.24, 0.74, 0.72), (lx, 1.16, G_ZC), MAT_SOVIET_DARK_OLIVE, parent=static_root, bevel=0.006)
            for li in range(5):
                ly = 0.88 + li * 0.13
                add_box(f"Gen6kV_Louver_{s_tag}_{li}", (0.06, 0.036, 0.60), (lx + sign * 0.12, ly, G_ZC), MAT_LOUVER_RECESS, rot=(0.0, sign * math.radians(24.0), 0.0), parent=static_root, bevel=0.002)

        # 6kV 3-Phase Copper Busbar Terminal Box on West Flank + Ceramic Insulator Standoffs + Floor Collars
        add_box("Gen6kV_BusbarHood", (0.28, 0.36, 0.78), (-0.86, 0.64, G_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.006)
        for ph in (-1, 0, 1):
            pz = G_ZC + ph * 0.20
            add_cyl(f"Gen6kV_CeramicIns_{ph+1}", 0.048, 0.048, 0.16, (-0.96, 0.48, pz), MAT_CERAMIC, axis="Z_UP", verts=12, parent=static_root, bevel=0.003)
            add_box(f"Gen6kV_CopperBus_{ph+1}", (0.032, 0.36, 0.072), (-0.96, 0.34, pz), MAT_COPPER_BUS, parent=static_root, bevel=0.002)
            add_cyl(f"Gen6kV_BusCollar_{ph+1}", 0.064, 0.064, 0.05, (-0.96, 0.205, pz), MAT_CAST_IRON, axis="Z_UP", verts=12, parent=static_root, bevel=0.002)

        # Compact End-Mounted Brushless Exciter Cowl (Z = +2.22 .. +2.54)
        add_box("Gen6kV_ExciterCowl", (0.86, 0.84, 0.36), (0.0, 0.92, 2.36), MAT_SOVIET_OLIVE, parent=static_root, bevel=0.008)
        add_cyl("Gen6kV_ExciterEndCap", 0.32, 0.28, 0.10, (0.0, SHAFT_Y, 2.55), MAT_CAST_IRON, axis="SHAFT", verts=20, parent=static_root, bevel=0.004)
        # Top Lifting Lugs + Terminal Junction Box
        add_box("Gen6kV_TopTerminalBox", (0.48, 0.24, 0.42), (0.0, 1.84, G_ZC), MAT_DARK_STEEL, parent=static_root, bevel=0.006)
        # East Side Plaque Backing Plate mounted flush against Gen6kV_LowerCradle (X = +0.76, front face at X = +0.820!)
        add_box("Gen6kV_EastPlaqueFrame", (0.04, 0.34, 0.78), (0.780, 0.56, G_ZC), MAT_BRASS, parent=static_root, bevel=0.004)
        add_box("Gen6kV_EastPlaqueAlum", (0.02, 0.28, 0.70), (0.810, 0.56, G_ZC), MAT_ALUMINUM_PLAQUE, parent=static_root, bevel=0.002)
        for rz_off in (-0.31, 0.31):
            for ry in (0.45, 0.67):
                add_cyl(f"Gen6kV_EastPlaqueRivet_{rz_off:.2f}_{ry:.2f}", 0.010, 0.010, 0.016, (0.819, ry, G_ZC + rz_off), MAT_BRASS, axis="X_SIDE", verts=8, parent=static_root, bevel=0.001)

    # ========================================================================
    # 7. EXPOSED ROTATING POLISHED-STEEL SHAFT & 8-BOLT FLANGED COUPLINGS
    # ========================================================================
    for sname, za, zb, srad in (("AuxShaft_TurbGear", -0.35, -0.05, 0.115), ("AuxShaft_GearDriven", 0.58, 0.96, 0.115)):
        zc = (za + zb) * 0.5
        slen = zb - za
        add_cyl(sname, srad, srad, slen, (0.0, 0.0, zc), MAT_POLISHED_STEEL, axis="SHAFT", verts=22, parent=rotor_root, bevel=0.002)
        add_box(f"{sname}_Keyway", (0.032, 0.028, slen * 0.85), (0.0, srad + 0.006, zc), MAT_DARK_STEEL, parent=rotor_root, bevel=0.002)

    for ci, cz in enumerate((-0.20, 0.74)):
        crad = 0.22
        add_cyl(f"AuxCoupling_DiscA_{ci}", crad, crad, 0.055, (0.0, 0.0, cz + 0.035), MAT_POLISHED_STEEL, axis="SHAFT", verts=22, parent=rotor_root, bevel=0.004)
        add_cyl(f"AuxCoupling_DiscB_{ci}", crad, crad, 0.055, (0.0, 0.0, cz - 0.035), MAT_DARK_STEEL, axis="SHAFT", verts=22, parent=rotor_root, bevel=0.004)
        for bi in range(6):
            ang = 2.0 * math.pi * bi / 6.0
            add_cyl(f"AuxCoupling_Bolt_{ci}_{bi}", 0.018, 0.018, 0.15, (math.cos(ang) * 0.165, math.sin(ang) * 0.165, cz), MAT_BRASS, axis="SHAFT", verts=6, parent=rotor_root, bevel=0.002)

    # ========================================================================
    # 8. PERIMETER SAFETY RAILINGS (Grounded flush on skid/plinth deck!)
    # ========================================================================
    RX = 1.18
    RZ0 = -2.84
    RZ1 = 2.84
    RLEN = RZ1 - RZ0
    RZC = (RZ0 + RZ1) * 0.5

    for s_tag, sign in (("W", -1.0), ("E", 1.0)):
        rx = sign * RX
        add_cyl(f"AuxRail_Top_{s_tag}", 0.020, 0.020, RLEN, (rx, 1.02, RZC), MAT_HAZARD_YELLOW, axis="SHAFT", verts=10, parent=rails_root, bevel=0.0)
        add_cyl(f"AuxRail_Mid_{s_tag}", 0.016, 0.016, RLEN, (rx, 0.54, RZC), MAT_SOVIET_OLIVE, axis="SHAFT", verts=10, parent=rails_root, bevel=0.0)
        add_box(f"AuxRail_Kick_{s_tag}", (0.022, 0.12, RLEN), (rx, 0.06, RZC), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.002)
        for pi in range(5):
            pz = RZ0 + pi * (RLEN / 4.0)
            add_box(f"AuxRail_Base_{s_tag}_{pi}", (0.11, 0.022, 0.11), (rx, 0.011, pz), MAT_CAST_IRON, parent=rails_root, bevel=0.002)
            add_cyl(f"AuxRail_Post_{s_tag}_{pi}", 0.020, 0.020, 1.02, (rx, 0.51, pz), MAT_DARK_STEEL, axis="Z_UP", verts=8, parent=rails_root, bevel=0.0)

    # Aft closed return railing (Z = -2.84) + Fore open inspection gate returns (leaving center 1.0m open!)
    add_cyl("AuxRail_AftTop", 0.020, 0.020, RX * 2.0, (0.0, 1.02, RZ0), MAT_HAZARD_YELLOW, axis="X_SIDE", verts=10, parent=rails_root, bevel=0.0)
    add_cyl("AuxRail_AftMid", 0.016, 0.016, RX * 2.0, (0.0, 0.54, RZ0), MAT_SOVIET_OLIVE, axis="X_SIDE", verts=10, parent=rails_root, bevel=0.0)
    add_box("AuxRail_AftKick", (RX * 2.0, 0.12, 0.022), (0.0, 0.06, RZ0), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.002)
    add_box("AuxRail_AftMidBase", (0.11, 0.022, 0.11), (0.0, 0.011, RZ0), MAT_CAST_IRON, parent=rails_root, bevel=0.002)
    add_cyl("AuxRail_AftMidPost", 0.020, 0.020, 1.02, (0.0, 0.51, RZ0), MAT_DARK_STEEL, axis="Z_UP", verts=8, parent=rails_root, bevel=0.0)

    for s_tag, sign in (("W", -1.0), ("E", 1.0)):
        ret_w = RX - 0.58
        ret_cx = sign * (0.58 + ret_w * 0.5)
        add_cyl(f"AuxRail_ForeTop_{s_tag}", 0.020, 0.020, ret_w, (ret_cx, 1.02, RZ1), MAT_HAZARD_YELLOW, axis="X_SIDE", verts=10, parent=rails_root, bevel=0.0)
        add_cyl(f"AuxRail_ForeMid_{s_tag}", 0.016, 0.016, ret_w, (ret_cx, 0.54, RZ1), MAT_SOVIET_OLIVE, axis="X_SIDE", verts=10, parent=rails_root, bevel=0.0)
        add_box(f"AuxRail_ForeKick_{s_tag}", (ret_w, 0.12, 0.022), (ret_cx, 0.06, RZ1), MAT_HAZARD_YELLOW, parent=rails_root, bevel=0.002)
        add_box(f"AuxRail_GateBase_{s_tag}", (0.11, 0.022, 0.11), (sign * 0.58, 0.011, RZ1), MAT_CAST_IRON, parent=rails_root, bevel=0.002)
        add_cyl(f"AuxRail_GatePost_{s_tag}", 0.020, 0.020, 1.02, (sign * 0.58, 0.51, RZ1), MAT_DARK_STEEL, axis="Z_UP", verts=8, parent=rails_root, bevel=0.0)

    bpy.context.view_layer.update()
    mesh_objs = [o for o in bpy.data.objects if o.type == "MESH"]
    for obj in mesh_objs:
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
                    u, v = co.y, co.z
                elif ay >= ax and ay >= az:
                    u, v = co.x, co.z
                else:
                    u, v = co.x, co.y
                loop[uv_layer].uv = (u, v)
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()

    # Batch static meshes by material slot & combine rotor sub-parts into 1 mesh under Aux_RotatingRotor
    def _join_aux_objs(objs, target_name, parent_obj):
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

    static_meshes = [o for o in list(static_root.children) + list(rails_root.children) if o.type == "MESH"]
    by_mat = {}
    for obj in static_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_aux_objs(objs, f"Aux_Static_{mname}", static_root)

    rotor_meshes = [o for o in list(rotor_root.children) if o.type == "MESH"]
    _join_aux_objs(rotor_meshes, "Aux_RotorMesh", rotor_root)

    out_path = os.path.join(OUT_DIR, out_filename)
    os.makedirs(OUT_DIR, exist_ok=True)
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
        f.read(12)
        clen, _ = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    missing_uv = 0
    missing_tan = 0
    for m in g.get("meshes", []):
        for pr in m.get("primitives", []):
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    ds_count = sum(1 for m in g.get("materials", []) if m.get("doubleSided", False))
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0, (
        f"GLB check failed for {out_filename}: uv={missing_uv} tan={missing_tan} ds={ds_count}"
    )
    print(f"[FORGE-AUX-{variant_name}] Exported {out_path} with {part_count[0]} distinct beveled CAD parts! (UV+TANGENT+single-sided OK)")


build_variant("PTN", "aux_turbine_ptn.glb")
build_variant("TGSN", "aux_turbine_tgsn.glb")
