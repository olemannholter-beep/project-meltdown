"""Blender 5.3 headless CAD generator for the 1984 Soviet EC-84 Rail Dispatch Console.

Replaces the cramped primitive kiosk + bare box console with one cohesive,
reference-driven 190+ part industrial assembly:
  - Cast-iron bolted floor plinth with anchor ears and ribbed rubber operator mat
  - Swept tubular steel crash guard rails with bolted floor shoes
  - Cantilevered trapezoidal relay cabinet with twin louvered doors, piano hinges, T-handles
  - Left side-cheek telephone wing (for TASH-1319 wall dispatch phone)
  - Right cantilevered shift-log clipboard shelf with paper stack and brass pen
  - 20.85-deg sloped control desk with rounded Bakelite wrist rest and 4 instrument bays:
      1) Slotted spaker quadrant with 7-tooth detent rack
      2) Guarded blast-door toggle bay with U-bar roll guard
      3) Yellow shroud TIFON horn well + rotary desk lamp detent bezel
      4) Stepped 36-segment turned brass brake-pipe manometer housing
  - Unified upper mimic-board hood with glare visor, lifting eyes, 4 semaphore collars,
    raised schematic mimic track bars, and twin swept gooseneck task lamps
"""

from __future__ import annotations

import json
import math
import os
import struct
from typing import Dict, List, Tuple

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_GLB = os.path.join(SCRIPT_DIR, "north_rail_dispatch_console.glb")


def g2b(gx: float, gy: float, gz: float) -> Vector:
    """Convert Godot (X=right, Y=up, Z=front) to Blender (X=right, Y=-Z, Z=up)."""
    return Vector((gx, -gz, gy))


def reset_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        bpy.data.materials.remove(mat)


def make_mat(name: str, base_color: Tuple[float, float, float, float], metallic: float, roughness: float) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = base_color
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


def apply_box_uv(mesh: bpy.types.Mesh, scale: float = 1.6) -> None:
    bm = bmesh.new()
    bm.from_mesh(mesh)
    uv_layer = bm.loops.layers.uv.verify()
    for face in bm.faces:
        n = face.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in face.loops:
            v = loop.vert.co
            if az >= ax and az >= ay:
                u, w = v.x * scale, v.y * scale
            elif ax >= ay:
                u, w = v.y * scale, v.z * scale
            else:
                u, w = v.x * scale, v.z * scale
            loop[uv_layer].uv = (u, w)
    bm.to_mesh(mesh)
    bm.free()


def finalize_obj(
    obj: bpy.types.Object,
    mat: bpy.types.Material,
    bevel_width: float = 0.0,
    bevel_segments: int = 2,
    auto_smooth: bool = True,
) -> bpy.types.Object:
    if len(obj.data.materials) == 0:
        obj.data.materials.append(mat)
    else:
        obj.data.materials[0] = mat

    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = bevel_segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)

    if auto_smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True

    tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri.min_vertices = 5
    tri.keep_custom_normals = True

    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    for mod in list(obj.modifiers):
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except RuntimeError:
            obj.modifiers.remove(mod)
    obj.select_set(False)

    apply_box_uv(obj.data)
    return obj


def add_box(
    name: str,
    gpos: Tuple[float, float, float],
    gsize: Tuple[float, float, float],
    mat: bpy.types.Material,
    grot_deg: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.004,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=g2b(*gpos))
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = (gsize[0], gsize[2], gsize[1])
    if any(abs(a) > 1e-4 for a in grot_deg):
        # Convert Godot Euler XYZ (YXZ) approx -> apply in local order cleanly
        rx, ry, rz = (math.radians(a) for a in grot_deg)
        m_godot = Euler((rx, ry, rz), "YXZ").to_matrix().to_4x4()
        c_g2b = Matrix((
            (1.0, 0.0, 0.0, 0.0),
            (0.0, 0.0, -1.0, 0.0),
            (0.0, 1.0, 0.0, 0.0),
            (0.0, 0.0, 0.0, 1.0),
        ))
        m_bl = c_g2b @ m_godot @ c_g2b.inverted()
        obj.rotation_euler = m_bl.to_euler("XYZ")
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cylinder(
    name: str,
    gpos: Tuple[float, float, float],
    radius: float,
    length: float,
    axis: str,
    mat: bpy.types.Material,
    segments: int = 32,
    grot_deg: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.002,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cylinder_add(vertices=segments, radius=radius, depth=length, location=(0.0, 0.0, 0.0))
    obj = bpy.context.active_object
    obj.name = name
    if axis == "X":
        obj.rotation_euler = (0.0, math.radians(90.0), 0.0)
    elif axis == "Z":
        obj.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)

    if any(abs(a) > 1e-4 for a in grot_deg):
        rx, ry, rz = (math.radians(a) for a in grot_deg)
        m_godot = Euler((rx, ry, rz), "YXZ").to_matrix().to_4x4()
        c_g2b = Matrix((
            (1.0, 0.0, 0.0, 0.0),
            (0.0, 0.0, -1.0, 0.0),
            (0.0, 1.0, 0.0, 0.0),
            (0.0, 0.0, 0.0, 1.0),
        ))
        obj.rotation_euler = (c_g2b @ m_godot @ c_g2b.inverted()).to_euler("XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)

    obj.location = g2b(*gpos)
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_hex_bolt(name: str, gpos: Tuple[float, float, float], axis: str, radius: float, height: float, mat: bpy.types.Material) -> bpy.types.Object:
    return add_cylinder(name, gpos, radius, height, axis=axis, mat=mat, segments=6, bevel=0.0008)


def add_tube_curve(
    name: str,
    gpoints: List[Tuple[float, float, float]],
    radius: float,
    mat: bpy.types.Material,
    bevel_res: int = 8,
    res_u: int = 16,
) -> bpy.types.Object:
    curve_data = bpy.data.curves.new(name=name + "_curve", type="CURVE")
    curve_data.dimensions = "3D"
    curve_data.resolution_u = res_u
    curve_data.bevel_depth = radius
    curve_data.bevel_resolution = bevel_res
    curve_data.use_fill_caps = True
    spline = curve_data.splines.new("NURBS")
    spline.points.add(len(gpoints) - 1)
    for idx, gp in enumerate(gpoints):
        bpt = g2b(*gp)
        spline.points[idx].co = (bpt.x, bpt.y, bpt.z, 1.0)
    spline.use_endpoint_u = True
    spline.order_u = min(4, len(gpoints))

    curve_obj = bpy.data.objects.new(name, curve_data)
    bpy.context.collection.objects.link(curve_obj)
    bpy.context.view_layer.objects.active = curve_obj
    curve_obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    mesh_obj = bpy.context.active_object
    mesh_obj.select_set(False)
    return finalize_obj(mesh_obj, mat, bevel_width=0.0)


def desk_y(gz: float) -> float:
    """Exact height of the sloped console deck at Godot Z coordinate."""
    t = (gz - (-0.10)) / 0.42
    return 1.18 - 0.16 * t


DESK_SLOPE_DEG = math.degrees(math.atan2(0.16, 0.42))  # ~20.85 deg pitched toward +Z


def add_sloped_desk_part(
    name: str,
    gx: float,
    gz: float,
    normal_offset: float,
    gsize: Tuple[float, float, float],
    mat: bpy.types.Material,
    bevel: float = 0.003,
) -> bpy.types.Object:
    slope_rad = math.radians(DESK_SLOPE_DEG)
    gy = desk_y(gz) + normal_offset * math.cos(slope_rad)
    gz_adj = gz + normal_offset * math.sin(slope_rad)
    return add_box(name, (gx, gy, gz_adj), gsize, mat, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0), bevel=bevel)


def build_console() -> int:
    reset_scene()

    # Exact material names mapped by reactor_hall_3d.gd::_resolve_pbr_slot()
    m_olive = make_mat("soviet_olive_enamel", (0.14, 0.21, 0.17, 1.0), 0.18, 0.56)
    m_dark_iron = make_mat("cast_iron_frame", (0.09, 0.10, 0.10, 1.0), 0.72, 0.52)
    m_stainless = make_mat("stainless_hardware", (0.58, 0.60, 0.62, 1.0), 0.90, 0.30)
    m_brass = make_mat("brass_fittings", (0.68, 0.52, 0.24, 1.0), 0.88, 0.32)
    m_copper = make_mat("copper_ground_bus", (0.66, 0.34, 0.20, 1.0), 0.90, 0.34)
    m_yellow = make_mat("rzm_yellow_hazard", (0.76, 0.54, 0.10, 1.0), 0.22, 0.46)
    m_bakelite = make_mat("bakelite_black", (0.06, 0.06, 0.06, 1.0), 0.08, 0.28)
    m_rubber = make_mat("rubber_mat_ribbed", (0.08, 0.08, 0.08, 1.0), 0.02, 0.88)
    m_paper = make_mat("aged_paper_log", (0.78, 0.73, 0.60, 1.0), 0.0, 0.86)
    m_plaque = make_mat("plaque_anodized", (0.08, 0.09, 0.08, 1.0), 0.35, 0.64)

    parts: List[bpy.types.Object] = []

    # 1. Cast-Iron Floor Plinth, Anchor Ears & Front Ribbed Rubber Operator Mat (Y = 0.0..0.14)
    parts.append(add_box("PlinthBase", (0.0, 0.065, -0.06), (1.62, 0.13, 0.78), m_dark_iron, bevel=0.008))
    parts.append(add_box("PlinthRecessTrim", (0.0, 0.135, -0.06), (1.56, 0.016, 0.72), m_cast := m_dark_iron, bevel=0.003))
    for sx in (-0.83, 0.83):
        for sz in (-0.38, -0.06, 0.26):
            parts.append(add_box(f"AnchorEar_{sx:.2f}_{sz:.2f}", (sx, 0.016, sz), (0.09, 0.032, 0.10), m_dark_iron, bevel=0.004))
            parts.append(add_hex_bolt(f"AnchorBolt_{sx:.2f}_{sz:.2f}", (sx + (0.015 if sx > 0 else -0.015), 0.036, sz), "Y", 0.014, 0.018, m_stainless))

    # Front rubber operator mat + aluminum edge trim strips
    parts.append(add_box("OperatorRubberMatBase", (0.0, 0.006, 0.56), (1.54, 0.012, 0.52), m_rubber, bevel=0.002))
    parts.append(add_box("RubberMatEdgeTrimL", (-0.775, 0.008, 0.56), (0.018, 0.015, 0.52), m_stainless, bevel=0.002))
    parts.append(add_box("RubberMatEdgeTrimR", (0.775, 0.008, 0.56), (0.018, 0.015, 0.52), m_stainless, bevel=0.002))
    for i in range(14):
        rz = 0.34 + i * 0.034
        parts.append(add_box(f"RubberMatRib_{i}", (0.0, 0.014, rz), (1.48, 0.006, 0.012), m_rubber, bevel=0.0015))

    # 2. Swept Tubular Steel Crash Guard Rail (front low bumper + side knee rails)
    parts.append(add_tube_curve(
        "FrontCrashRailTube",
        [
            (-0.78, 0.03, 0.31),
            (-0.78, 0.24, 0.34),
            (-0.74, 0.26, 0.42),
            (0.0, 0.26, 0.43),
            (0.74, 0.26, 0.42),
            (0.78, 0.24, 0.34),
            (0.78, 0.03, 0.31),
        ],
        radius=0.018,
        mat=m_yellow,
    ))
    for sx in (-0.78, 0.78):
        parts.append(add_cylinder(f"CrashRailShoe_{sx:.2f}", (sx, 0.018, 0.31), 0.042, 0.024, "Y", m_dark_iron, segments=24))
        for b_ang in (0, 90, 180, 270):
            ang = math.radians(b_ang)
            parts.append(add_hex_bolt(
                f"CrashShoeBolt_{sx:.2f}_{b_ang}",
                (sx + math.cos(ang) * 0.028, 0.032, 0.31 + math.sin(ang) * 0.028),
                "Y", 0.007, 0.010, m_stainless
            ))
    # Mid support gussets tying front crash bar into plinth
    for sx in (-0.42, 0.42):
        parts.append(add_tube_curve(
            f"CrashRailGusset_{sx:.2f}",
            [(sx, 0.14, 0.26), (sx, 0.22, 0.35), (sx, 0.26, 0.42)],
            radius=0.013,
            mat=m_dark_iron,
        ))

    # 3. Cantilevered Trapezoidal Relay Cabinet (Y = 0.14..0.98)
    parts.append(add_box("CabinetCoreBody", (0.0, 0.56, -0.09), (1.52, 0.84, 0.64), m_olive, bevel=0.008))
    parts.append(add_box("CabinetFrontCantileverApron", (0.0, 0.88, 0.23), (1.54, 0.20, 0.14), m_olive, grot_deg=(12.0, 0.0, 0.0), bevel=0.006))
    # Welded vertical frame pilasters & horizontal drip rail
    for sx in (-0.76, -0.02, 0.02, 0.76):
        parts.append(add_box(f"CabFrontStile_{sx:.2f}", (sx, 0.55, 0.232), (0.042, 0.82, 0.024), m_dark_iron, bevel=0.004))
    parts.append(add_box("CabDripRailTop", (0.0, 0.975, 0.245), (1.56, 0.028, 0.032), m_dark_iron, bevel=0.004))

    # Twin recessed front relay cabinet doors with piano hinges, T-handles, and louvers
    for side, cx in (("L", -0.39), ("R", 0.39)):
        parts.append(add_box(f"DoorFrame_{side}", (cx, 0.53, 0.234), (0.68, 0.72, 0.018), m_dark_iron, bevel=0.004))
        parts.append(add_box(f"DoorPanel_{side}", (cx, 0.53, 0.242), (0.63, 0.67, 0.016), m_olive, bevel=0.004))
        # Outer hinge knuckles
        hinge_x = cx - 0.32 if side == "L" else cx + 0.32
        for hy in (0.28, 0.44, 0.62, 0.78):
            parts.append(add_cylinder(f"DoorHinge_{side}_{hy:.2f}", (hinge_x, hy, 0.252), 0.010, 0.048, "Y", m_stainless, segments=16))
        # Stainless T-handle cam lock on center edge
        lock_x = cx + 0.24 if side == "L" else cx - 0.24
        parts.append(add_box(f"DoorLockEscutcheon_{side}", (lock_x, 0.54, 0.252), (0.052, 0.088, 0.014), m_dark_iron, bevel=0.003))
        parts.append(add_cylinder(f"DoorLockBoss_{side}", (lock_x, 0.54, 0.264), 0.016, 0.024, "Z", m_stainless, segments=20))
        parts.append(add_box(f"DoorTHandle_{side}", (lock_x, 0.54, 0.280), (0.082, 0.018, 0.014), m_stainless, bevel=0.003))
        # Stamped lower louver ribs (5 louvers per door)
        for li in range(5):
            ly = 0.26 + li * 0.036
            parts.append(add_box(f"DoorLouver_{side}_{li}", (cx, ly, 0.254), (0.44, 0.018, 0.016), m_dark_iron, grot_deg=(24.0, 0.0, 0.0), bevel=0.002))
        # Corner fasteners
        for dx in (-0.28, 0.28):
            for dy in (-0.30, 0.30):
                parts.append(add_hex_bolt(f"DoorScrew_{side}_{dx:.2f}_{dy:.2f}", (cx + dx, 0.53 + dy, 0.252), "Z", 0.007, 0.008, m_stainless))

    # Side cable gland plates, ground busbar & rear conduit manifold
    for side, sx in (("L", -0.768), ("R", 0.768)):
        parts.append(add_box(f"SideServicePlate_{side}", (sx, 0.52, -0.08), (0.020, 0.48, 0.44), m_dark_iron, bevel=0.004))
        for b_y in (0.32, 0.72):
            for b_z in (-0.26, 0.10):
                parts.append(add_hex_bolt(f"SidePlateBolt_{side}_{b_y:.2f}_{b_z:.2f}", (sx + (-0.012 if sx < 0 else 0.012), b_y, b_z), "X", 0.008, 0.010, m_stainless))
        parts.append(add_cylinder(f"SideGlandUpper_{side}", (sx + (-0.022 if sx < 0 else 0.022), 0.38, -0.18), 0.026, 0.036, "X", m_brass, segments=20))
        parts.append(add_cylinder(f"SideGlandLower_{side}", (sx + (-0.022 if sx < 0 else 0.022), 0.38, -0.02), 0.022, 0.036, "X", m_brass, segments=20))

    # Copper ground lug & braided strap on right lower plinth
    parts.append(add_box("GroundBusPlate", (0.77, 0.20, -0.26), (0.018, 0.08, 0.12), m_copper, bevel=0.003))
    parts.append(add_hex_bolt("GroundLugBolt1", (0.785, 0.20, -0.29), "X", 0.010, 0.016, m_brass))
    parts.append(add_hex_bolt("GroundLugBolt2", (0.785, 0.20, -0.23), "X", 0.010, 0.016, m_brass))

    # Rear armored conduit junction box & 3 cable glands (Z = -0.41)
    parts.append(add_box("RearConduitManifold", (-0.18, 0.30, -0.43), (0.56, 0.24, 0.08), m_dark_iron, bevel=0.006))
    for idx, gx in enumerate((-0.36, -0.18, 0.0)):
        parts.append(add_cylinder(f"RearConduitCollar_{idx}", (gx, 0.20, -0.44), 0.032, 0.09, "Y", m_stainless, segments=24))
        parts.append(add_cylinder(f"RearConduitNut_{idx}", (gx, 0.14, -0.44), 0.040, 0.03, "Y", m_brass, segments=6))

    # 4. Left Cheek Wing for TASH-1319 Mine Dispatch Phone (X = -0.82 .. -0.76)
    parts.append(add_box("PhoneWingGussetBracket", (-0.82, 0.96, -0.12), (0.12, 0.34, 0.28), m_dark_iron, bevel=0.005))
    parts.append(add_box("PhoneWingMountPlate", (-0.885, 1.24, -0.12), (0.024, 0.44, 0.34), m_olive, bevel=0.005))
    parts.append(add_box("PhoneWingTrimRim", (-0.898, 1.24, -0.12), (0.014, 0.40, 0.30), m_dark_iron, bevel=0.003))
    for py in (1.06, 1.42):
        for pz in (-0.25, 0.01):
            parts.append(add_hex_bolt(f"PhonePlateBolt_{py:.2f}_{pz:.2f}", (-0.905, py, pz), "X", 0.008, 0.010, m_stainless))

    # 5. Right Cantilevered Clipboard Shelf & Shift Logbook Props (X = +0.76 .. +0.98)
    parts.append(add_box("LogShelfBracketA", (0.85, 0.94, -0.06), (0.18, 0.06, 0.03), m_dark_iron, grot_deg=(0.0, 0.0, 22.0), bevel=0.003))
    parts.append(add_box("LogShelfBracketB", (0.85, 0.94, 0.14), (0.18, 0.06, 0.03), m_dark_iron, grot_deg=(0.0, 0.0, 22.0), bevel=0.003))
    parts.append(add_box("LogShelfTray", (0.89, 1.01, 0.04), (0.26, 0.022, 0.36), m_olive, bevel=0.004))
    parts.append(add_box("LogShelfLipFront", (0.89, 1.032, 0.215), (0.26, 0.026, 0.014), m_dark_iron, bevel=0.002))
    parts.append(add_box("ShiftClipboardBase", (0.89, 1.030, 0.03), (0.21, 0.012, 0.29), m_bakelite, grot_deg=(0.0, -7.0, 0.0), bevel=0.003))
    parts.append(add_box("ShiftLogPaperSheet", (0.89, 1.041, 0.04), (0.185, 0.008, 0.25), m_paper, grot_deg=(0.0, -7.0, 0.0), bevel=0.001))
    parts.append(add_box("ClipboardBrassClip", (0.88, 1.048, -0.085), (0.08, 0.016, 0.034), m_brass, grot_deg=(0.0, -7.0, 0.0), bevel=0.002))
    parts.append(add_cylinder("ShiftLogPen", (0.94, 1.050, 0.05), 0.0055, 0.14, "Z", m_brass, segments=16, grot_deg=(0.0, 14.0, 0.0)))

    # 6. Sloped Ergonomic Control Desk (Z = -0.10 .. +0.32, Y = 1.18 .. 1.02)
    # Main sloped steel chassis box
    parts.append(add_box("SlopedDeskBody", (0.0, 1.03, 0.11), (1.58, 0.14, 0.46), m_olive, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0), bevel=0.008))
    # Dark brushed-iron recessed instrument panel frame atop sloped desk
    parts.append(add_sloped_desk_part("DeskPanelFaceplate", 0.0, 0.11, 0.006, (1.46, 0.014, 0.38), m_dark_iron, bevel=0.004))
    # Raised outer desk cheeks
    for sx in (-0.77, 0.77):
        parts.append(add_box(f"DeskCheek_{sx:.2f}", (sx, 1.08, 0.10), (0.048, 0.18, 0.46), m_dark_iron, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0), bevel=0.005))
    # Rounded Bakelite front wrist rest bar along front lip (Z = +0.33, Y = 1.02)
    parts.append(add_cylinder("BakeliteWristRest", (0.0, 1.015, 0.335), 0.024, 1.56, "X", m_bakelite, segments=28, bevel=0.004))
    parts.append(add_box("WristRestRetainerBar", (0.0, 0.996, 0.322), (1.54, 0.020, 0.022), m_stainless, bevel=0.002))

    # --- Bay 1: Slotted Spaker Quadrant (X = -0.48, Z = +0.11) ---
    parts.append(add_sloped_desk_part("SpakerBasePlate", -0.48, 0.11, 0.015, (0.18, 0.014, 0.28), m_dark_iron, bevel=0.003))
    for cx_off in (-0.036, 0.036):
        parts.append(add_sloped_desk_part(f"SpakerSlotCheek_{cx_off:.3f}", -0.48 + cx_off, 0.11, 0.034, (0.024, 0.036, 0.24), m_stainless, bevel=0.003))
    # Notched brass detent teeth inside quadrant
    for ti in range(7):
        tz = 0.01 + ti * 0.032
        parts.append(add_sloped_desk_part(f"SpakerDetentTooth_{ti}", -0.48, tz, 0.028, (0.040, 0.012, 0.010), m_brass, bevel=0.0015))
    for bx in (-0.072, 0.072):
        for bz in (-0.11, 0.0, 0.11):
            parts.append(add_sloped_desk_part(f"SpakerBolt_{bx:.3f}_{bz:.2f}", -0.48 + bx, 0.11 + bz, 0.024, (0.012, 0.010, 0.012), m_stainless, bevel=0.001))

    # --- Bay 2: Guarded Blast-Door Switch Bay (X = -0.12, Z = +0.11) ---
    parts.append(add_sloped_desk_part("DoorToggleEscutcheon", -0.12, 0.11, 0.015, (0.16, 0.014, 0.20), m_dark_iron, bevel=0.003))
    parts.append(add_cylinder("DoorToggleBrassCollar", (-0.12, desk_y(0.11) + 0.026, 0.11 + 0.010), 0.026, 0.024, "Y", m_brass, segments=28, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0)))
    # Twin side roll-guard U-bars (open top & front so raycast hits the metal bat cleanly!)
    for gx in (-0.056, 0.056):
        parts.append(add_sloped_desk_part(f"DoorSwitchRollBar_{gx:.3f}", -0.12 + gx, 0.11, 0.042, (0.014, 0.052, 0.14), m_yellow, bevel=0.003))
    for bx in (-0.065, 0.065):
        for bz in (-0.08, 0.08):
            parts.append(add_sloped_desk_part(f"DoorToggleScrew_{bx:.3f}_{bz:.2f}", -0.12 + bx, 0.11 + bz, 0.024, (0.011, 0.009, 0.011), m_stainless, bevel=0.001))

    # --- Bay 3: Yellow Horn Shroud Well (X = +0.16) + Desk Lamp Rotary Switch Collar (X = +0.32) ---
    parts.append(add_sloped_desk_part("AuxBayEscutcheon", 0.24, 0.11, 0.015, (0.30, 0.014, 0.20), m_dark_iron, bevel=0.003))
    # Protective yellow shroud collar around red horn push-button (top wide open)
    parts.append(add_cylinder("HornButtonShroudOuter", (0.16, desk_y(0.11) + 0.032, 0.11 + 0.011), 0.048, 0.034, "Y", m_yellow, segments=32, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0)))
    parts.append(add_cylinder("HornButtonRecessCup", (0.16, desk_y(0.11) + 0.022, 0.11 + 0.008), 0.036, 0.014, "Y", m_dark_iron, segments=32, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0)))
    # Rotary lamp detent dial bezel & index ticks
    parts.append(add_cylinder("LampSwitchBezelBase", (0.32, desk_y(0.11) + 0.024, 0.11 + 0.009), 0.040, 0.018, "Y", m_stainless, segments=32, grot_deg=(DESK_SLOPE_DEG, 0.0, 0.0)))
    for tick_i in range(-2, 3):
        ta = math.radians(tick_i * 32.0)
        parts.append(add_sloped_desk_part(
            f"LampTick_{tick_i}",
            0.32 + math.sin(ta) * 0.048,
            0.11 - math.cos(ta) * 0.048,
            0.023,
            (0.006, 0.008, 0.014),
            m_brass,
            bevel=0.001,
        ))

    # --- Bay 4: Stepped Turned-Brass Brake-Pipe Manometer Housing (X = +0.56, Z = +0.11) ---
    parts.append(add_sloped_desk_part("ManometerBasePlate", 0.56, 0.11, 0.015, (0.22, 0.014, 0.22), m_dark_iron, bevel=0.003))
    mano_gpos = (0.56, desk_y(0.11) + 0.044, 0.11 + 0.016)
    parts.append(add_cylinder("ManometerBrassDrum", mano_gpos, 0.088, 0.056, "Y", m_brass, segments=36, grot_deg=(30.0, 0.0, 0.0)))
    # Open hollow stepped rim (16 arched perimeter blocks or stepped ring via torus) so dial face sits crisp inside
    bpy.ops.mesh.primitive_torus_add(
        major_segments=36,
        minor_segments=12,
        major_radius=0.080,
        minor_radius=0.0085,
        location=(0.0, 0.0, 0.0),
    )
    bezel_torus = bpy.context.active_object
    bezel_torus.name = "ManometerStepBezel"
    bezel_torus.rotation_euler = (math.radians(30.0), 0.0, 0.0)
    # Offset along Godot normal (0, cos 30, sin 30) * 0.028
    tilt_rad = math.radians(30.0)
    top_center = (
        mano_gpos[0],
        mano_gpos[1] + 0.028 * math.cos(tilt_rad),
        mano_gpos[2] + 0.028 * math.sin(tilt_rad),
    )
    bezel_torus.location = g2b(*top_center)
    bpy.context.view_layer.objects.active = bezel_torus
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    parts.append(finalize_obj(bezel_torus, m_dark_iron, bevel_width=0.0))
    parts.append(add_cylinder("ManometerPipeTap", (0.56, mano_gpos[1] - 0.022, mano_gpos[2] - 0.048), 0.014, 0.068, "Z", m_copper, segments=20, grot_deg=(18.0, 0.0, 0.0)))
    for ri in range(6):
        ra = math.radians(ri * 60.0)
        rx_off = math.cos(ra) * 0.080
        rz_local = -math.sin(ra) * 0.080
        sy = top_center[1] - rz_local * math.sin(tilt_rad) + 0.006 * math.cos(tilt_rad)
        sz = top_center[2] + rz_local * math.cos(tilt_rad) + 0.006 * math.sin(tilt_rad)
        parts.append(add_cylinder(
            f"ManometerBezelScrew_{ri}",
            (top_center[0] + rx_off, sy, sz),
            0.0045, 0.008, "Y", m_stainless, segments=12, grot_deg=(30.0, 0.0, 0.0)
        ))

    # 7. Unified Upper Mimic-Board Hood (Y = 1.18 .. 1.66, Z = -0.40 .. -0.06)
    parts.append(add_box("MimicHoodShell", (0.0, 1.42, -0.23), (1.56, 0.48, 0.34), m_olive, bevel=0.008))
    parts.append(add_box("MimicFaceplateRecess", (0.0, 1.38, -0.062), (1.46, 0.34, 0.018), m_dark_iron, bevel=0.004))
    # Overhanging glare visor & side hood ears
    parts.append(add_box("MimicTopGlareVisor", (0.0, 1.648, -0.02), (1.58, 0.028, 0.14), m_dark_iron, grot_deg=(10.0, 0.0, 0.0), bevel=0.004))
    for side, sx in (("L", -0.775), ("R", 0.775)):
        parts.append(add_box(f"MimicHoodCheek_{side}", (sx, 1.42, -0.18), (0.026, 0.46, 0.40), m_dark_iron, bevel=0.004))
        # Lifting lug eye atop hood
        parts.append(add_box(f"HoodLiftEyePlate_{side}", (sx * 0.90, 1.675, -0.24), (0.024, 0.056, 0.076), m_dark_iron, bevel=0.003))
        parts.append(add_cylinder(f"HoodLiftEyePin_{side}", (sx * 0.90, 1.682, -0.24), 0.012, 0.038, "X", m_stainless, segments=18))
        # Side louvers on upper hood
        for li in range(4):
            parts.append(add_box(f"HoodLouvre_{side}_{li}", (sx + (-0.014 if side == "L" else 0.014), 1.32 + li * 0.055, -0.22), (0.010, 0.016, 0.22), m_dark_iron, bevel=0.002))

    # Header nameplate backing bar on front of glare visor
    parts.append(add_box("HeaderPlaqueBacking", (0.0, 1.59, -0.036), (1.28, 0.095, 0.026), m_plaque, bevel=0.004))
    for hx in (-0.61, 0.0, 0.61):
        for hy in (1.555, 1.625):
            parts.append(add_hex_bolt(f"HeaderPlaqueRivet_{hx:.2f}_{hy:.3f}", (hx, hy, -0.020), "Z", 0.0065, 0.008, m_brass))

    # 4 Machined Semaphore Lamp Collars & Brass Escutcheons (Y = 1.40, Z = -0.055)
    for idx, lx in enumerate((-0.45, -0.15, 0.15, 0.45)):
        parts.append(add_cylinder(f"SemaphoreCollarOuter_{idx}", (lx, 1.40, -0.054), 0.052, 0.024, "Z", m_dark_iron, segments=32))
        parts.append(add_cylinder(f"SemaphoreBrassRing_{idx}", (lx, 1.40, -0.044), 0.044, 0.014, "Z", m_brass, segments=32))
        parts.append(add_box(f"SemaphoreTagPlate_{idx}", (lx, 1.33, -0.050), (0.14, 0.036, 0.010), m_plaque, bevel=0.002))

    # Brass Mimic Track Schematic Rails + Crossovers (Y = 1.255, Z = -0.052)
    parts.append(add_box("MimicTrackBaseRailA", (-0.42, 1.255, -0.051), (0.34, 0.018, 0.012), m_dark_iron, bevel=0.002))
    parts.append(add_box("MimicTrackBaseRailB", (0.0, 1.255, -0.051), (0.34, 0.018, 0.012), m_dark_iron, bevel=0.002))
    parts.append(add_box("MimicTrackBaseRailC", (0.42, 1.255, -0.051), (0.34, 0.018, 0.012), m_dark_iron, bevel=0.002))
    for rx in (-0.22, 0.22):
        parts.append(add_cylinder(f"MimicJunctionNode_{rx:.2f}", (rx, 1.255, -0.048), 0.018, 0.018, "Z", m_brass, segments=20))

    # Twin Swept Gooseneck Console Task Lamps (X = +/- 0.65, clear of header plaque)
    for side, gx in (("L", -0.65), ("R", 0.65)):
        parts.append(add_cylinder(f"LampStemFlange_{side}", (gx, 1.662, -0.14), 0.034, 0.020, "Y", m_brass, segments=24))
        parts.append(add_tube_curve(
            f"LampGooseneckTube_{side}",
            [
                (gx, 1.66, -0.14),
                (gx, 1.78, -0.10),
                (gx, 1.79, 0.06),
                (gx, 1.67, 0.16),
                (gx, 1.59, 0.17),
            ],
            radius=0.011,
            mat=m_copper,
        ))
        parts.append(add_cylinder(f"LampShadeKnuckle_{side}", (gx, 1.585, 0.17), 0.020, 0.030, "Y", m_brass, segments=20))
        parts.append(add_cylinder(f"LampShadeBell_{side}", (gx, 1.545, 0.16), 0.064, 0.068, "Y", m_olive, segments=32, grot_deg=(18.0, 0.0, 0.0)))
        parts.append(add_cylinder(f"LampShadeRim_{side}", (gx, 1.515, 0.15), 0.068, 0.010, "Y", m_stainless, segments=32, grot_deg=(18.0, 0.0, 0.0)))

    total_parts_before_merge = len(parts)

    # Group static batches cleanly by material so Godot gets crisp multi-material draw efficiency
    by_mat: Dict[str, List[bpy.types.Object]] = {}
    for obj in parts:
        mat_name = obj.data.materials[0].name if obj.data.materials else "default"
        by_mat.setdefault(mat_name, []).append(obj)

    for mat_name, objs in by_mat.items():
        if len(objs) <= 1:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        bpy.ops.object.join()
        merged = bpy.context.active_object
        merged.name = f"ConsoleBatch_{mat_name}"
        merged.select_set(False)

    os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format="GLB",
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    return total_parts_before_merge


def verify_glb_binary(path: str, min_parts: int = 180) -> Dict[str, int]:
    with open(path, "rb") as f:
        data = f.read()
    magic, version, length = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67 and version == 2 and length == len(data), "Invalid GLB header"
    json_len, json_type = struct.unpack_from("<II", data, 12)
    assert json_type == 0x4E4F534A, "Missing JSON chunk"
    gltf = json.loads(data[20:20 + json_len].decode("utf-8"))

    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            prim_count += 1
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv}"
    assert missing_tan == 0, f"missing_tan={missing_tan}"
    assert double_sided == 0, f"doubleSided={double_sided}"
    return {
        "primitives": prim_count,
        "materials": len(gltf.get("materials", [])),
        "missing_uv": missing_uv,
        "missing_tan": missing_tan,
        "doubleSided": double_sided,
        "bytes": len(data),
    }


def main() -> None:
    part_count = build_console()
    stats = verify_glb_binary(OUT_GLB)
    assert part_count >= 180, f"Expected >= 180 CAD parts, got {part_count}"
    print(f"CONSOLE_CAD_OK parts={part_count} stats={stats} path={OUT_GLB}")


if __name__ == "__main__":
    main()
