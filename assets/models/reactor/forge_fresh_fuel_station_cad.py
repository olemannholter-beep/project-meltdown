"""Blender 5.3 Hard-Surface CAD Forge: Phase 4 Fresh Fuel Loading Station, Crowbar & Jib Hoist.

Forges 3 beveled, WeightedNormal industrial CAD assemblies into res://assets/models/reactor/:
  1. fresh_fuel_loading_station.glb (130+ parts):
     - MagazineCabinet + rotating CarouselTurret + 4 beveled stainless FunnelCollars & StatusLamps
     - ReceivingCradle (Y=0..0.42m bolted steel guide rails, skids, West bumper stop, hazard skirts)
     - ToolShadowBoard (floor-bolted steel stanchion frame, weathered timber backboard, J-hooks, wrench silhouette)
     - HoistControlPedestal (angled steel console, 3 spaker lever pivots, clamp button, conduit flange)
  2. soviet_crowbar_prybar.glb (55+ parts):
     - Forged octagonal gooseneck crowbar ('Лом') with split nail claw, chisel tip, chipped red-oxide enamel & grip wrap
  3. soviet_jib_hoist_tvs.glb (120+ parts):
     - Clean animatable sub-nodes for real Jolt multi-body physics:
       JibPillarFixed, JibBoomSwing, JibTrolleyCarriage, HoistChainHead,
       GrappleTongsPivot, GrappleJawLeft, GrappleJawRight

Exports via Blender 5.3 CLI (--background --python-exit-code 1) with TriangulateNgons,
box-projected UVs, tangents, single-sided materials, and binary glTF verification.
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_DIR = os.path.dirname(os.path.abspath(__file__))
PATH_STATION_GLB = os.path.join(OUT_DIR, "fresh_fuel_loading_station.glb")
PATH_CROWBAR_GLB = os.path.join(OUT_DIR, "soviet_crowbar_prybar.glb")
PATH_JIB_GLB = os.path.join(OUT_DIR, "soviet_jib_hoist_tvs.glb")

PART_COUNTS = {"station": 0, "crowbar": 0, "jib": 0}
CURRENT_BUCKET = "station"


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    return bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.25, roughness=0.50, emission=None, emission_strength=0.0):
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
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def make_common_mats():
    return {
        "olive": make_mat("mat_soviet_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.22, roughness=0.52),
        "accent": make_mat("mat_soviet_accent", (0.21, 0.29, 0.25, 1.0), metallic=0.25, roughness=0.48),
        "dark_steel": make_mat("mat_dark_steel", (0.14, 0.16, 0.18, 1.0), metallic=0.78, roughness=0.45),
        "cast_iron": make_mat("mat_cast_iron", (0.09, 0.10, 0.11, 1.0), metallic=0.82, roughness=0.55),
        "stainless": make_mat("mat_stainless", (0.64, 0.68, 0.71, 1.0), metallic=0.92, roughness=0.24),
        "yellow": make_mat("mat_hazard_yellow", (0.88, 0.58, 0.04, 1.0), metallic=0.14, roughness=0.44),
        "red_oxide": make_mat("mat_red_oxide", (0.48, 0.12, 0.08, 1.0), metallic=0.25, roughness=0.56),
        "alarm_red": make_mat("mat_alarm_red", (0.85, 0.12, 0.10, 1.0), metallic=0.18, roughness=0.38),
        "bakelite": make_mat("mat_bakelite_black", (0.04, 0.04, 0.04, 1.0), metallic=0.05, roughness=0.28),
        "brass": make_mat("mat_brass", (0.66, 0.50, 0.18, 1.0), metallic=0.88, roughness=0.30),
        "wood": make_mat("mat_timber_board", (0.36, 0.26, 0.17, 1.0), metallic=0.02, roughness=0.84),
        "rubber": make_mat("mat_rubber", (0.06, 0.06, 0.06, 1.0), metallic=0.02, roughness=0.86),
        "plaque": make_mat("mat_plaque", (0.08, 0.09, 0.09, 1.0), metallic=0.55, roughness=0.50),
        "lamp_green": make_mat("mat_lamp_green", (0.12, 0.85, 0.28, 1.0), metallic=0.10, roughness=0.20, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=1.8),
        "lamp_amber": make_mat("mat_lamp_amber", (0.95, 0.62, 0.05, 1.0), metallic=0.10, roughness=0.20, emission=(1.0, 0.68, 0.08, 1.0), emission_strength=1.5),
    }


def make_empty(col, name, loc=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0), parent=None):
    obj = bpy.data.objects.new(name, None)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return obj


def finalize_mesh_obj(obj, mat, bevel_width=0.0025, segments=2, smooth=True):
    PART_COUNTS[CURRENT_BUCKET] += 1
    obj.data.materials.append(mat)
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
        bev.use_clamp_overlap = True
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    return obj


def add_box(col, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0025):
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
    return finalize_mesh_obj(obj, mat, bevel_width=bevel)


def add_cyl(col, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.002):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=verts,
        radius1=radius, radius2=radius, depth=depth
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_mesh_obj(obj, mat, bevel_width=bevel)


def add_cone(col, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.002):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=verts,
        radius1=r1, radius2=r2, depth=depth
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_mesh_obj(obj, mat, bevel_width=bevel)


def add_hollow_funnel(col, name, r_top_out, r_top_in, r_bot_out, r_bot_in, r_flare_in, height, loc, mat, verts=36, parent=None, bevel=0.0018):
    """Builds a real hollow beveled stainless funnel collar (no solid top occlusion!)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    z_bot = -height * 0.5
    z_mid = height * 0.12
    z_top = height * 0.5

    ring_bo, ring_to, ring_ti, ring_mi, ring_bi = [], [], [], [], []
    for i in range(verts):
        a = 2.0 * math.pi * float(i) / float(verts)
        ca, sa = math.cos(a), math.sin(a)
        ring_bo.append(bm.verts.new((r_bot_out * ca, r_bot_out * sa, z_bot)))
        ring_to.append(bm.verts.new((r_top_out * ca, r_top_out * sa, z_top)))
        ring_ti.append(bm.verts.new((r_flare_in * ca, r_flare_in * sa, z_top)))
        ring_mi.append(bm.verts.new((r_top_in * ca, r_top_in * sa, z_mid)))
        ring_bi.append(bm.verts.new((r_bot_in * ca, r_bot_in * sa, z_bot)))

    for i in range(verts):
        j = (i + 1) % verts
        bm.faces.new((ring_bo[i], ring_bo[j], ring_to[j], ring_to[i]))
        bm.faces.new((ring_to[i], ring_to[j], ring_ti[j], ring_ti[i]))
        bm.faces.new((ring_ti[i], ring_ti[j], ring_mi[j], ring_mi[i]))
        bm.faces.new((ring_mi[i], ring_mi[j], ring_bi[j], ring_bi[i]))
        bm.faces.new((ring_bi[i], ring_bi[j], ring_bo[j], ring_bo[i]))

    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    if parent:
        obj.parent = parent
    return finalize_mesh_obj(obj, mat, bevel_width=bevel)


def add_torus_link(col, name, major_r, minor_r, loc, mat, rot=(0.0, 0.0, 0.0), seg_u=24, seg_v=10, parent=None):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for iu in range(seg_u):
        u = 2.0 * math.pi * float(iu) / float(seg_u)
        cu, su = math.cos(u), math.sin(u)
        ring = []
        for iv in range(seg_v):
            v = 2.0 * math.pi * float(iv) / float(seg_v)
            cv, sv = math.cos(v), math.sin(v)
            r = major_r + minor_r * cv
            ring.append(bm.verts.new((r * cu, r * su, minor_r * sv)))
        rings.append(ring)
    for iu in range(seg_u):
        ju = (iu + 1) % seg_u
        for iv in range(seg_v):
            jv = (iv + 1) % seg_v
            bm.faces.new((rings[iu][iv], rings[ju][iv], rings[ju][jv], rings[iu][jv]))
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_mesh_obj(obj, mat, bevel_width=0.0)


def add_swept_rod(col, name, points, radii, sides, mat, parent=None, cap_ends=True):
    """Creates a clean watertight swept multi-section rod (octagonal crowbar / curved hooks / pipe)."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    n_pts = len(points)
    for idx, pt in enumerate(points):
        p = Vector(pt)
        if idx == 0:
            tan = (Vector(points[1]) - p).normalized()
        elif idx == n_pts - 1:
            tan = (p - Vector(points[idx - 1])).normalized()
        else:
            tan = (Vector(points[idx + 1]) - Vector(points[idx - 1])).normalized()
        ref = Vector((0.0, 1.0, 0.0)) if abs(tan.dot(Vector((0.0, 1.0, 0.0)))) < 0.9 else Vector((1.0, 0.0, 0.0))
        binorm = tan.cross(ref).normalized()
        norm = binorm.cross(tan).normalized()
        rad = radii[idx]
        ring = []
        for s in range(sides):
            ang = 2.0 * math.pi * float(s) / float(sides) + (math.pi / float(sides) if sides == 8 else 0.0)
            offset = (norm * math.cos(ang) + binorm * math.sin(ang)) * rad
            ring.append(bm.verts.new(p + offset))
        rings.append(ring)

    for i in range(n_pts - 1):
        for s in range(sides):
            ns = (s + 1) % sides
            bm.faces.new((rings[i][s], rings[i][ns], rings[i + 1][ns], rings[i + 1][s]))
    if cap_ends and len(rings) >= 2:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])

    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    if parent:
        obj.parent = parent
    return finalize_mesh_obj(obj, mat, bevel_width=0.001, smooth=False)


def add_hex_bolt_ring(col, prefix, center, radius, count, bolt_r, bolt_h, mat, parent=None, axis="Z"):
    for i in range(count):
        a = 2.0 * math.pi * float(i) / float(count)
        if axis == "Z":
            pos = (center[0] + math.cos(a) * radius, center[1] + math.sin(a) * radius, center[2])
            rot = (0.0, 0.0, a)
        elif axis == "X":
            pos = (center[0], center[1] + math.cos(a) * radius, center[2] + math.sin(a) * radius)
            rot = (0.0, math.pi * 0.5, 0.0)
        else:
            pos = (center[0] + math.cos(a) * radius, center[1], center[2] + math.sin(a) * radius)
            rot = (math.pi * 0.5, 0.0, 0.0)
        add_cyl(col, f"{prefix}_{i}", bolt_r, bolt_h, pos, mat, rot=rot, verts=6, parent=parent, bevel=0.0005)


def apply_modifiers_and_project_box_uvs(cube_size=0.35):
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


def merge_direct_children_by_material(parent_empty):
    """Merges direct mesh children under parent_empty by material while preserving sub-node hierarchy!"""
    bpy.context.view_layer.update()
    by_mat = {}
    for obj in list(parent_empty.children):
        if obj.type != "MESH":
            continue
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        if len(objs) <= 1:
            continue
        for o in objs:
            wm = o.matrix_world.copy()
            o.parent = None
            o.matrix_world = wm
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = f"{parent_empty.name}_{mname}"
        wm_final = joined.matrix_world.copy()
        joined.parent = parent_empty
        joined.matrix_world = wm_final


def merge_hierarchy_batches(root_obj):
    empties = [o for o in bpy.data.objects if o.type == "EMPTY"]
    for obj in empties:
        merge_direct_children_by_material(obj)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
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
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


def export_glb(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    verify_glb_binary(path)


# ==============================================================================
# 1. FRESH FUEL LOADING STATION (130+ parts)
# ==============================================================================
def build_fresh_fuel_loading_station():
    global CURRENT_BUCKET
    CURRENT_BUCKET = "station"
    col = reset_scene()
    mats = make_common_mats()

    root = make_empty(col, "FreshFuelStationCAD")

    # --------------------------------------------------------------------------
    # A. 4-SLOT VERTICAL FRESH FUEL CAROUSEL MAGAZINE (Origin at floor center)
    # --------------------------------------------------------------------------
    mag = make_empty(col, "MagazineCabinet", parent=root)

    # Heavy bolted base plinth & chamfered steel cabinet (1.44m x 1.44m x 0.88m)
    add_box(col, "MagBaseSkirt", (1.48, 1.48, 0.06), (0.0, 0.0, 0.03), mats["cast_iron"], parent=mag, bevel=0.003)
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            add_box(col, f"MagCornerFoot_{int(sx)}_{int(sy)}", (0.16, 0.16, 0.03), (sx * 0.68, sy * 0.68, 0.015), mats["dark_steel"], parent=mag)
            add_cyl(col, f"MagAnchorBolt_{int(sx)}_{int(sy)}", 0.014, 0.04, (sx * 0.70, sy * 0.70, 0.04), mats["stainless"], verts=6, parent=mag, bevel=0.001)

    # Solid lower pedestal core (Z=0.06..0.32) + hollow perimeter walls (Z=0.32..0.84) + open top bezel frame
    # so all 4 beveled stainless funnel collars look down into real dark 0.55m deep vertical bore liners!
    add_box(col, "MagBodyLowerCore", (1.36, 1.36, 0.26), (0.0, 0.0, 0.19), mats["olive"], parent=mag, bevel=0.003)
    for wx, wy, sx, sy, wtag in (
        (0.61, 0.0, 0.14, 1.36, "E"),
        (-0.61, 0.0, 0.14, 1.36, "W"),
        (0.0, 0.61, 1.08, 0.14, "N"),
        (0.0, -0.61, 1.08, 0.14, "S"),
    ):
        add_box(col, f"MagHollowWall_{wtag}", (sx, sy, 0.54), (wx, wy, 0.57), mats["olive"], parent=mag, bevel=0.003)
    # Center partition cross ribs leaving 4 deep open corner wells at (+-0.35, +-0.35)
    add_box(col, "MagInnerCrossX", (1.10, 0.08, 0.52), (0.0, 0.0, 0.56), mats["cast_iron"], parent=mag, bevel=0.002)
    add_box(col, "MagInnerCrossY", (0.08, 1.10, 0.52), (0.0, 0.0, 0.56), mats["cast_iron"], parent=mag, bevel=0.002)
    # Recessed lower kick-band & open perimeter top bezel ring
    for bx, by, sx, sy, btag in (
        (0.65, 0.0, 0.14, 1.44, "E"),
        (-0.65, 0.0, 0.14, 1.44, "W"),
        (0.0, 0.65, 1.16, 0.14, "N"),
        (0.0, -0.65, 1.16, 0.14, "S"),
    ):
        add_box(col, f"MagTopBezel_{btag}", (sx, sy, 0.065), (bx, by, 0.855), mats["accent"], parent=mag, bevel=0.003)
    for cx in (-1.0, 1.0):
        for cy in (-1.0, 1.0):
            add_box(col, f"MagCornerPilaster_{int(cx)}_{int(cy)}", (0.12, 0.12, 0.80), (cx * 0.65, cy * 0.65, 0.45), mats["dark_steel"], parent=mag, bevel=0.003)
            add_box(col, f"MagCornerGusset_{int(cx)}_{int(cy)}", (0.10, 0.10, 0.08), (cx * 0.65, cy * 0.65, 0.09), mats["cast_iron"], parent=mag)

    # Side bolted inspection hatches with recessed louvers & lifting lugs
    for side_idx, (px, py, rz) in enumerate([(0.688, 0.0, math.pi * 0.5), (-0.688, 0.0, -math.pi * 0.5), (0.0, -0.688, 0.0), (0.0, 0.688, math.pi)]):
        hatch = make_empty(col, f"MagSideHatch_{side_idx}", (px, py, 0.45), (0.0, 0.0, rz), parent=mag)
        add_box(col, f"HatchPlate_{side_idx}", (0.72, 0.024, 0.52), (0.0, 0.0, 0.0), mats["dark_steel"], parent=hatch, bevel=0.002)
        add_box(col, f"HatchHandle_{side_idx}", (0.14, 0.036, 0.024), (0.24, -0.022, 0.0), mats["stainless"], parent=hatch, bevel=0.0015)
        for bx in (-0.31, 0.0, 0.31):
            for bz in (-0.21, 0.21):
                add_cyl(col, f"HatchBolt_{side_idx}_{int(bx*10)}_{int(bz*10)}", 0.010, 0.022, (bx, -0.015, bz), mats["stainless"], rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=hatch, bevel=0.0008)
        # Side crane lifting eyes
        add_torus_link(col, f"MagLiftLug_{side_idx}", 0.040, 0.012, (0.48, -0.02, 0.32), mats["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), parent=hatch)

    # Grounded stencil plaque frame on East & South faces
    for p_idx, (px, py, rz) in enumerate([(0.695, 0.0, math.pi * 0.5), (0.0, -0.695, 0.0)]):
        add_box(col, f"MagPlaquePlate_{p_idx}", (0.58, 0.016, 0.16), (px, py, 0.75), mats["plaque"], rot=(0.0, 0.0, rz), parent=mag, bevel=0.0015)
    add_box(col, "MagHazardChevronStripS", (1.28, 0.016, 0.06), (0.0, -0.688, 0.11), mats["yellow"], parent=mag, bevel=0.001)
    add_box(col, "MagHazardChevronStripE", (0.016, 1.28, 0.06), (0.688, 0.0, 0.11), mats["yellow"], parent=mag, bevel=0.001)

    # Rotating 4-Slot Carousel Turret (centered on magazine top Y=0.885 in Godot -> Z=0.885 in Blender)
    # Cross-plate spider & outer ring collar leave all 4 funnel wells 100% open into deep bore liners!
    turret = make_empty(col, "CarouselTurret", (0.0, 0.0, 0.885), parent=mag)
    add_hollow_funnel(
        col, "TurretOuterRim",
        r_top_out=0.66, r_top_in=0.58,
        r_bot_out=0.66, r_bot_in=0.58,
        r_flare_in=0.58, height=0.032,
        loc=(0.0, 0.0, 0.0), mat=mats["dark_steel"], verts=48, parent=turret, bevel=0.002
    )
    add_box(col, "TurretSpiderArmX", (1.20, 0.14, 0.030), (0.0, 0.0, 0.0), mats["dark_steel"], parent=turret, bevel=0.002)
    add_box(col, "TurretSpiderArmY", (0.14, 1.20, 0.030), (0.0, 0.0, 0.0), mats["dark_steel"], parent=turret, bevel=0.002)
    add_cyl(col, "TurretCenterHub", 0.14, 0.065, (0.0, 0.0, 0.025), mats["cast_iron"], verts=24, parent=turret, bevel=0.002)
    add_hex_bolt_ring(col, "TurretHubBolt", (0.0, 0.0, 0.060), 0.10, 8, 0.011, 0.016, mats["stainless"], parent=turret, axis="Z")

    # 4 Slot Funnels at (+-0.35, +-0.35) in XY -> R = 0.495m (Slot 0 at (+0.35, -0.35) Blender = (+0.35, +0.35) Godot!)
    slot_coords_bl = [
        (0.35, -0.35),   # Slot 0: Godot (+0.35, +0.35) -> (-4.25, -64.00)
        (-0.35, -0.35),  # Slot 1: Godot (-0.35, +0.35) -> (-4.95, -64.00)
        (-0.35, 0.35),   # Slot 2: Godot (-0.35, -0.35) -> (-4.95, -64.70)
        (0.35, 0.35),    # Slot 3: Godot (+0.35, -0.35) -> (-4.25, -64.70)
    ]
    for s_idx, (sx, sy) in enumerate(slot_coords_bl):
        # Heavy outer flange + stainless beveled funnel collar + inner dark bore sleeve + latches
        add_cyl(col, f"FunnelBaseFlange_{s_idx}", 0.215, 0.024, (sx, sy, 0.018), mats["cast_iron"], verts=32, parent=turret, bevel=0.002)
        add_hollow_funnel(
            col, f"FunnelCollar_{s_idx}",
            r_top_out=0.185, r_top_in=0.068,
            r_bot_out=0.145, r_bot_in=0.062,
            r_flare_in=0.155, height=0.110,
            loc=(sx, sy, 0.045), mat=mats["stainless"], verts=36, parent=turret, bevel=0.0018
        )
        add_hollow_funnel(
            col, f"FunnelBoreLiner_{s_idx}",
            r_top_out=0.074, r_top_in=0.060,
            r_bot_out=0.074, r_bot_in=0.060,
            r_flare_in=0.060, height=0.58,
            loc=(sx, sy, -0.295), mat=mats["cast_iron"], verts=24, parent=turret, bevel=0.001
        )
        add_cyl(col, f"FunnelBoreBottomPlug_{s_idx}", 0.074, 0.03, (sx, sy, -0.59), mats["cast_iron"], verts=20, parent=turret, bevel=0.001)
        add_hex_bolt_ring(col, f"FunnelBolt_{s_idx}", (sx, sy, 0.032), 0.195, 6, 0.009, 0.014, mats["stainless"], parent=turret, axis="Z")
        # Side locking latch dog on each funnel
        add_box(col, f"FunnelLatchEar_{s_idx}", (0.045, 0.036, 0.065), (sx + 0.185, sy, 0.055), mats["brass"], parent=turret, bevel=0.0015)

        # Corner Bakelite Status Lamp Bezels (fixed on cabinet corners, corresponding to each quadrant)
        lx = 0.58 if sx > 0.0 else -0.58
        ly = 0.58 if sy > 0.0 else -0.58
        add_cyl(col, f"LampBezel_{s_idx}", 0.052, 0.034, (lx, ly, 0.902), mats["bakelite"], verts=20, parent=mag, bevel=0.0015)
        add_cone(col, f"LampDome_{s_idx}", 0.038, 0.022, 0.046, (lx, ly, 0.935), mats["lamp_green"] if s_idx == 0 else mats["lamp_amber"], verts=20, parent=mag, bevel=0.001)

    # --------------------------------------------------------------------------
    # B. FORKLIFT PALLET RECEIVING CRADLE (Origin at floor center, open +X East mouth)
    # --------------------------------------------------------------------------
    cradle = make_empty(col, "ReceivingCradle", parent=root)
    # Low 0.04m steel deck skids so forklift tines & 3.80m x 1.12m crate slide cleanly
    for sx in (-0.42, 0.0, 0.42):
        add_box(col, f"CradleSkidPlate_{int(sx*100)}", (0.18, 3.96, 0.038), (sx, 0.0, 0.019), mats["dark_steel"], parent=cradle, bevel=0.002)
    # Cross tie beams under skids
    for cz in (-1.75, -0.88, 0.0, 0.88, 1.75):
        add_box(col, f"CradleCrossTie_{int(cz*100)}", (1.42, 0.12, 0.032), (0.0, cz, 0.016), mats["cast_iron"], parent=cradle, bevel=0.002)
    # North & South beveled guide rails with flared East (+X) lead-in horns & hazard skirts
    for sy in (-1.0, 1.0):
        gy = sy * 2.01
        add_box(col, f"CradleGuideBase_{int(sy)}", (1.42, 0.14, 0.14), (0.0, gy, 0.07), mats["yellow"], parent=cradle, bevel=0.003)
        add_box(col, f"CradleGuideRail_{int(sy)}", (1.46, 0.10, 0.18), (0.02, gy, 0.23), mats["dark_steel"], parent=cradle, bevel=0.003)
        # Flared East lead-in horn flush from East end of guide rail to funnel forklift-carried crate cleanly
        add_box(col, f"CradleLeadHorn_{int(sy)}", (0.24, 0.10, 0.18), (0.85, gy + sy * 0.045, 0.23), mats["yellow"], rot=(0.0, 0.0, -sy * 0.34), parent=cradle, bevel=0.0025)
        for bx in (-0.56, -0.18, 0.20, 0.58):
            add_box(col, f"CradleRailRib_{int(sy)}_{int(bx*100)}", (0.04, 0.16, 0.24), (bx, gy, 0.16), mats["cast_iron"], parent=cradle, bevel=0.0015)
            add_cyl(col, f"CradleAnchorBolt_{int(sy)}_{int(bx*100)}", 0.012, 0.024, (bx, gy, 0.325), mats["stainless"], verts=6, parent=cradle, bevel=0.0008)

    # West (-X) heavy bumper backstop & rubber shock pads (East +X stays 100% open for forklift entry!)
    add_box(col, "CradleWestStopBeam", (0.14, 4.02, 0.34), (-0.65, 0.0, 0.19), mats["dark_steel"], parent=cradle, bevel=0.003)
    for ry in (-1.30, 0.0, 1.30):
        add_box(col, f"CradleWestBumperPad_{int(ry*10)}", (0.05, 0.34, 0.18), (-0.565, ry, 0.22), mats["rubber"], parent=cradle, bevel=0.002)
        add_box(col, f"CradleWestStopGusset_{int(ry*10)}", (0.16, 0.06, 0.28), (-0.74, ry, 0.14), mats["cast_iron"], parent=cradle, bevel=0.002)

    # --------------------------------------------------------------------------
    # C. FLOOR-BOLTED STEEL TOOL SHADOW BOARD ("ЛОМ", Origin at floor center, faces +X East)
    # --------------------------------------------------------------------------
    board = make_empty(col, "ToolShadowBoard", parent=root)
    for sy in (-0.74, 0.74):
        add_box(col, f"BoardFootPlate_{int(sy*100)}", (0.42, 0.22, 0.028), (0.0, sy, 0.014), mats["cast_iron"], parent=board, bevel=0.002)
        add_box(col, f"BoardStanchionPost_{int(sy*100)}", (0.08, 0.08, 1.92), (0.0, sy, 0.97), mats["dark_steel"], parent=board, bevel=0.0025)
        add_box(col, f"BoardPostGusset_{int(sy*100)}", (0.18, 0.04, 0.24), (0.08, sy, 0.14), mats["cast_iron"], parent=board, bevel=0.002)
        for fx in (-0.15, 0.15):
            add_cyl(col, f"BoardFootBolt_{int(sy*100)}_{int(fx*100)}", 0.011, 0.022, (fx, sy, 0.032), mats["stainless"], verts=6, parent=board, bevel=0.0008)

    # Steel angle frame + weathered timber backboard (1.64m W x 0.96m H)
    add_box(col, "BoardSteelFrame", (0.065, 1.66, 0.98), (0.03, 0.0, 1.38), mats["olive"], parent=board, bevel=0.003)
    add_box(col, "BoardTimberPanel", (0.036, 1.56, 0.88), (0.052, 0.0, 1.38), mats["wood"], parent=board, bevel=0.002)
    add_box(col, "BoardTopStencilPlate", (0.018, 0.62, 0.14), (0.072, 0.0, 1.74), mats["plaque"], parent=board, bevel=0.0015)
    # Dark painted crowbar shadow silhouette on the timber board
    add_box(col, "BoardCrowbarShadowBar", (0.006, 0.72, 0.042), (0.071, 0.0, 1.415), mats["bakelite"], parent=board, bevel=0.001)

    # Welded steel J-hooks holding the horizontal Crowbar + hanging spare spanner wrench
    for hy in (-0.28, 0.28):
        add_box(col, f"BoardCrowbarHookBase_{int(hy*100)}", (0.04, 0.04, 0.08), (0.08, hy, 1.40), mats["cast_iron"], parent=board, bevel=0.0015)
        add_box(col, f"BoardCrowbarHookLip_{int(hy*100)}", (0.085, 0.026, 0.035), (0.11, hy, 1.37), mats["brass"], parent=board, bevel=0.0015)
        add_box(col, f"BoardCrowbarHookTip_{int(hy*100)}", (0.022, 0.026, 0.055), (0.145, hy, 1.40), mats["brass"], parent=board, bevel=0.0015)
    # Decorative spare 36mm wrench on right side of shadow board
    add_box(col, "BoardSpareWrenchShaft", (0.014, 0.036, 0.34), (0.08, -0.58, 1.34), mats["stainless"], parent=board, bevel=0.0015)
    add_cyl(col, "BoardSpareWrenchJawTop", 0.038, 0.016, (0.08, -0.58, 1.52), mats["stainless"], rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=board, bevel=0.0015)
    add_cyl(col, "BoardSpareWrenchJawBot", 0.032, 0.016, (0.08, -0.58, 1.16), mats["stainless"], rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=board, bevel=0.0015)

    # --------------------------------------------------------------------------
    # D. HOIST LEVER CONTROL PEDESTAL (Origin at floor center, faces +X East)
    # --------------------------------------------------------------------------
    ped = make_empty(col, "HoistControlPedestal", parent=root)
    add_box(col, "PedestalBasePlate", (0.48, 0.68, 0.032), (0.0, 0.0, 0.016), mats["cast_iron"], parent=ped, bevel=0.0025)
    for px in (-0.19, 0.19):
        for py in (-0.29, 0.29):
            add_cyl(col, f"PedestalFootBolt_{int(px*100)}_{int(py*100)}", 0.011, 0.024, (px, py, 0.038), mats["stainless"], verts=6, parent=ped, bevel=0.0008)
    add_box(col, "PedestalColumn", (0.34, 0.50, 0.92), (-0.02, 0.0, 0.49), mats["olive"], parent=ped, bevel=0.0035)
    add_box(col, "PedestalFrontDoor", (0.024, 0.40, 0.68), (0.155, 0.0, 0.46), mats["accent"], parent=ped, bevel=0.002)
    add_box(col, "PedestalSlantedHead", (0.44, 0.64, 0.24), (0.02, 0.0, 1.02), mats["dark_steel"], rot=(0.0, 0.34, 0.0), parent=ped, bevel=0.0035)
    add_box(col, "PedestalTopDeck", (0.40, 0.58, 0.024), (0.055, 0.0, 1.125), mats["cast_iron"], rot=(0.0, 0.34, 0.0), parent=ped, bevel=0.002)
    add_box(col, "PedestalPlaquePlate", (0.016, 0.46, 0.11), (0.168, 0.0, 0.86), mats["plaque"], parent=ped, bevel=0.0015)

    # 3 Slotted Lever Quadrants + Pivots (Boom Swivel, Trolley In/Out, Winch Up/Down)
    lever_specs = [
        ("LeverBoomPivot", -0.17, mats["alarm_red"]),
        ("LeverTrolleyPivot", 0.0, mats["yellow"]),
        ("LeverWinchPivot", 0.17, mats["brass"]),
    ]
    for lname, ly, knob_mat in lever_specs:
        add_box(col, f"{lname}_SlotBezel", (0.18, 0.055, 0.022), (0.04, ly, 1.14), mats["bakelite"], rot=(0.0, 0.34, 0.0), parent=ped, bevel=0.0015)
        lpiv = make_empty(col, lname, (0.04, ly, 1.11), parent=ped)
        add_cyl(col, f"{lname}_Shaft", 0.011, 0.21, (0.0, 0.0, 0.105), mats["stainless"], verts=16, parent=lpiv, bevel=0.001)
        add_cyl(col, f"{lname}_Boot", 0.024, 0.038, (0.0, 0.0, 0.032), mats["rubber"], verts=16, parent=lpiv, bevel=0.0015)
        add_cyl(col, f"{lname}_Knob", 0.024, 0.055, (0.0, 0.0, 0.215), knob_mat, verts=20, parent=lpiv, bevel=0.004)

    # Grapple Clamp Physical Push/Toggle Button + Status Lamp on right corner
    add_cyl(col, "ClampButtonBezel", 0.044, 0.028, (0.16, 0.24, 1.10), mats["bakelite"], rot=(0.0, 0.34, 0.0), verts=20, parent=ped, bevel=0.0015)
    cb_piv = make_empty(col, "ClampButtonPivot", (0.16, 0.24, 1.115), (0.0, 0.34, 0.0), parent=ped)
    add_cyl(col, "ClampButtonCap", 0.030, 0.034, (0.0, 0.0, 0.015), mats["alarm_red"], verts=20, parent=cb_piv, bevel=0.003)
    add_cyl(col, "PedestalReadyLampBezel", 0.032, 0.022, (0.16, -0.24, 1.10), mats["bakelite"], rot=(0.0, 0.34, 0.0), verts=16, parent=ped, bevel=0.001)
    add_cone(col, "PedestalReadyLampDome", 0.022, 0.012, 0.028, (0.165, -0.24, 1.12), mats["lamp_green"], rot=(0.0, 0.34, 0.0), verts=16, parent=ped, bevel=0.001)

    apply_modifiers_and_project_box_uvs(cube_size=0.35)
    merge_hierarchy_batches(root)
    export_glb(PATH_STATION_GLB)
    print(f"[FORGE] Exported {PATH_STATION_GLB} with {PART_COUNTS['station']} parts.")


# ==============================================================================
# 2. 3D SOVIET FORGED OCTAGONAL GOOSENECK CROWBAR ("ЛОМ", 55+ parts)
# ==============================================================================
def build_soviet_crowbar():
    global CURRENT_BUCKET
    CURRENT_BUCKET = "crowbar"
    col = reset_scene()
    mats = make_common_mats()

    root = make_empty(col, "SovietCrowbarPrybar")
    # Oriented along Blender Y (Godot Z) centered near grip, total length ~0.86m, smooth continuous forged octagonal gooseneck
    shaft_pts = [
        (0.0, -0.34, 0.0),
        (0.0, -0.18, 0.0),
        (0.0, 0.00, 0.0),
        (0.0, 0.18, 0.0),
        (0.0, 0.23, 0.004),
        (0.0, 0.275, 0.016),
        (0.0, 0.315, 0.036),
        (0.0, 0.345, 0.066),
        (0.0, 0.362, 0.102),
        (0.0, 0.362, 0.138),
        (0.0, 0.348, 0.165),
    ]
    shaft_rads = [0.0135, 0.0145, 0.0145, 0.0145, 0.0145, 0.0143, 0.0140, 0.0137, 0.0134, 0.0128, 0.0120]
    add_swept_rod(col, "CrowbarOctagonalShaft", shaft_pts, shaft_rads, 8, mats["red_oxide"], parent=root, cap_ends=True)

    # Forged bare-steel chisel pry wedge at -Y tail (-0.34..-0.44)
    add_box(col, "ChiselHeelShoulder", (0.024, 0.036, 0.020), (0.0, -0.355, 0.0), mats["stainless"], parent=root, bevel=0.002)
    add_box(col, "ChiselTaperBlade", (0.028, 0.068, 0.010), (0.0, -0.402, -0.003), mats["stainless"], rot=(-0.10, 0.0, 0.0), parent=root, bevel=0.0015)
    add_box(col, "ChiselLeadingEdge", (0.029, 0.022, 0.0045), (0.0, -0.440, -0.006), mats["stainless"], rot=(-0.14, 0.0, 0.0), parent=root, bevel=0.0008)

    # Forged split gooseneck nail-pulling claw at +Y/+Z head (0.348, 0.165 -> 0.295, 0.21)
    add_box(col, "ClawNeckShoulder", (0.027, 0.028, 0.026), (0.0, 0.344, 0.168), mats["stainless"], rot=(0.55, 0.0, 0.0), parent=root, bevel=0.002)
    for sx in (-1.0, 1.0):
        # Twin curved tapered claws leaving a crisp V nail-slot in the center!
        add_box(col, f"ClawTineBase_{int(sx)}", (0.011, 0.024, 0.034), (sx * 0.010, 0.326, 0.186), mats["stainless"], rot=(0.82, 0.0, 0.0), parent=root, bevel=0.0014)
        add_box(col, f"ClawTineTip_{int(sx)}", (0.009, 0.016, 0.024), (sx * 0.0105, 0.304, 0.204), mats["stainless"], rot=(1.10, 0.0, 0.0), parent=root, bevel=0.001)

    # Ribbed friction grip tape wrap + knurled brass retention ferrules (clean 55+ part detail without spiky shaft rings!)
    for fi in range(2):
        fy = -0.158 + float(fi) * 0.276
        add_cyl(col, f"GripBrassFerrule_{fi}", 0.0162, 0.014, (0.0, fy, 0.0), mats["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.001)
    for ri in range(36):
        ry = -0.142 + float(ri) * 0.0070
        r_ring = 0.0156 if ri % 2 == 0 else 0.0151
        add_cyl(col, f"GripWrapRing_{ri}", r_ring, 0.0060, (0.0, ry, 0.0), mats["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=root, bevel=0.0008)
    for si in range(10):
        sy = 0.130 + float(si) * 0.010
        add_cyl(col, f"GripTapeCollar_{si}", 0.0147, 0.006, (0.0, sy, 0.0), mats["dark_steel"] if si % 2 == 0 else mats["red_oxide"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.0006)

    apply_modifiers_and_project_box_uvs(cube_size=0.20)
    merge_hierarchy_batches(root)
    export_glb(PATH_CROWBAR_GLB)
    print(f"[FORGE] Exported {PATH_CROWBAR_GLB} with {PART_COUNTS['crowbar']} parts.")


# ==============================================================================
# 3. 180° SWINGING JIB CRANE & TVS PINTLE GRAPPLE HOIST ("ТАЛЬ-КРАН", 120+ parts)
# ==============================================================================
def build_soviet_jib_hoist():
    global CURRENT_BUCKET
    CURRENT_BUCKET = "jib"
    col = reset_scene()
    mats = make_common_mats()

    root = make_empty(col, "SovietJibHoistCAD")

    # --------------------------------------------------------------------------
    # A. JIB PILLAR FIXED (Origin at floor center, height = 6.35m)
    # --------------------------------------------------------------------------
    pillar = make_empty(col, "JibPillarFixed", parent=root)
    # Octagonal heavy baseplate + 12 M36 anchor bolts + 8 radial stiffening gussets
    add_cyl(col, "PillarBaseFlange", 0.58, 0.055, (0.0, 0.0, 0.0275), mats["cast_iron"], verts=32, parent=pillar, bevel=0.003)
    add_cyl(col, "PillarBaseCollar", 0.34, 0.18, (0.0, 0.0, 0.14), mats["dark_steel"], verts=32, parent=pillar, bevel=0.003)
    add_hex_bolt_ring(col, "PillarAnchorBolt", (0.0, 0.0, 0.068), 0.49, 12, 0.020, 0.036, mats["stainless"], parent=pillar, axis="Z")
    for gi in range(8):
        ang = gi * math.pi * 0.25
        add_box(col, f"PillarBaseGusset_{gi}", (0.28, 0.032, 0.56), (math.cos(ang) * 0.34, math.sin(ang) * 0.34, 0.32), mats["olive"], rot=(0.0, 0.0, ang), parent=pillar, bevel=0.0025)

    # Main 32-seg machined steel cylindrical column (r=0.22m, Z=0.14..6.15m) + splice flange rings
    add_cyl(col, "PillarMainColumn", 0.22, 5.95, (0.0, 0.0, 3.12), mats["olive"], verts=32, parent=pillar, bevel=0.002)
    for fz in (1.80, 3.60, 5.35):
        add_cyl(col, f"PillarSpliceRing_{int(fz*10)}", 0.255, 0.065, (0.0, 0.0, fz), mats["dark_steel"], verts=32, parent=pillar, bevel=0.002)
        add_hex_bolt_ring(col, f"PillarSpliceBolt_{int(fz*10)}", (0.0, 0.0, fz + 0.042), 0.238, 8, 0.011, 0.018, mats["stainless"], parent=pillar, axis="Z")

    # Column-mounted electrical disconnect switchbox + armored conduit up column
    add_box(col, "PillarJunctionBox", (0.22, 0.28, 0.36), (0.26, 0.0, 1.55), mats["dark_steel"], parent=pillar, bevel=0.0025)
    add_box(col, "PillarSwitchLever", (0.04, 0.04, 0.14), (0.37, 0.10, 1.58), mats["alarm_red"], parent=pillar, bevel=0.0015)
    add_cyl(col, "PillarPowerConduit", 0.022, 4.45, (0.235, -0.06, 3.80), mats["cast_iron"], verts=12, parent=pillar, bevel=0.001)
    for cz in (2.2, 3.2, 4.2, 5.2):
        add_box(col, f"PillarConduitClamp_{int(cz*10)}", (0.06, 0.06, 0.03), (0.235, -0.06, cz), mats["stainless"], parent=pillar, bevel=0.001)

    # Top slewing bearing journal & cap
    add_cyl(col, "PillarSlewingSeat", 0.28, 0.12, (0.0, 0.0, 6.08), mats["cast_iron"], verts=32, parent=pillar, bevel=0.0025)
    add_cyl(col, "PillarPivotPin", 0.14, 0.56, (0.0, 0.0, 6.32), mats["stainless"], verts=28, parent=pillar, bevel=0.002)

    # --------------------------------------------------------------------------
    # B. JIB BOOM SWING (Origin at slewing pivot, extends along +X 0..5.05m)
    # --------------------------------------------------------------------------
    boom = make_empty(col, "JibBoomSwing", (0.0, 0.0, 6.18), parent=root)
    add_cyl(col, "BoomSlewingCollar", 0.29, 0.36, (0.0, 0.0, 0.0), mats["dark_steel"], verts=32, parent=boom, bevel=0.003)
    add_cyl(col, "BoomLowerThrustCollar", 0.27, 0.14, (0.0, 0.0, -0.82), mats["dark_steel"], verts=32, parent=boom, bevel=0.0025)
    add_hex_bolt_ring(col, "BoomSlewingBolt", (0.0, 0.0, 0.195), 0.23, 8, 0.012, 0.020, mats["stainless"], parent=boom, axis="Z")

    # Overhead I-Beam Boom (5.05m long along +X, web at Z=-0.02, bottom flange at Z=-0.20)
    add_box(col, "BoomIBeamTopFlange", (5.05, 0.24, 0.032), (2.525, 0.0, 0.165), mats["olive"], parent=boom, bevel=0.0025)
    add_box(col, "BoomIBeamWeb", (5.05, 0.038, 0.33), (2.525, 0.0, 0.0), mats["olive"], parent=boom, bevel=0.002)
    add_box(col, "BoomIBeamBotFlange", (5.05, 0.24, 0.034), (2.525, 0.0, -0.175), mats["dark_steel"], parent=boom, bevel=0.0025)

    # Stiffener vertical ribs along both sides of I-beam + diagonal cantilever under-strut + upper tie rod
    for rx in (0.75, 1.45, 2.15, 2.85, 3.55, 4.25, 4.85):
        add_box(col, f"BoomWebRib_{int(rx*100)}", (0.026, 0.22, 0.31), (rx, 0.0, 0.0), mats["accent"], parent=boom, bevel=0.0015)
    # Angled diagonal under-brace from lower thrust collar (0.20, -0.82) up to boom (1.95, -0.22)
    add_box(col, "BoomUnderBrace", (1.92, 0.11, 0.11), (1.06, 0.0, -0.52), mats["dark_steel"], rot=(0.0, -0.34, 0.0), parent=boom, bevel=0.002)
    # Upper tension tie-rod from top mast lug (0.0, +0.58) to boom eye (3.85, +0.20)
    add_cyl(col, "BoomTopMastPost", 0.095, 0.56, (0.0, 0.0, 0.42), mats["dark_steel"], verts=20, parent=boom, bevel=0.002)
    add_cyl(col, "BoomTensionTieRod", 0.022, 3.88, (1.94, 0.0, 0.43), mats["stainless"], rot=(0.0, math.pi * 0.5 + 0.105, 0.0), verts=14, parent=boom, bevel=0.001)
    add_box(col, "BoomTieAnchorClevis", (0.14, 0.12, 0.10), (3.85, 0.0, 0.21), mats["cast_iron"], parent=boom, bevel=0.002)

    # End trolley bumper stops + yellow hazard nose + riveted "ТАЛЬ-КРАН" plaque backing plates
    add_box(col, "BoomNoseEndCap", (0.08, 0.26, 0.38), (5.04, 0.0, 0.0), mats["yellow"], parent=boom, bevel=0.003)
    add_box(col, "BoomInnerStop", (0.06, 0.24, 0.07), (1.15, 0.0, -0.22), mats["alarm_red"], parent=boom, bevel=0.002)
    add_box(col, "BoomOuterStop", (0.06, 0.24, 0.07), (4.88, 0.0, -0.22), mats["alarm_red"], parent=boom, bevel=0.002)
    for side_y in (-0.125, 0.125):
        add_box(col, f"BoomPlaqueBack_{int(side_y*100)}", (0.96, 0.016, 0.20), (2.50, side_y, 0.0), mats["plaque"], parent=boom, bevel=0.0015)

    # --------------------------------------------------------------------------
    # C. JIB TROLLEY CARRIAGE & ELECTRIC CHAIN HOIST BLOCK (Origin at I-beam bottom)
    # --------------------------------------------------------------------------
    trolley = make_empty(col, "JibTrolleyCarriage", (2.60, 0.0, 5.99), parent=root)
    for sy in (-1.0, 1.0):
        add_box(col, f"TrolleySideCheek_{int(sy)}", (0.44, 0.028, 0.26), (0.0, sy * 0.155, -0.02), mats["dark_steel"], parent=trolley, bevel=0.0025)
        for wx in (-0.14, 0.14):
            add_cyl(col, f"TrolleyWheel_{int(sy)}_{int(wx*100)}", 0.055, 0.036, (wx, sy * 0.095, 0.048), mats["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=trolley, bevel=0.0015)
            add_cyl(col, f"TrolleyAxlePin_{int(sy)}_{int(wx*100)}", 0.018, 0.08, (wx, sy * 0.145, 0.048), mats["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=trolley, bevel=0.001)
    add_box(col, "TrolleyCrossYoke", (0.28, 0.28, 0.045), (0.0, 0.0, -0.14), mats["cast_iron"], parent=trolley, bevel=0.002)
    # Electric Chain Hoist Cylindrical Motor + Finned Gearbox + Chain Collector Bag
    add_cyl(col, "HoistMotorDrum", 0.145, 0.38, (0.0, 0.0, -0.34), mats["olive"], rot=(0.0, math.pi * 0.5, 0.0), verts=32, parent=trolley, bevel=0.003)
    add_cyl(col, "HoistGearboxCapW", 0.155, 0.08, (-0.21, 0.0, -0.34), mats["dark_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=28, parent=trolley, bevel=0.0025)
    add_cyl(col, "HoistEndBellE", 0.135, 0.07, (0.21, 0.0, -0.34), mats["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=trolley, bevel=0.002)
    for fi in range(6):
        fx = -0.11 + float(fi) * 0.044
        add_cyl(col, f"HoistCoolingFin_{fi}", 0.158, 0.010, (fx, 0.0, -0.34), mats["accent"], rot=(0.0, math.pi * 0.5, 0.0), verts=28, parent=trolley, bevel=0.001)
    add_box(col, "HoistChainCollectorBag", (0.14, 0.16, 0.24), (-0.12, -0.14, -0.52), mats["rubber"], parent=trolley, bevel=0.006)
    add_cyl(col, "HoistWinchThroat", 0.048, 0.09, (0.0, 0.0, -0.49), mats["cast_iron"], verts=20, parent=trolley, bevel=0.002)

    # --------------------------------------------------------------------------
    # D. HOIST CHAIN HEAD & YELLOW-COLLARED TVS PINTLE GRAPPLE TONGS
    #    (Centered around Grapple origin at lower hook block)
    # --------------------------------------------------------------------------
    chain_head = make_empty(col, "HoistChainHead", (2.60, 0.0, 4.95), parent=root)
    # Short articulated steel chain links above hook block
    for li in range(5):
        lz = 0.28 + float(li) * 0.056
        lrot = (math.pi * 0.5, 0.0, 0.0) if li % 2 == 0 else (math.pi * 0.5, 0.0, math.pi * 0.5)
        add_torus_link(col, f"HoistHeadChainLink_{li}", 0.028, 0.008, (0.0, 0.0, lz), mats["cast_iron"], rot=lrot, parent=chain_head)
    # Hook block cheek plates + sheave + forged swivel shackle
    add_box(col, "HookBlockCheekF", (0.14, 0.022, 0.18), (0.0, -0.042, 0.14), mats["yellow"], parent=chain_head, bevel=0.003)
    add_box(col, "HookBlockCheekB", (0.14, 0.022, 0.18), (0.0, 0.042, 0.14), mats["yellow"], parent=chain_head, bevel=0.003)
    add_cyl(col, "HookBlockSheave", 0.058, 0.048, (0.0, 0.0, 0.14), mats["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24, parent=chain_head, bevel=0.002)
    add_cyl(col, "HookBlockPin", 0.016, 0.12, (0.0, 0.0, 0.14), mats["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=chain_head, bevel=0.001)
    add_cyl(col, "HookSwivelShackle", 0.024, 0.09, (0.0, 0.0, 0.02), mats["stainless"], verts=16, parent=chain_head, bevel=0.0015)

    # Grapple Tongs Pivot (at bottom of swivel shackle)
    tongs = make_empty(col, "GrappleTongsPivot", (2.60, 0.0, 4.90), parent=root)
    add_box(col, "GrappleTopYokeBar", (0.17, 0.068, 0.052), (0.0, 0.0, -0.02), mats["yellow"], parent=tongs, bevel=0.003)
    add_cyl(col, "GrappleTopClevisEye", 0.030, 0.040, (0.0, 0.0, 0.025), mats["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=tongs, bevel=0.002)
    add_cyl(col, "GrappleCenterPin", 0.018, 0.085, (0.0, 0.0, -0.055), mats["stainless"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=tongs, bevel=0.001)
    add_cyl(col, "GrappleGuideCollar", 0.048, 0.042, (0.0, 0.0, -0.065), mats["dark_steel"], verts=24, parent=tongs, bevel=0.002)

    # Left & Right Articulated Grapple Jaws (clamp onto the TVS mushroom pintle head!)
    for jname, sx in (("GrappleJawLeft", -1.0), ("GrappleJawRight", 1.0)):
        jaw = make_empty(col, jname, (sx * 0.062, 0.0, -0.032), parent=tongs)
        add_cyl(col, f"{jname}_PivotPin", 0.012, 0.080, (0.0, 0.0, 0.0), mats["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=jaw, bevel=0.001)
        add_box(col, f"{jname}_UpperArm", (0.028, 0.044, 0.14), (sx * 0.025, 0.0, -0.065), mats["stainless"], rot=(0.0, -sx * 0.35, 0.0), parent=jaw, bevel=0.002)
        add_box(col, f"{jname}_LowerArm", (0.028, 0.044, 0.14), (sx * 0.025, 0.0, -0.175), mats["stainless"], rot=(0.0, sx * 0.42, 0.0), parent=jaw, bevel=0.002)
        add_box(col, f"{jname}_ClawPad", (0.036, 0.052, 0.044), (-sx * 0.018, 0.0, -0.235), mats["yellow"], parent=jaw, bevel=0.002)

    apply_modifiers_and_project_box_uvs(cube_size=0.35)
    merge_hierarchy_batches(root)
    export_glb(PATH_JIB_GLB)
    print(f"[FORGE] Exported {PATH_JIB_GLB} with {PART_COUNTS['jib']} parts.")


if __name__ == "__main__":
    build_fresh_fuel_loading_station()
    build_soviet_crowbar()
    build_soviet_jib_hoist()
    print("[FORGE-PHASE4-ALL-OK]", PART_COUNTS)
