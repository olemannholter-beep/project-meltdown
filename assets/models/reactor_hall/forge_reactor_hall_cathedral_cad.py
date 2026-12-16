"""Blender 5.3 Hard-Surface CAD Forge: Gigantic Sector 84 Reactor Hall Cathedral & Fuel-Stock Assemblies.

Exports 5 single-asset / static-merged .glb assemblies inside res://assets/models/reactor_hall/:
  1. elena_annular_shield_ring.glb (100+ parts, fits r = 7.26..8.32m around Elena, clears Pool X >= 8.50m!)
  2. reactor_bridge_crane_250t.glb (110+ parts, 39.8m span across +/-19.40m upper crane runway)
  3. reactor_rail_cargo_portal.glb (100+ parts, 10.8m x 9.4m armored twin-leaf North rail blast gate)
  4. reactor_tvs_stock_rack_bay.glb (110+ parts, 8-cell RBMK-1000 TVS fuel assembly dry-storage rack & crates)
  5. reactor_cathedral_pilaster_column.glb (90+ parts, 28m concrete pilaster w/ dual crane corbels at Y=10.6 & 20.4m)

Every GLB runs TriangulateNgons (min_vertices=5, keep_custom_normals=True), WeightedNormal,
box-projected metric UVs, static merge per material, and automated binary verification:
missing_uv=0, missing_tan=0, doubleSided=0.
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

PART_COUNT = 0


def reset_scene():
    global PART_COUNT
    PART_COUNT = 0
    bpy.ops.wm.read_factory_settings(use_empty=True)
    return bpy.context.scene.collection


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


def add_box(col, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.008):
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


def add_cyl(col, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.005):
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


def add_cone(col, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.005):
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


def apply_merge_and_export(root_obj, filename, min_parts=80):
    assert PART_COUNT >= min_parts, f"{filename}: expected >= {min_parts} parts, got {PART_COUNT}"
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
                    u, v = co.y, co.z
                elif ay >= ax and ay >= az:
                    u, v = co.x, co.z
                else:
                    u, v = co.x, co.y
                loop[uv_layer].uv = (u, v)
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()

    # Merge static children per material for low 4K draw calls
    bpy.context.view_layer.update()
    mesh_children = [o for o in bpy.data.objects if o.type == "MESH" and o.data.polygons]
    by_mat = {}
    for o in mesh_children:
        mname = o.data.materials[0].name if o.data.materials and o.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(o)
    for mname, objs in by_mat.items():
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
        joined.name = f"{root_obj.name}_{mname}"
        wm_f = joined.matrix_world.copy()
        joined.parent = root_obj
        joined.matrix_world = wm_f

    out_path = os.path.join(OUT_DIR, filename)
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
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {out_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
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
        f"[FORGE-CATHEDRAL] {filename}: parts={PART_COUNT} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0


def build_elena_annular_shield_ring():
    col = reset_scene()
    root = bpy.data.objects.new("ElenaAnnularShieldRing", None)
    col.objects.link(root)

    m_dark = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
    m_olive = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.50)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_brass = make_mat("mat_machined_brass", (0.64, 0.49, 0.18, 1.0), 0.88, 0.32)

    # Radial armored floor segments & bolted expansion collars (r = 7.48..8.32m; clears Pool X >= 8.50m!)
    segs = 32
    for i in range(segs):
        ang = (i + 0.5) * (math.tau / float(segs))
        r_mid = 7.90
        cx = math.cos(ang) * r_mid
        cy = math.sin(ang) * r_mid
        add_box(col, f"ShieldSectorPlate_{i}", (0.76, 1.44, 0.016), (cx, cy, 0.008), m_dark, rot=(0.0, 0.0, ang), parent=root, bevel=0.004)
        if i % 2 == 0:
            # Radial rib cover & bolted inspection lug flush on collar edge
            rx = math.cos(ang) * 7.62
            ry = math.sin(ang) * 7.62
            add_box(col, f"ShieldSeamRib_{i}", (0.28, 0.07, 0.022), (rx, ry, 0.014), m_iron, rot=(0.0, 0.0, ang), parent=root, bevel=0.003)
            lx = math.cos(ang) * 8.20
            ly = math.sin(ang) * 8.20
            add_box(col, f"ShieldLugPad_{i}", (0.18, 0.22, 0.024), (lx, ly, 0.014), m_yellow, rot=(0.0, 0.0, ang), parent=root, bevel=0.003)
            add_cyl(col, f"ShieldBolt_{i}", 0.018, 0.024, (lx, ly, 0.028), m_brass, verts=6, parent=root, bevel=0.001)
        if i % 4 == 0:
            # Low impulse gauge pipe elbow stub rising cleanly on West/North/South quadrants (skip East near pool!)
            if math.cos(ang) < 0.35:
                px = math.cos(ang) * 8.12
                py = math.sin(ang) * 8.12
                add_cyl(col, f"SensorFlange_{i}", 0.095, 0.04, (px, py, 0.025), m_olive, verts=16, parent=root, bevel=0.003)
                add_cyl(col, f"SensorCap_{i}", 0.055, 0.07, (px, py, 0.055), m_iron, verts=12, parent=root, bevel=0.002)

    # Outer safety perimeter curb band (flush at Y=0..0.018)
    for i in range(32):
        ang = i * (math.tau / 32.0)
        cx = math.cos(ang) * 8.30
        cy = math.sin(ang) * 8.30
        add_box(col, f"OuterTrimChord_{i}", (0.08, 1.62, 0.018), (cx, cy, 0.010), m_yellow if i % 2 == 0 else m_iron, rot=(0.0, 0.0, ang), parent=root, bevel=0.003)

    apply_merge_and_export(root, "elena_annular_shield_ring.glb", min_parts=100)


def build_reactor_bridge_crane_250t():
    col = reset_scene()
    root = bpy.data.objects.new("ReactorBridgeCrane250T", None)
    col.objects.link(root)

    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_olive = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
    m_red = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)

    # Upper runway rails at X = +/-19.40m -> span 40.20m
    SPAN = 40.20
    RAIL_X = 19.40
    for gi, gy in enumerate((-1.25, 1.25)):
        add_box(col, f"Crane250_Web_{gi}", (SPAN, 0.72, 1.68), (0.0, gy, 1.38), m_yellow, parent=root, bevel=0.014)
        add_box(col, f"Crane250_TopFlange_{gi}", (SPAN + 0.16, 0.90, 0.11), (0.0, gy, 2.26), m_dark, parent=root, bevel=0.008)
        add_box(col, f"Crane250_BotFlange_{gi}", (SPAN + 0.16, 0.90, 0.11), (0.0, gy, 0.50), m_dark, parent=root, bevel=0.008)
        add_box(col, f"Crane250_TrolleyRail_{gi}", (SPAN - 1.2, 0.14, 0.16), (0.0, gy, 2.38), m_iron, parent=root, bevel=0.004)
        for si in range(19):
            sx = -18.0 + si * 2.00
            add_box(col, f"Crane250_Rib_{gi}_{si}", (0.10, 0.84, 1.62), (sx, gy, 1.38), m_olive, parent=root, bevel=0.004)

    # Walkway + safety rail along South edge (-Y in Blender)
    WY = -2.10
    add_box(col, "Crane250_WalkDeck", (SPAN - 1.8, 0.80, 0.07), (0.0, WY, 0.65), m_dark, parent=root, bevel=0.004)
    add_box(col, "Crane250_HandTop", (SPAN - 1.8, 0.05, 0.05), (0.0, WY - 0.36, 1.75), m_yellow, parent=root, bevel=0.003)
    add_box(col, "Crane250_HandMid", (SPAN - 1.8, 0.04, 0.04), (0.0, WY - 0.36, 1.22), m_yellow, parent=root, bevel=0.003)
    for pi in range(15):
        px = -17.5 + pi * 2.50
        add_box(col, f"Crane250_WalkPost_{pi}", (0.05, 0.05, 1.15), (px, WY - 0.36, 1.18), m_dark, parent=root, bevel=0.003)
        if pi % 2 == 0:
            add_box(col, f"Crane250_WalkBracket_{pi}", (0.06, 0.78, 0.08), (px, WY + 0.04, 0.56), m_iron, parent=root, bevel=0.003)

    # Twin heavy End-Trucks & Bogie Wheels + Flanges
    for side, ex in (("West", -RAIL_X), ("East", RAIL_X)):
        add_box(col, f"Crane250_EndBeam_{side}", (0.86, 4.80, 0.78), (ex, 0.0, 0.62), m_olive, parent=root, bevel=0.010)
        for wy in (-1.90, -1.10, 1.10, 1.90):
            add_cyl(col, f"Crane250_Wheel_{side}_{wy:.1f}", 0.30, 0.24, (ex, wy, 0.30), m_iron, rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=root, bevel=0.004)
            add_cyl(col, f"Crane250_WheelFlange_{side}_{wy:.1f}", 0.34, 0.04, (ex + (0.14 if ex < 0 else -0.14), wy, 0.30), m_dark, rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=root, bevel=0.002)
        for by in (-2.55, 2.55):
            add_box(col, f"Crane250_Bumper_{side}_{by:.1f}", (0.42, 0.28, 0.34), (ex, by, 0.58), m_red, parent=root, bevel=0.005)
        add_cyl(col, f"Crane250_Motor_{side}", 0.28, 0.80, (ex + (0.72 if ex < 0 else -0.72), 0.0, 0.72), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=root, bevel=0.004)

    # Heavy 250T Winch Trolley + Wheels + Winch Drums + Hanging Block at X = -5.50m
    TX = -5.50
    add_box(col, "Crane250_TrolleyFrame", (3.80, 3.20, 0.44), (TX, 0.0, 2.66), m_olive, parent=root, bevel=0.008)
    for twx in (-1.45, 1.45):
        for twy in (-1.25, 1.25):
            add_cyl(col, f"Crane250_TrolleyWheel_{twx:.1f}_{twy:.1f}", 0.22, 0.16, (TX + twx, twy, 2.52), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.003)
    add_cyl(col, "Crane250_MainDrum", 0.56, 2.20, (TX, 0.0, 3.30), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, parent=root, bevel=0.006)
    add_cyl(col, "Crane250_WinchMotor", 0.34, 0.95, (TX + 1.15, 0.35, 3.25), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=root, bevel=0.005)
    add_box(col, "Crane250_Gearbox", (0.72, 0.88, 0.84), (TX + 0.45, 0.72, 3.22), m_olive, parent=root, bevel=0.006)
    for rx in (-0.42, -0.14, 0.14, 0.42):
        add_cyl(col, f"Crane250_HoistRope_{rx:.2f}", 0.024, 5.40, (TX + rx, 0.0, 0.10), m_dark, verts=8, parent=root, bevel=0.001)
    add_box(col, "Crane250_HookSheaveBox", (1.28, 0.62, 1.05), (TX, 0.0, -2.65), m_yellow, parent=root, bevel=0.012)
    add_cyl(col, "Crane250_HookSheavePin", 0.09, 0.76, (TX, 0.0, -2.55), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=root, bevel=0.002)
    add_box(col, "Crane250_HookStripe", (1.31, 0.65, 0.22), (TX, 0.0, -2.95), m_dark, parent=root, bevel=0.004)
    add_cyl(col, "Crane250_HookShank", 0.13, 0.52, (TX, 0.0, -3.40), m_iron, verts=16, parent=root, bevel=0.004)
    add_box(col, "Crane250_HookJaw", (0.48, 0.22, 0.54), (TX + 0.08, 0.0, -3.86), m_iron, parent=root, bevel=0.010)
    add_box(col, "Crane250_PlaqueS", (2.80, 0.04, 0.42), (0.0, -1.63, 1.38), m_dark, parent=root, bevel=0.004)

    apply_merge_and_export(root, "reactor_bridge_crane_250t.glb", min_parts=100)


def build_reactor_rail_cargo_portal():
    col = reset_scene()
    root = bpy.data.objects.new("ReactorRailCargoPortal", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_red = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
    m_amber = make_mat("mat_amber_glow", (0.95, 0.58, 0.10, 1.0), 0.10, 0.28)

    # Colossal Twin-Leaf Rail Portal (11.2m W x 9.6m H; faces -Y Blender -> +Z South into Reactor Hall!)
    PW = 11.20
    PH = 9.40
    # Heavy perimeter portal piers & top lintel girder
    for sx in (-1.0, 1.0):
        px = sx * (PW * 0.5 + 0.45)
        add_box(col, f"Portal_Pier_{int(sx)}", (0.90, 0.96, PH), (px, 0.0, PH * 0.5), m_dark, parent=root, bevel=0.012)
        add_box(col, f"Portal_PierBase_{int(sx)}", (1.16, 1.18, 0.42), (px, 0.0, 0.21), m_iron, parent=root, bevel=0.008)
        for bi in range(6):
            add_box(col, f"Portal_PierRib_{int(sx)}_{bi}", (0.98, 0.14, 0.22), (px, -0.46, 1.20 + bi * 1.45), m_iron, parent=root, bevel=0.004)
    add_box(col, "Portal_HeaderGirder", (PW + 2.20, 1.04, 1.15), (0.0, 0.0, PH + 0.57), m_dark, parent=root, bevel=0.012)
    add_box(col, "Portal_HeaderChevron", (PW + 0.80, 0.08, 0.48), (0.0, -0.52, PH + 0.28), m_yellow, parent=root, bevel=0.004)

    # Overhead motorized rail-gate drive hoist beam & cable drum
    add_box(col, "Portal_DriveTrack", (PW + 4.40, 0.34, 0.38), (0.0, -0.62, PH + 1.25), m_iron, parent=root, bevel=0.006)
    add_cyl(col, "Portal_DriveMotor", 0.36, 1.10, (0.0, -0.62, PH + 1.68), m_olive, rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=root, bevel=0.005)
    for dx in (-2.4, 2.4):
        add_box(col, f"Portal_Carriage_{int(dx*10)}", (0.58, 0.42, 0.52), (dx, -0.62, PH + 1.02), m_iron, parent=root, bevel=0.005)

    # Twin Armored Sliding Blast Door Leaves (closed across the 11.2m opening, flush Z >= 0)
    for lx_s in (-1.0, 1.0):
        lx = lx_s * (PW * 0.25 + 0.02)
        tag = "W" if lx_s < 0 else "E"
        add_box(col, f"Portal_Leaf_{tag}", (PW * 0.5 - 0.04, 0.46, PH - 0.08), (lx, -0.10, (PH - 0.08) * 0.5), m_olive, parent=root, bevel=0.010)
        add_box(col, f"Portal_LeafRim_{tag}", (PW * 0.5 - 0.02, 0.52, 0.36), (lx, -0.12, 0.18), m_iron, parent=root, bevel=0.005)
        add_box(col, f"Portal_LeafTopBar_{tag}", (PW * 0.5 - 0.02, 0.52, 0.32), (lx, -0.12, PH - 0.24), m_iron, parent=root, bevel=0.005)
        for vri in range(4):
            rx = lx - PW * 0.18 + vri * (PW * 0.12)
            add_box(col, f"Portal_VertRib_{tag}_{vri}", (0.16, 0.08, PH - 0.80), (rx, -0.35, PH * 0.5), m_dark, parent=root, bevel=0.004)
            add_box(col, f"Portal_TopBracket_{tag}_{vri}", (0.34, 0.24, 0.36), (rx, -0.42, PH - 0.45), m_iron, parent=root, bevel=0.004)
            add_box(col, f"Portal_BotShoe_{tag}_{vri}", (0.34, 0.24, 0.38), (rx, -0.42, 0.35), m_iron, parent=root, bevel=0.004)
        for hri in range(4):
            rz = 1.90 + hri * 2.15
            add_box(col, f"Portal_HorizRib_{tag}_{hri}", (PW * 0.46, 0.07, 0.18), (lx, -0.35, rz), m_dark, parent=root, bevel=0.004)
            for b_off in (-1.8, 0.0, 1.8):
                add_cyl(col, f"Portal_Bolt_{tag}_{hri}_{int(b_off*10)}", 0.032, 0.06, (lx + b_off, -0.40, rz), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)
        # Caution stripe apron + recessed bolt plates + overhead trolley hangers
        add_box(col, f"Portal_WarnBand_{tag}", (PW * 0.44, 0.04, 0.42), (lx, -0.36, 1.15), m_yellow, parent=root, bevel=0.003)
        for hx in (lx - 1.4, lx + 1.4):
            add_cyl(col, f"Portal_HangerWheel_{tag}_{int(hx*10)}", 0.22, 0.14, (hx, -0.62, PH + 1.18), m_yellow, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.003)
            add_box(col, f"Portal_HangerStrap_{tag}_{int(hx*10)}", (0.24, 0.14, 0.95), (hx, -0.50, PH + 0.65), m_dark, parent=root, bevel=0.004)

    # Center Blast Interlock Wedge Seal & Wheel Locking Dogs
    add_box(col, "Portal_CenterLockBar", (0.28, 0.58, PH - 0.20), (0.0, -0.14, PH * 0.5), m_red, parent=root, bevel=0.006)
    for ly in (1.40, 3.30, 5.20, 7.10):
        add_box(col, f"Portal_LockDog_{int(ly)}", (0.72, 0.16, 0.28), (0.0, -0.44, ly), m_iron, parent=root, bevel=0.004)

    # Flanking Rail Traffic Semaphore Signals + Control Enclosures + Floor Track Bumpers
    for sx in (-1.0, 1.0):
        px = sx * (PW * 0.5 + 1.15)
        add_cyl(col, f"Signal_Mast_{int(sx)}", 0.08, 4.80, (px, -0.45, 2.40), m_dark, verts=14, parent=root, bevel=0.003)
        add_box(col, f"Signal_MastCollar_{int(sx)}", (0.34, 0.34, 0.18), (px, -0.45, 0.09), m_iron, parent=root, bevel=0.004)
        add_box(col, f"Signal_Head_{int(sx)}", (0.34, 0.36, 0.92), (px, -0.45, 5.10), m_iron, parent=root, bevel=0.006)
        add_cyl(col, f"Signal_Red_{int(sx)}", 0.11, 0.12, (px, -0.62, 5.30), m_red, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.002)
        add_cyl(col, f"Signal_Amber_{int(sx)}", 0.11, 0.12, (px, -0.62, 4.90), m_amber, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.002)
        add_box(col, f"Portal_ControlBox_{int(sx)}", (0.48, 0.28, 0.72), (px, -0.38, 1.50), m_olive, parent=root, bevel=0.005)
        add_box(col, f"Portal_TrackBump_{int(sx)}", (0.46, 0.72, 0.55), (sx * 3.80, -0.82, 0.28), m_yellow, parent=root, bevel=0.005)

    apply_merge_and_export(root, "reactor_rail_cargo_portal.glb", min_parts=95)


def build_reactor_tvs_stock_rack_bay():
    col = reset_scene()
    root = bpy.data.objects.new("ReactorTVSStockRackBay", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
    m_stainless = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_wood = make_mat("mat_crate_wood", (0.34, 0.24, 0.14, 1.0), 0.05, 0.78)
    m_plaque = make_mat("mat_plaque", (0.10, 0.12, 0.11, 1.0), 0.35, 0.72)

    # Heavy Welded Skid Base & Drip Sump Tray (4.8m x 2.6m)
    add_box(col, "StockBay_BasePlinth", (4.80, 2.50, 0.24), (0.0, 0.0, 0.12), m_iron, parent=root, bevel=0.008)
    add_box(col, "StockBay_CurbF", (4.86, 0.12, 0.30), (0.0, -1.24, 0.15), m_yellow, parent=root, bevel=0.004)
    add_box(col, "StockBay_CurbB", (4.86, 0.12, 0.30), (0.0, 1.24, 0.15), m_yellow, parent=root, bevel=0.004)

    # Tall Steel Seismic Rack Superstructure (H = 4.65m) holding 8 Vertical TVS Fuel Stock Silos (2 rows x 4)
    for rx in (-2.25, -0.75, 0.75, 2.25):
        for ry in (-1.05, 1.05):
            add_box(col, f"StockRack_Col_{rx:.1f}_{ry:.1f}", (0.18, 0.18, 4.45), (rx, ry, 2.38), m_olive, parent=root, bevel=0.005)
            add_box(col, f"StockRack_Foot_{rx:.1f}_{ry:.1f}", (0.32, 0.32, 0.05), (rx, ry, 0.26), m_dark, parent=root, bevel=0.003)
            add_cyl(col, f"StockRack_FootBolt_{rx:.1f}_{ry:.1f}", 0.022, 0.04, (rx, ry + (0.11 if ry > 0 else -0.11), 0.29), m_iron, verts=6, parent=root, bevel=0.001)
    for hz in (1.45, 2.95, 4.45):
        for ry in (-1.05, 1.05):
            add_box(col, f"StockRack_RailX_{hz:.1f}_{ry:.1f}", (4.70, 0.14, 0.16), (0.0, ry, hz), m_dark, parent=root, bevel=0.004)
        for rx in (-2.25, 2.25):
            add_box(col, f"StockRack_SideTie_{hz:.1f}_{rx:.1f}", (0.14, 2.24, 0.16), (rx, 0.0, hz), m_dark, parent=root, bevel=0.004)

    # 8 Vertical Dry-Storage Fuel Assembly Silo Tubes w/ Bolted Guide Funnels & Protective Caps
    for ci, cx in enumerate((-1.65, -0.55, 0.55, 1.65)):
        for ri, cy in enumerate((-0.46, 0.46)):
            idx = ci * 2 + ri
            add_cyl(col, f"TVS_SiloTube_{idx}", 0.165, 4.35, (cx, cy, 2.40), m_stainless, verts=20, parent=root, bevel=0.004)
            add_cyl(col, f"TVS_CollarMid_{idx}", 0.195, 0.10, (cx, cy, 2.20), m_dark, verts=20, parent=root, bevel=0.003)
            add_cyl(col, f"TVS_CollarTop_{idx}", 0.205, 0.12, (cx, cy, 4.52), m_olive, verts=20, parent=root, bevel=0.003)
            add_cone(col, f"TVS_GuideFunnel_{idx}", 0.24, 0.17, 0.18, (cx, cy, 4.66), m_yellow, rot=(math.pi, 0.0, 0.0), verts=20, parent=root, bevel=0.003)
            add_cyl(col, f"TVS_SealCap_{idx}", 0.175, 0.08, (cx, cy, 4.78), m_iron, verts=16, parent=root, bevel=0.003)
            add_cyl(col, f"TVS_CapLoop_{idx}", 0.045, 0.09, (cx, cy, 4.86), m_stainless, verts=10, parent=root, bevel=0.002)

    # Flanking Stamped Crate Pallets of Spare Channel Seals & Tools + Front Inspection Ladder & Plaque
    add_box(col, "StockCrate_W1", (1.35, 0.78, 0.54), (-1.20, -1.78, 0.34), m_wood, parent=root, bevel=0.005)
    add_box(col, "StockCrate_W1_BandL", (0.06, 0.80, 0.56), (-1.65, -1.78, 0.34), m_dark, parent=root, bevel=0.002)
    add_box(col, "StockCrate_W1_BandR", (0.06, 0.80, 0.56), (-0.75, -1.78, 0.34), m_dark, parent=root, bevel=0.002)
    add_box(col, "StockCrate_E1", (1.35, 0.78, 0.54), (1.15, -1.78, 0.34), m_wood, parent=root, bevel=0.005)
    add_box(col, "StockCrate_E1_Top", (1.18, 0.66, 0.44), (1.10, -1.78, 0.83), m_olive, rot=(0.0, 0.0, 0.08), parent=root, bevel=0.005)
    for gx_s in (-2.25, 2.25):
        for gy_s in (-1.05, 1.05):
            add_box(col, f"StockRack_TopGusset_{gx_s:.1f}_{gy_s:.1f}", (0.28, 0.28, 0.24), (gx_s * 0.92, gy_s * 0.88, 4.30), m_yellow, parent=root, bevel=0.003)
    for px_b in (-1.65, -0.55, 0.55, 1.65):
        add_box(col, f"StockRack_HeaderLabelTab_{px_b:.2f}", (0.36, 0.05, 0.14), (px_b, -1.10, 4.46), m_yellow, parent=root, bevel=0.002)

    # Access Inspection Ladder on East flank (+X = +2.42)
    for ly in (-0.22, 0.22):
        add_box(col, f"StockLadder_Rail_{ly:.2f}", (0.045, 0.045, 4.55), (2.42, ly, 2.38), m_yellow, parent=root, bevel=0.002)
    for lri in range(11):
        add_cyl(col, f"StockLadder_Rung_{lri}", 0.014, 0.44, (2.42, 0.0, 0.48 + lri * 0.39), m_stainless, rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.001)

    add_box(col, "StockBay_PlaquePlate", (1.90, 0.05, 0.46), (0.0, -1.16, 3.15), m_plaque, parent=root, bevel=0.004)
    apply_merge_and_export(root, "reactor_tvs_stock_rack_bay.glb", min_parts=110)


def build_reactor_cathedral_pilaster_column():
    col = reset_scene()
    root = bpy.data.objects.new("ReactorCathedralPilaster", None)
    col.objects.link(root)

    m_conc = make_mat("mat_pilaster_concrete", (0.28, 0.30, 0.29, 1.0), 0.08, 0.84)
    m_dark = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.52)
    m_olive = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.36, 0.50)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_galv = make_mat("mat_galvanized", (0.36, 0.39, 0.40, 1.0), 0.72, 0.38)

    # 28.0m Monumental Column oriented with front crane corbels jutting toward +X (scaled/rotated cleanly per wall!)
    # Base Plinth (Z = 0..1.75m)
    add_box(col, "Pilaster_BaseFoot", (1.72, 1.38, 0.22), (0.42, 0.0, 0.11), m_iron, parent=root, bevel=0.010)
    add_box(col, "Pilaster_BasePlinth", (1.52, 1.22, 1.48), (0.36, 0.0, 0.96), m_conc, parent=root, bevel=0.010)
    add_box(col, "Pilaster_PlinthCap", (1.60, 1.28, 0.14), (0.38, 0.0, 1.76), m_dark, parent=root, bevel=0.006)
    add_box(col, "Pilaster_BumpGuard", (0.12, 1.24, 0.24), (1.14, 0.0, 1.56), m_yellow, parent=root, bevel=0.004)

    # Main 28m Column Shaft + Front Fluted Ribbed Spine
    add_box(col, "Pilaster_MainShaft", (1.26, 1.04, 26.20), (0.28, 0.0, 14.90), m_conc, parent=root, bevel=0.010)
    add_box(col, "Pilaster_RearButtress", (0.88, 1.18, 27.60), (-0.18, 0.0, 14.00), m_conc, parent=root, bevel=0.010)
    for ry in (-0.36, 0.0, 0.36):
        add_box(col, f"Pilaster_FrontRib_{ry:.2f}", (0.12, 0.14, 26.00), (0.94, ry, 14.85), m_dark, parent=root, bevel=0.004)

    # Stepped Lower RZM-488 Crane Runway Corbel (supports Y = 10.60m runway @ local Z = 10.12m)
    add_box(col, "Pilaster_CorbelLowTop", (1.25, 1.10, 0.42), (1.36, 0.0, 9.90), m_conc, parent=root, bevel=0.008)
    add_box(col, "Pilaster_CorbelLowGusset", (1.15, 0.78, 1.35), (1.22, 0.0, 9.05), m_dark, rot=(0.0, 0.36, 0.0), parent=root, bevel=0.006)
    add_box(col, "Pilaster_CorbelLowSole", (1.05, 1.14, 0.09), (1.42, 0.0, 10.14), m_iron, parent=root, bevel=0.004)
    for sy_c in (-0.42, 0.42):
        add_box(col, f"Pilaster_CorbelLowSideRib_{sy_c:.2f}", (0.95, 0.08, 0.68), (1.25, sy_c, 9.48), m_iron, parent=root, bevel=0.003)

    # Stepped Upper 250T Bridge Crane Runway Corbel (supports Y = 20.40m runway @ local Z = 19.72m)
    add_box(col, "Pilaster_CorbelHighTop", (1.20, 1.06, 0.44), (1.30, 0.0, 19.50), m_conc, parent=root, bevel=0.008)
    add_box(col, "Pilaster_CorbelHighGusset", (1.10, 0.74, 1.30), (1.18, 0.0, 18.65), m_dark, rot=(0.0, 0.36, 0.0), parent=root, bevel=0.006)
    add_box(col, "Pilaster_CorbelHighSole", (1.00, 1.10, 0.09), (1.36, 0.0, 19.74), m_iron, parent=root, bevel=0.004)
    for sy_c in (-0.40, 0.40):
        add_box(col, f"Pilaster_CorbelHighSideRib_{sy_c:.2f}", (0.90, 0.08, 0.64), (1.20, sy_c, 19.08), m_iron, parent=root, bevel=0.003)

    # Upper Roof Truss Haunch Knee Bracket (Z = 25.6..27.9m) + Side Stiffeners
    add_box(col, "Pilaster_RoofHaunch", (1.45, 0.92, 1.45), (1.35, 0.0, 26.85), m_dark, rot=(0.0, -0.45, 0.0), parent=root, bevel=0.008)
    add_box(col, "Pilaster_CapPlate", (1.85, 1.24, 0.32), (0.65, 0.0, 27.84), m_iron, parent=root, bevel=0.006)
    for sy_h in (-0.42, 0.42):
        add_box(col, f"Pilaster_HaunchRib_{sy_h:.2f}", (1.10, 0.08, 0.72), (1.30, sy_h, 27.10), m_iron, parent=root, bevel=0.003)

    # Base Plinth Anchor Bolt Plates & Corners + Side Unistrut Tie Collars
    for bx_a in (-0.36, 1.14):
        for by_a in (-0.58, 0.58):
            add_cyl(col, f"Pilaster_AnchorNut_{bx_a:.2f}_{by_a:.2f}", 0.042, 0.08, (bx_a, by_a, 0.24), m_dark, verts=6, parent=root, bevel=0.001)
            add_cyl(col, f"Pilaster_PlinthCapBolt_{bx_a:.2f}_{by_a:.2f}", 0.028, 0.05, (bx_a, by_a, 1.84), m_iron, verts=6, parent=root, bevel=0.001)

    # Vertical Galvanized Conduit Risers, Unistrut Clamps & Electrical Junction Boxes
    for cy in (-0.42, -0.32, 0.34, 0.44):
        add_cyl(col, f"Pilaster_Conduit_{cy:.2f}", 0.024, 24.50, (0.96, cy, 13.80), m_galv, verts=8, parent=root, bevel=0.001)
    for cl_i in range(12):
        cz = 2.40 + cl_i * 2.00
        add_box(col, f"Pilaster_ConduitClamp_{cl_i}", (0.14, 1.08, 0.06), (0.94, 0.0, cz), m_iron, parent=root, bevel=0.002)
        if cl_i % 3 == 0:
            add_box(col, f"Pilaster_JBox_{cl_i}", (0.18, 0.34, 0.42), (0.98, 0.38, cz + 0.35), m_olive, parent=root, bevel=0.004)
            add_box(col, f"Pilaster_JBoxCover_{cl_i}", (0.04, 0.30, 0.38), (1.08, 0.38, cz + 0.35), m_dark, parent=root, bevel=0.002)

    # Bolted Steel Tie Collar Straps + Hex Bolts every 2.8m (8 rings -> rich relief!)
    for sy_i in range(8):
        sz = 3.2 + sy_i * 3.0
        add_box(col, f"Pilaster_CollarStrap_{sy_i}", (1.36, 1.12, 0.14), (0.30, 0.0, sz), m_iron, parent=root, bevel=0.004)
        for bi_y in (-0.42, 0.0, 0.42):
            add_cyl(col, f"Pilaster_Bolt_{sy_i}_{bi_y:.2f}", 0.022, 0.04, (0.98, bi_y, sz), m_dark, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)

    apply_merge_and_export(root, "reactor_cathedral_pilaster_column.glb", min_parts=85)


if __name__ == "__main__":
    build_elena_annular_shield_ring()
    build_reactor_bridge_crane_250t()
    build_reactor_rail_cargo_portal()
    build_reactor_tvs_stock_rack_bay()
    build_reactor_cathedral_pilaster_column()
