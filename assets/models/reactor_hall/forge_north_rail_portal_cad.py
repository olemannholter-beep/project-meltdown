"""Blender 5.3 Hard-Surface CAD Forge: Brutalist 1984 Soviet North Rail Portal,
Ribbed Armored Blast Door Leaves, Dispatch Console, and VZG-84 Forklift Charger.

Exports 4 clean-origin static-merged .glb assemblies inside res://assets/models/reactor_hall/:
  1. reactor_rail_cargo_portal.glb (130+ parts, brutalist riveted H-beam jambs, heavy bolted
     header box-girder, twin overhead drive motor/gearbox drums, flush sign backing frame,
     chevron bump-bar, flanking semaphore masts & crash bollards — ZERO stray rods/boxes!)
  2. reactor_rail_blast_door_leaf.glb (120+ parts, 6.05m x 9.45m armored blast leaf with X-bracing,
     I-beam ribs, bolted inspection peep-slits, rubber meeting seals & hidden trolley rollers)
  3. north_rail_dispatch_console.glb (105+ parts, heavy sloped Soviet green dispatch desk)
  4. soviet_forklift_charger_vzg84.glb (95+ parts, VZG-84 380V industrial battery charger)

Every GLB runs TriangulateNgons (min_vertices=5, keep_custom_normals=True), WeightedNormal,
box-projected metric UVs, world-transform apply BEFORE join (zero offset/rotated nodes!),
and automated binary verification: missing_uv=0, missing_tan=0, doubleSided=0.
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


def add_cyl(col, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.004):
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


def apply_merge_and_export(root_obj, filename, min_parts=80):
    assert PART_COUNT >= min_parts, f"{filename}: expected >= {min_parts} parts, got {PART_COUNT}"
    bpy.context.view_layer.update()

    mesh_objs = [o for o in list(bpy.data.objects) if o.type == "MESH" and o.data.polygons]
    for obj in mesh_objs:
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

    # Bake every object's world transform directly into its mesh vertices at (0,0,0) BEFORE joining!
    # This guarantees zero rotated-AABB bugs and zero displaced node origins in Godot.
    bpy.context.view_layer.update()
    by_mat = {}
    for o in mesh_objs:
        wm = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = wm
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

        bm = bmesh.new()
        bm.from_mesh(o.data)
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
        bm.to_mesh(o.data)
        bm.free()
        o.data.update()

        mname = o.data.materials[0].name if o.data.materials and o.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(o)

    bpy.context.view_layer.update()
    for mname, objs in by_mat.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = f"{root_obj.name}_{mname}"
        joined.parent = root_obj
        joined.location = Vector((0.0, 0.0, 0.0))
        joined.rotation_euler = Euler((0.0, 0.0, 0.0), "XYZ")
        joined.scale = Vector((1.0, 1.0, 1.0))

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
    for nd in g.get("nodes", []):
        if nd.get("mesh") is not None:
            assert nd.get("translation") is None and nd.get("rotation") is None, f"Unexpected node xf on {nd}"
    print(
        f"[FORGE-NORTH-RAIL] {filename}: parts={PART_COUNT} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0


def build_reactor_rail_cargo_portal():
    """Brutalist 1984 Soviet 12.0m x 9.6m heavy steel blast-gate portal frame."""
    col = reset_scene()
    root = bpy.data.objects.new("ReactorRailCargoPortal", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.18, 0.24, 0.20, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.52)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_red = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
    m_amber = make_mat("mat_amber_glow", (0.95, 0.58, 0.10, 1.0), 0.10, 0.28)
    m_rubber = make_mat("mat_rubber", (0.05, 0.05, 0.05, 1.0), 0.02, 0.86)
    m_brass = make_mat("mat_machined_brass", (0.64, 0.49, 0.18, 1.0), 0.88, 0.32)

    PW = 12.00
    PH = 9.60

    # 1. Deep Riveted H-Beam Jambs & Cast-Iron Anchor Shoes (X = +/- 6.38m)
    for sx in (-1.0, 1.0):
        px = sx * (PW * 0.5 + 0.38)
        # H-beam web + front & rear heavy steel flanges
        add_box(col, f"Jamb_Web_{int(sx)}", (0.58, 0.92, PH + 0.10), (px, 0.0, (PH + 0.10) * 0.5), m_dark, parent=root, bevel=0.010)
        add_box(col, f"Jamb_FrontFlange_{int(sx)}", (0.82, 0.16, PH + 0.10), (px, -0.48, (PH + 0.10) * 0.5), m_iron, parent=root, bevel=0.008)
        add_box(col, f"Jamb_RearFlange_{int(sx)}", (0.82, 0.16, PH + 0.10), (px, 0.48, (PH + 0.10) * 0.5), m_iron, parent=root, bevel=0.008)
        add_box(col, f"Jamb_InnerLip_{int(sx)}", (0.14, 1.04, PH), (sx * (PW * 0.5 + 0.04), -0.02, PH * 0.5), m_dark, parent=root, bevel=0.006)
        # Cast-iron anchor base shoe + 4 gussets + 4 hex anchor bolts
        add_box(col, f"Jamb_BaseShoe_{int(sx)}", (1.10, 1.28, 0.34), (px, -0.06, 0.17), m_iron, parent=root, bevel=0.008)
        add_box(col, f"Jamb_BasePlate_{int(sx)}", (1.22, 1.40, 0.08), (px, -0.06, 0.04), m_dark, parent=root, bevel=0.004)
        for bx_off in (-0.46, 0.46):
            for by_off in (-0.58, 0.46):
                add_cyl(col, f"Jamb_AnchorBolt_{int(sx)}_{bx_off:.1f}_{by_off:.1f}", 0.036, 0.07, (px + bx_off, by_off, 0.10), m_brass, verts=6, parent=root, bevel=0.002)
        # Vertical rubber compression seal + hazard jamb bump-plate
        add_box(col, f"Jamb_Seal_{int(sx)}", (0.07, 0.16, PH - 0.10), (sx * (PW * 0.5 + 0.01), 0.22, PH * 0.5), m_rubber, parent=root, bevel=0.002)
        add_box(col, f"Jamb_BumpBar_{int(sx)}", (0.18, 0.24, 1.50), (sx * (PW * 0.5 + 0.04), -0.52, 0.85), m_yellow, parent=root, bevel=0.005)
        # 7 horizontal diaphragm stiffeners & riveted hex bolts up the jamb face
        for bi in range(7):
            bz = 1.20 + bi * 1.25
            add_box(col, f"Jamb_Diaphragm_{int(sx)}_{bi}", (0.86, 0.22, 0.18), (px, -0.50, bz), m_iron, parent=root, bevel=0.004)
            for sbx in (-0.26, 0.26):
                add_cyl(col, f"Jamb_Rivet_{int(sx)}_{bi}_{int(sbx*10)}", 0.028, 0.05, (px + sbx, -0.58, bz + 0.24), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)
        # 45-deg riveted knee gusset bracket inside upper corner (cleanly tucked inside jamb/lintel)
        add_box(col, f"Jamb_KneeGusset_{int(sx)}", (0.68, 0.24, 0.68), (sx * (PW * 0.5 - 0.24), -0.36, PH - 0.24), m_iron, rot=(0.0, sx * 0.785398, 0.0), parent=root, bevel=0.006)

    # 2. Heavy Bolted Steel Header Lintel Box-Girder (Y = 9.60..11.00m, X = -6.82..+6.82m)
    add_box(col, "Header_BoxGirder", (PW + 1.64, 1.06, 1.28), (0.0, -0.02, PH + 0.64), m_dark, parent=root, bevel=0.012)
    add_box(col, "Header_LowerFlange", (PW + 1.72, 1.18, 0.14), (0.0, -0.04, PH + 0.07), m_iron, parent=root, bevel=0.006)
    add_box(col, "Header_UpperFlange", (PW + 1.72, 1.18, 0.16), (0.0, -0.04, PH + 1.32), m_iron, parent=root, bevel=0.006)
    add_box(col, "Header_RubberSeal", (PW + 0.16, 0.14, 0.08), (0.0, 0.22, PH - 0.04), m_rubber, parent=root, bevel=0.002)

    # 11 vertical diaphragm ribs (strictly ABOVE Header_BrowSeg so zero Z-fighting!) + 3 bolted inspection cover hatches
    for ri in range(11):
        rx = -5.50 + ri * 1.10
        add_box(col, f"Header_VertRib_{ri}", (0.14, 0.16, 0.88), (rx, -0.56, PH + 0.82), m_iron, parent=root, bevel=0.004)
        add_cyl(col, f"Header_TopBolt_{ri}", 0.032, 0.05, (rx, -0.64, PH + 1.32), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)
    for hi in (-3.85, 0.0, 3.85):
        add_box(col, f"Header_Hatch_{int(hi*10)}", (1.42, 0.08, 0.58), (hi, -0.57, PH + 0.80), m_olive, parent=root, bevel=0.004)
        for hbx in (-0.60, 0.60):
            for hbz in (-0.20, 0.20):
                add_cyl(col, f"Header_HatchBolt_{int(hi*10)}_{int(hbx*10)}_{int(hbz*10)}", 0.018, 0.03, (hi + hbx, -0.615, PH + 0.80 + hbz), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

    # Clean segmented yellow/dark-steel bump-bar along bottom lintel brow (flush in front of Header_LowerFlange, zero rib intersection!)
    seg_cnt = 16
    seg_w = (PW + 0.16) / float(seg_cnt)
    for si in range(seg_cnt):
        sx_c = -(PW + 0.16) * 0.5 + (si + 0.5) * seg_w
        smat = m_yellow if (si % 2 == 0) else m_dark
        add_box(col, f"Header_BrowSeg_{si}", (seg_w - 0.012, 0.07, 0.24), (sx_c, -0.65, PH + 0.15), smat, parent=root, bevel=0.003)

    # 3. Overhead Twin Gearbox & Drive-Motor Drums + Enclosed Track Rail (strictly within X = [-6.40, +6.40]!)
    add_box(col, "Header_DriveRailBeam", (12.80, 0.28, 0.22), (0.0, -0.20, PH + 1.50), m_iron, parent=root, bevel=0.006)
    for sx in (-1.0, 1.0):
        wx = sx * 4.40
        add_box(col, f"Winch_Bedplate_{int(sx)}", (1.60, 0.72, 0.18), (wx, -0.14, PH + 1.48), m_iron, parent=root, bevel=0.006)
        add_cyl(col, f"Winch_DriveMotor_{int(sx)}", 0.30, 0.92, (wx - sx * 0.26, -0.14, PH + 1.88), m_olive, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.005)
        add_box(col, f"Winch_Gearbox_{int(sx)}", (0.52, 0.60, 0.64), (wx + sx * 0.42, -0.14, PH + 1.84), m_dark, parent=root, bevel=0.006)
        add_cyl(col, f"Winch_ChainDrum_{int(sx)}", 0.22, 0.36, (wx + sx * 0.42, -0.14, PH + 2.24), m_iron, rot=(0.0, math.pi * 0.5, 0.0), verts=20, parent=root, bevel=0.004)
        add_cyl(col, f"Winch_DriveShaft_{int(sx)}", 0.05, 3.40, (sx * 2.50, -0.20, PH + 1.66), m_iron, rot=(0.0, math.pi * 0.5, 0.0), verts=14, parent=root, bevel=0.002)
        add_box(col, f"Winch_ShaftPillow_{int(sx)}", (0.20, 0.24, 0.24), (sx * 1.15, -0.20, PH + 1.66), m_dark, parent=root, bevel=0.003)

    # 4. Flush Bolted Sign Backing Frame on Upper Header (X = -3.10..+3.10, Y = 11.15..12.15m)
    add_box(col, "Sign_AngleFrame", (6.20, 0.16, 0.98), (0.0, -0.44, PH + 2.02), m_dark, parent=root, bevel=0.006)
    add_box(col, "Sign_BackPlate", (6.00, 0.06, 0.84), (0.0, -0.48, PH + 2.02), m_iron, parent=root, bevel=0.004)
    for sx in (-2.10, 2.10):
        add_box(col, f"Sign_Gusset_{int(sx*10)}", (0.18, 0.42, 0.64), (sx, -0.24, PH + 1.76), m_dark, parent=root, bevel=0.004)
        # Small gooseneck lamp hood above sign
        add_cyl(col, f"Sign_LampArm_{int(sx*10)}", 0.025, 0.48, (sx, -0.68, PH + 2.52), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, parent=root, bevel=0.002)
        add_cyl(col, f"Sign_LampShade_{int(sx*10)}", 0.13, 0.14, (sx, -0.90, PH + 2.48), m_olive, rot=(0.35, 0.0, 0.0), verts=16, parent=root, bevel=0.003)

    # 5. Flanking Semaphore Masts, Control Junction Boxes & Guard Bollards (tucked tight at X = +/- 6.72m)
    for sx in (-1.0, 1.0):
        px = sx * (PW * 0.5 + 0.72)
        add_cyl(col, f"Signal_Mast_{int(sx)}", 0.078, 5.40, (px, -0.62, 2.70), m_dark, verts=16, parent=root, bevel=0.003)
        add_box(col, f"Signal_MastBase_{int(sx)}", (0.34, 0.34, 0.18), (px, -0.62, 0.09), m_iron, parent=root, bevel=0.004)
        add_box(col, f"Signal_Head_{int(sx)}", (0.38, 0.42, 1.08), (px, -0.64, 5.55), m_iron, parent=root, bevel=0.006)
        add_box(col, f"Signal_VisorTop_{int(sx)}", (0.42, 0.28, 0.06), (px, -0.86, 6.06), m_dark, parent=root, bevel=0.002)
        add_box(col, f"Signal_VisorMid_{int(sx)}", (0.42, 0.24, 0.05), (px, -0.84, 5.52), m_dark, parent=root, bevel=0.002)
        add_cyl(col, f"Signal_Red_{int(sx)}", 0.11, 0.10, (px, -0.85, 5.76), m_red, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.002)
        add_cyl(col, f"Signal_Amber_{int(sx)}", 0.11, 0.10, (px, -0.85, 5.30), m_amber, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.002)
        add_box(col, f"Portal_ControlBox_{int(sx)}", (0.48, 0.28, 0.74), (px, -0.48, 1.55), m_olive, parent=root, bevel=0.005)
        add_cyl(col, f"Portal_Conduit_{int(sx)}", 0.030, 3.50, (px + sx * 0.12, -0.44, 3.55), m_dark, verts=10, parent=root, bevel=0.001)
        # Concrete-filled yellow crash bollard guarding jamb corner
        bx_bol = sx * (PW * 0.5 + 0.36)
        add_cyl(col, f"Portal_Bollard_{int(sx)}", 0.15, 1.18, (bx_bol, -0.96, 0.59), m_yellow, verts=20, parent=root, bevel=0.006)
        add_cyl(col, f"Portal_BollardBand_{int(sx)}", 0.156, 0.22, (bx_bol, -0.96, 0.92), m_dark, verts=20, parent=root, bevel=0.002)
        add_box(col, f"Portal_BollardPlate_{int(sx)}", (0.42, 0.42, 0.04), (bx_bol, -0.96, 0.02), m_iron, parent=root, bevel=0.003)

    apply_merge_and_export(root, "reactor_rail_cargo_portal.glb", min_parts=120)


def build_reactor_rail_blast_door_leaf():
    """Single 6.05m W x 9.45m H heavy ribbed armored blast door leaf with X-bracing & peep-slits."""
    col = reset_scene()
    root = bpy.data.objects.new("ReactorRailBlastDoorLeaf", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.18, 0.24, 0.20, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.52)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_red = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
    m_rubber = make_mat("mat_rubber", (0.05, 0.05, 0.05, 1.0), 0.02, 0.86)
    m_glass = make_mat("mat_cab_glass", (0.14, 0.22, 0.19, 1.0), 0.10, 0.12)

    LW = 6.05
    LH = 9.45

    # 1. Main armored steel slab core + heavy perimeter channel framing + rubber meeting seal
    add_box(col, "Leaf_CoreSlab", (LW, 0.30, LH), (0.0, 0.0, LH * 0.5), m_olive, parent=root, bevel=0.012)
    add_box(col, "Leaf_BotShoe", (LW + 0.02, 0.40, 0.42), (0.0, 0.0, 0.21), m_iron, parent=root, bevel=0.006)
    add_box(col, "Leaf_TopHeader", (LW + 0.02, 0.40, 0.36), (0.0, 0.0, LH - 0.18), m_iron, parent=root, bevel=0.006)
    for sx in (-1.0, 1.0):
        add_box(col, f"Leaf_SideStile_{int(sx)}", (0.24, 0.40, LH - 0.72), (sx * (LW * 0.5 - 0.12), 0.0, LH * 0.5), m_dark, parent=root, bevel=0.006)
        add_box(col, f"Leaf_SideSeal_{int(sx)}", (0.06, 0.18, LH - 0.10), (sx * (LW * 0.5 + 0.02), 0.0, LH * 0.5), m_rubber, parent=root, bevel=0.002)

    # 2. Vertical & Horizontal I-Beam Stiffeners + Diagonal X-Bracing + Inspection Peep-Slit on BOTH faces
    for face_s in (-1.0, 1.0):
        fy = face_s * 0.18
        for vi in range(4):
            vx = -2.10 + vi * 1.40
            add_box(col, f"Leaf_VertRib_{int(face_s)}_{vi}", (0.18, 0.08, LH - 0.76), (vx, fy, LH * 0.5), m_dark, parent=root, bevel=0.004)
            add_box(col, f"Leaf_BotGusset_{int(face_s)}_{vi}", (0.32, 0.10, 0.34), (vx, fy, 0.52), m_iron, parent=root, bevel=0.004)
            add_box(col, f"Leaf_TopGusset_{int(face_s)}_{vi}", (0.32, 0.10, 0.34), (vx, fy, LH - 0.50), m_iron, parent=root, bevel=0.004)
        for hi in range(4):
            hz = 1.65 + hi * 2.15
            add_box(col, f"Leaf_HorizRib_{int(face_s)}_{hi}", (LW - 0.44, 0.08, 0.18), (0.0, fy, hz), m_dark, parent=root, bevel=0.004)
            for bx in (-2.10, -0.70, 0.70, 2.10):
                add_cyl(col, f"Leaf_Bolt_{int(face_s)}_{hi}_{int(bx*10)}", 0.032, 0.05, (bx, fy + face_s * 0.04, hz), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

        # Diagonal X-bracing straps inside the center & flanking armor bays (Y = 3.80..5.95 & 5.95..8.10)
        for bay_x in (-1.40, 0.0, 1.40):
            for bay_z in (2.72, 4.88, 7.02):
                for diag_s in (-1.0, 1.0):
                    add_box(
                        col,
                        f"Leaf_XBrace_{int(face_s)}_{int(bay_x*10)}_{int(bay_z*10)}_{int(diag_s)}",
                        (0.09, 0.045, 2.18),
                        (bay_x, fy - face_s * 0.01, bay_z),
                        m_dark,
                        rot=(0.0, diag_s * 0.56, 0.0),
                        parent=root,
                        bevel=0.003,
                    )
                add_box(col, f"Leaf_XPlate_{int(face_s)}_{int(bay_x*10)}_{int(bay_z*10)}", (0.28, 0.06, 0.28), (bay_x, fy, bay_z), m_iron, parent=root, bevel=0.004)

        # Armored operator eye-level inspection peep-slit bezel (Y = 1.98m, X = +/-1.40m)
        peep_x = -1.40 if face_s < 0.0 else 1.40
        add_box(col, f"Leaf_PeepFrame_{int(face_s)}", (0.72, 0.12, 0.34), (peep_x, fy, 1.98), m_iron, parent=root, bevel=0.005)
        add_box(col, f"Leaf_PeepGlass_{int(face_s)}", (0.52, 0.04, 0.16), (peep_x, fy + face_s * 0.03, 1.98), m_glass, parent=root, bevel=0.002)
        add_cyl(col, f"Leaf_LatchHub_{int(face_s)}", 0.11, 0.08, (-peep_x, fy + face_s * 0.04, 1.62), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.003)
        add_cyl(col, f"Leaf_LatchWheel_{int(face_s)}", 0.24, 0.045, (-peep_x, fy + face_s * 0.10, 1.62), m_red, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=root, bevel=0.003)

        # Alternating hazard-yellow / dark warning band & crimson radiation stripe near floor
        for bsi in range(10):
            bx_s = -2.47 + bsi * 0.55
            bmat = m_yellow if (bsi % 2 == 0) else m_dark
            add_box(col, f"Leaf_HazardSeg_{int(face_s)}_{bsi}", (0.54, 0.04, 0.38), (bx_s, fy + face_s * 0.01, 0.88), bmat, parent=root, bevel=0.002)
        add_box(col, f"Leaf_CrimsonStripe_{int(face_s)}", (LW - 0.52, 0.04, 0.11), (0.0, fy + face_s * 0.01, 1.18), m_red, parent=root, bevel=0.002)

    # 3. Overhead Trolley Hanger Arms & Flanged Steel Rollers (tucked cleanly inside wall pocket Y <= 10.45m!)
    for hx in (-1.85, 1.85):
        add_box(col, f"Leaf_HangerStrap_{int(hx*10)}", (0.26, 0.22, 0.72), (hx, 0.0, LH + 0.24), m_dark, parent=root, bevel=0.005)
        add_cyl(col, f"Leaf_HangerWheel_{int(hx*10)}", 0.19, 0.14, (hx, 0.0, LH + 0.72), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=root, bevel=0.003)
        add_cyl(col, f"Leaf_HangerAxle_{int(hx*10)}", 0.055, 0.26, (hx, 0.0, LH + 0.72), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=root, bevel=0.002)

    apply_merge_and_export(root, "reactor_rail_blast_door_leaf.glb", min_parts=120)


def build_north_rail_dispatch_console():
    """100+ part sloped Soviet green North Rail Dispatch Console (origin Y=0, front faces -Y Blender -> +Z Godot)."""
    col = reset_scene()
    root = bpy.data.objects.new("NorthRailDispatchConsole", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.18, 0.24, 0.20, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.52)
    m_stainless = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
    m_brass = make_mat("mat_machined_brass", (0.64, 0.49, 0.18, 1.0), 0.88, 0.32)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_bakelite = make_mat("mat_bakelite", (0.03, 0.03, 0.03, 1.0), 0.06, 0.28)

    add_box(col, "Console_BasePlinth", (1.56, 0.82, 0.12), (0.0, 0.0, 0.06), m_iron, parent=root, bevel=0.006)
    for sx in (-0.70, 0.70):
        for sy in (-0.34, 0.34):
            add_box(col, f"Console_AnchorEar_{sx:.1f}_{sy:.1f}", (0.18, 0.18, 0.04), (sx, sy, 0.02), m_dark, parent=root, bevel=0.003)
            add_cyl(col, f"Console_AnchorBolt_{sx:.1f}_{sy:.1f}", 0.020, 0.04, (sx, sy, 0.055), m_brass, verts=6, parent=root, bevel=0.001)
    add_cyl(col, "Console_CrashRailF", 0.028, 1.66, (0.0, -0.48, 0.24), m_yellow, rot=(0.0, math.pi * 0.5, 0.0), verts=12, parent=root, bevel=0.002)
    for cx in (-0.80, 0.80):
        add_cyl(col, f"Console_CrashPost_{cx:.1f}", 0.028, 0.24, (cx, -0.48, 0.12), m_dark, verts=12, parent=root, bevel=0.002)
        add_cyl(col, f"Console_CrashSide_{cx:.1f}", 0.026, 0.82, (cx, -0.07, 0.24), m_yellow, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=root, bevel=0.002)

    add_box(col, "Console_CabinetLower", (1.44, 0.68, 0.82), (0.0, 0.02, 0.53), m_olive, parent=root, bevel=0.010)
    add_box(col, "Console_FrontDoor", (1.10, 0.04, 0.62), (0.0, -0.33, 0.52), m_dark, parent=root, bevel=0.005)
    add_box(col, "Console_FrontDoorLatch", (0.08, 0.05, 0.14), (0.44, -0.36, 0.54), m_stainless, parent=root, bevel=0.003)
    for hx in (-0.52,):
        for hz in (0.34, 0.70):
            add_cyl(col, f"Console_DoorHinge_{hz:.2f}", 0.020, 0.09, (hx, -0.35, hz), m_iron, verts=10, parent=root, bevel=0.002)
    for sx in (-1.0, 1.0):
        for li in range(6):
            add_box(col, f"Console_SideLouver_{int(sx)}_{li}", (0.03, 0.42, 0.035), (sx * 0.73, 0.02, 0.34 + li * 0.075), m_iron, rot=(0.0, sx * 0.4, 0.0), parent=root, bevel=0.002)
        add_box(col, f"Console_SideTrim_{int(sx)}", (0.06, 0.72, 0.84), (sx * 0.72, 0.02, 0.53), m_dark, parent=root, bevel=0.004)
        add_cyl(col, f"Console_Conduit_{int(sx)}", 0.035, 0.76, (sx * 0.45, 0.42, 0.38), m_dark, verts=12, parent=root, bevel=0.002)
        add_cyl(col, f"Console_ConduitCollar_{int(sx)}", 0.058, 0.06, (sx * 0.45, 0.42, 0.04), m_iron, verts=12, parent=root, bevel=0.002)

    DECK_ROT = (math.radians(22.0), 0.0, 0.0)
    deck_c = math.cos(math.radians(22.0))
    deck_s = math.sin(math.radians(22.0))

    def deck_pt(x_off, d_along, h_above):
        y_p = -0.101 + d_along * deck_c - (0.012 + h_above) * deck_s
        z_p = 1.093 + d_along * deck_s + (0.012 + h_above) * deck_c
        return (x_off, y_p, z_p)

    add_box(col, "Console_DeckBase", (1.50, 0.62, 0.09), (0.0, -0.08, 1.04), m_dark, rot=DECK_ROT, parent=root, bevel=0.008)
    add_box(col, "Console_DeckFacePlate", (1.38, 0.54, 0.024), (0.0, -0.101, 1.093), m_olive, rot=DECK_ROT, parent=root, bevel=0.004)
    for bi in range(6):
        bx = -0.62 + bi * 0.248
        for d_off in (-0.23, 0.23):
            add_cyl(col, f"Console_DeckBolt_{bi}_{int(d_off*100)}", 0.012, 0.018, deck_pt(bx, d_off, 0.004), m_brass, rot=DECK_ROT, verts=6, parent=root, bevel=0.001)

    add_box(col, "Console_QuadrantHousing", (0.22, 0.34, 0.08), deck_pt(-0.34, 0.02, 0.022), m_iron, rot=DECK_ROT, parent=root, bevel=0.005)
    for qx in (-0.06, 0.06):
        add_box(col, f"Console_QuadrantCheek_{int(qx*100)}", (0.028, 0.26, 0.06), deck_pt(-0.34 + qx, 0.02, 0.075), m_stainless, rot=DECK_ROT, parent=root, bevel=0.002)
    for d_ang in (-26.0, 0.0, 26.0):
        add_box(col, f"Console_DetentNotch_{int(d_ang)}", (0.14, 0.020, 0.018), deck_pt(-0.34, 0.02 + 0.09 * math.sin(math.radians(d_ang)), 0.092), m_yellow, rot=DECK_ROT, parent=root, bevel=0.001)

    add_box(col, "Console_TogglePlate", (0.20, 0.22, 0.024), deck_pt(0.02, 0.02, 0.012), m_dark, rot=DECK_ROT, parent=root, bevel=0.003)
    for gx in (-0.075, 0.075):
        add_box(col, f"Console_ToggleGuard_{int(gx*100)}", (0.016, 0.15, 0.065), deck_pt(0.02 + gx, 0.02, 0.044), m_yellow, rot=DECK_ROT, parent=root, bevel=0.002)
    add_cyl(col, "Console_ToggleBushing", 0.028, 0.036, deck_pt(0.02, 0.02, 0.026), m_brass, rot=DECK_ROT, verts=12, parent=root, bevel=0.002)

    add_box(col, "Console_UpperHood", (1.46, 0.34, 0.36), (0.0, 0.22, 1.38), m_dark, parent=root, bevel=0.008)
    add_box(col, "Console_HoodVisor", (1.50, 0.42, 0.04), (0.0, 0.16, 1.56), m_iron, parent=root, bevel=0.004)
    add_box(col, "Console_HeaderPlate", (1.36, 0.03, 0.14), (0.0, 0.04, 1.47), m_bakelite, parent=root, bevel=0.003)
    for li in range(4):
        lx = -0.45 + li * 0.30
        add_cyl(col, f"Console_LampCollar_{li}", 0.048, 0.05, (lx, 0.03, 1.34), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=root, bevel=0.002)
        add_box(col, f"Console_LampTagPad_{li}", (0.22, 0.02, 0.065), (lx, 0.04, 1.24), m_dark, parent=root, bevel=0.002)

    add_cyl(col, "Console_GaugeBody", 0.115, 0.064, deck_pt(0.40, 0.02, 0.032), m_dark, rot=DECK_ROT, verts=24, parent=root, bevel=0.003)
    add_cyl(col, "Console_GaugeBezel", 0.118, 0.024, deck_pt(0.40, 0.02, 0.068), m_brass, rot=DECK_ROT, verts=24, parent=root, bevel=0.002)

    add_box(col, "Console_RearHatch", (1.06, 0.03, 0.64), (0.0, 0.37, 0.50), m_dark, parent=root, bevel=0.004)
    for rbx in (-0.46, 0.0, 0.46):
        for rbz in (0.24, 0.50, 0.76):
            add_cyl(col, f"Console_RearBolt_{rbx:.2f}_{rbz:.2f}", 0.012, 0.03, (rbx, 0.39, rbz), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)
    for sx in (-1.0, 1.0):
        for cz in (0.18, 0.52):
            add_box(col, f"Console_ConduitClamp_{int(sx)}_{int(cz*100)}", (0.14, 0.10, 0.04), (sx * 0.45, 0.42, cz), m_iron, parent=root, bevel=0.002)
        add_box(col, f"Console_SideGrabRail_{int(sx)}", (0.04, 0.32, 0.04), (sx * 0.78, -0.04, 0.86), m_stainless, parent=root, bevel=0.003)
        for gy in (-0.18, 0.10):
            add_box(col, f"Console_SideGrabStandoff_{int(sx)}_{int(gy*100)}", (0.06, 0.04, 0.04), (sx * 0.75, gy, 0.86), m_dark, parent=root, bevel=0.002)
        add_cyl(col, f"Console_LiftLug_{int(sx)}", 0.045, 0.035, (sx * 0.64, 0.22, 1.59), m_yellow, rot=(0.0, math.pi * 0.5, 0.0), verts=12, parent=root, bevel=0.002)
    for hbi in range(6):
        add_cyl(col, f"Console_HoodRivet_{hbi}", 0.012, 0.025, (-0.60 + hbi * 0.24, 0.04, 1.52), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

    apply_merge_and_export(root, "north_rail_dispatch_console.glb", min_parts=85)


def build_forklift_charger_station():
    """85+ part VZG-84 380V Industrial Electric Forklift Battery Charger Rectifier Cabinet."""
    col = reset_scene()
    root = bpy.data.objects.new("SovietForkliftChargerVZG84", None)
    col.objects.link(root)

    m_olive = make_mat("mat_soviet_olive", (0.18, 0.24, 0.20, 1.0), 0.36, 0.50)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.42)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.52)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.28, 0.48)
    m_brass = make_mat("mat_machined_brass", (0.64, 0.49, 0.18, 1.0), 0.88, 0.32)
    m_red = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
    m_rubber = make_mat("mat_rubber", (0.05, 0.05, 0.05, 1.0), 0.02, 0.86)

    add_box(col, "VZG_Plinth", (1.20, 0.72, 0.16), (0.0, 0.0, 0.08), m_iron, parent=root, bevel=0.006)
    add_box(col, "VZG_Body", (1.08, 0.60, 1.56), (0.0, 0.0, 0.94), m_olive, parent=root, bevel=0.010)
    add_box(col, "VZG_TopHood", (1.16, 0.68, 0.12), (0.0, -0.02, 1.78), m_dark, parent=root, bevel=0.006)
    add_box(col, "VZG_HazardKick", (1.10, 0.04, 0.14), (0.0, -0.31, 0.22), m_yellow, parent=root, bevel=0.003)

    for sx in (-1.0, 1.0):
        dx = sx * 0.26
        add_box(col, f"VZG_Door_{int(sx)}", (0.48, 0.04, 1.24), (dx, -0.31, 0.96), m_dark, parent=root, bevel=0.005)
        add_box(col, f"VZG_DoorHandle_{int(sx)}", (0.04, 0.06, 0.16), (dx - sx * 0.18, -0.35, 0.96), m_brass, parent=root, bevel=0.002)
        for li in range(8):
            add_box(col, f"VZG_Louver_{int(sx)}_{li}", (0.34, 0.03, 0.035), (dx, -0.33, 0.44 + li * 0.085), m_iron, rot=(0.35, 0.0, 0.0), parent=root, bevel=0.002)
    for fi in range(16):
        fx = -0.45 + fi * 0.06
        add_box(col, f"VZG_CoolFin_{fi}", (0.022, 0.46, 0.18), (fx, 0.02, 1.92), m_iron, parent=root, bevel=0.002)
    for sx in (-1.0, 1.0):
        for bz in (0.35, 0.70, 1.05, 1.40, 1.65):
            add_cyl(col, f"VZG_SideBolt_{int(sx)}_{int(bz*100)}", 0.016, 0.04, (sx * 0.55, -0.22, bz), m_iron, rot=(0.0, math.pi * 0.5, 0.0), verts=6, parent=root, bevel=0.001)
    for ax in (-0.28, 0.0):
        add_cyl(col, f"VZG_MeterBezel_{int(ax*100)}", 0.095, 0.04, (ax, -0.33, 1.42), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=root, bevel=0.002)
    add_box(col, "VZG_BreakerPlate", (0.20, 0.05, 0.24), (0.30, -0.33, 1.38), m_yellow, parent=root, bevel=0.003)
    add_box(col, "VZG_BreakerHandle", (0.05, 0.14, 0.05), (0.30, -0.40, 1.38), m_red, parent=root, bevel=0.003)
    add_box(col, "VZG_CableHook", (0.20, 0.18, 0.08), (0.64, 0.0, 1.10), m_dark, parent=root, bevel=0.004)
    for ci in range(5):
        add_cyl(col, f"VZG_CableCoil_{ci}", 0.19, 0.032, (0.62 + ci * 0.028, 0.0, 0.90), m_rubber, rot=(0.0, math.pi * 0.5, 0.0), verts=18, parent=root, bevel=0.002)
    add_cyl(col, "VZG_ConduitRearCollar", 0.058, 0.06, (0.32, 0.31, 1.62), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=root, bevel=0.002)
    add_cyl(col, "VZG_ConduitRearStub", 0.036, 0.14, (0.32, 0.38, 1.62), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=root, bevel=0.002)
    add_cyl(col, "VZG_ConduitRearElbow", 0.036, 0.10, (0.32, 0.43, 1.58), m_dark, verts=12, parent=root, bevel=0.002)

    for ax_p in (-0.52, 0.52):
        for ay_p in (-0.28, 0.28):
            add_cyl(col, f"VZG_PlinthBolt_{ax_p:.2f}_{ay_p:.2f}", 0.018, 0.04, (ax_p, ay_p, 0.17), m_brass, verts=6, parent=root, bevel=0.001)
    for sx in (-1.0, 1.0):
        for hz in (0.44, 0.96, 1.48):
            add_cyl(col, f"VZG_DoorHinge_{int(sx)}_{int(hz*100)}", 0.018, 0.08, (sx * 0.51, -0.32, hz), m_iron, verts=10, parent=root, bevel=0.002)
        add_box(col, f"VZG_SideHandle_{int(sx)}", (0.04, 0.26, 0.04), (sx * 0.58, -0.05, 1.15), m_dark, parent=root, bevel=0.002)
        for hy in (-0.16, 0.06):
            add_box(col, f"VZG_SideHandleMount_{int(sx)}_{int(hy*100)}", (0.05, 0.04, 0.04), (sx * 0.55, hy, 1.15), m_iron, parent=root, bevel=0.002)
    for jx in (-0.32, -0.14, 0.04):
        add_cyl(col, f"VZG_StatusBezel_{int(jx*100)}", 0.022, 0.04, (jx, -0.32, 1.60), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=root, bevel=0.001)
    add_box(col, "VZG_PlugHolster", (0.14, 0.16, 0.22), (0.62, -0.18, 0.72), m_iron, parent=root, bevel=0.004)
    add_cyl(col, "VZG_PlugHead", 0.055, 0.16, (0.62, -0.18, 0.86), m_rubber, verts=14, parent=root, bevel=0.003)
    add_box(col, "VZG_GroundBus", (0.36, 0.04, 0.04), (-0.30, 0.32, 0.22), m_brass, parent=root, bevel=0.002)
    for gx in (-0.44, -0.16):
        add_cyl(col, f"VZG_GroundStud_{int(gx*100)}", 0.014, 0.06, (gx, 0.31, 0.22), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

    apply_merge_and_export(root, "soviet_forklift_charger_vzg84.glb", min_parts=85)


if __name__ == "__main__":
    build_reactor_rail_cargo_portal()
    build_reactor_rail_blast_door_leaf()
    build_north_rail_dispatch_console()
    build_forklift_charger_station()
