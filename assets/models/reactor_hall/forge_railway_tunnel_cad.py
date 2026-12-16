"""Blender 5.3 Hard-Surface CAD Forge: Modular 1984 Soviet Railway Tunnel Architecture Kit.

Exports 2 static-merged modular .glb bays inside res://assets/models/reactor_hall/:
  1. reactor_tunnel_arch_rib_bay.glb (100+ parts, 4.0m curved concrete arch rib bay with bolted
     haunch & crown steel splice plates, flanking raised concrete maintenance catwalks + tubular
     steel safety handrails, 3-tier wall cable trays with armored cables, continuous GOST red/blue/
     yellow pipe runs with bolted collars, and overhead vent duct + hanger brackets)
  2. reactor_tunnel_track_bed_bay.glb (85+ parts, 4.0m dark oil-stained concrete ballast bed,
     dark creosote sleepers with forged cast-iron tie plates & rail clips, and grated center trench)

Every GLB runs TriangulateNgons (min_vertices=5, keep_custom_normals=True), WeightedNormal,
box-projected metric UVs, world-transform apply BEFORE join, and automated binary verification:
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


def add_box(col, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.006):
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


def add_cyl(col, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=20, parent=None, bevel=0.003):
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
    print(
        f"[FORGE-TUNNEL-CAD] {filename}: parts={PART_COUNT} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0


def build_tunnel_arch_rib_bay():
    """4.0m curved concrete tunnel structural bay with catwalks, rails, cable trays & GOST pipes."""
    col = reset_scene()
    root = bpy.data.objects.new("ReactorTunnelArchRibBay", None)
    col.objects.link(root)

    m_conc = make_mat("mat_tunnel_concrete", (0.28, 0.30, 0.29, 1.0), 0.04, 0.88)
    m_plinth = make_mat("mat_tunnel_plinth", (0.20, 0.22, 0.21, 1.0), 0.05, 0.86)
    m_duct = make_mat("mat_tunnel_duct", (0.14, 0.16, 0.15, 1.0), 0.25, 0.84)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.44)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.54)
    m_galv = make_mat("mat_galvanized", (0.48, 0.52, 0.54, 1.0), 0.78, 0.46)
    m_olive = make_mat("mat_soviet_olive", (0.18, 0.24, 0.20, 1.0), 0.34, 0.52)
    m_yellow = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.26, 0.48)
    m_red = make_mat("mat_alarm_red", (0.62, 0.10, 0.08, 1.0), 0.25, 0.46)
    m_blue = make_mat("mat_gost_blue", (0.14, 0.32, 0.48, 1.0), 0.30, 0.48)
    m_rubber = make_mat("mat_rubber", (0.05, 0.05, 0.05, 1.0), 0.02, 0.86)

    BAY_L = 4.00
    HALF_W = 5.82
    WALL_H = 4.65
    ARCH_R = 4.82

    # 1. Precast concrete arch rib segments (vertical legs + 12-segment semicircular arch) + steel splice plates
    for sx in (-1.0, 1.0):
        add_box(col, f"Rib_WallLeg_{int(sx)}", (0.44, 0.52, WALL_H), (sx * (HALF_W - 0.20), 0.0, WALL_H * 0.5), m_plinth, parent=root, bevel=0.012)
        add_box(col, f"Rib_WallBase_{int(sx)}", (0.52, 0.62, 0.32), (sx * (HALF_W - 0.22), 0.0, 0.16), m_plinth, parent=root, bevel=0.008)
        # Longitudinal precast concrete springing beam at Y = 4.65m
        add_box(col, f"Tunnel_SpringBeam_{int(sx)}", (0.34, BAY_L, 0.36), (sx * (HALF_W - 0.16), 0.0, WALL_H), m_conc, parent=root, bevel=0.008)

    arch_segs = 12
    for ai in range(arch_segs):
        a0 = math.pi * float(ai) / float(arch_segs)
        a1 = math.pi * float(ai + 1) / float(arch_segs)
        am = (a0 + a1) * 0.5
        p0 = Vector((math.cos(a0) * (HALF_W - 0.18), 0.0, WALL_H + math.sin(a0) * ARCH_R))
        p1 = Vector((math.cos(a1) * (HALF_W - 0.18), 0.0, WALL_H + math.sin(a1) * ARCH_R))
        pm = (p0 + p1) * 0.5
        seg_len = (p1 - p0).length + 0.08
        tilt = math.atan2(p1.z - p0.z, p1.x - p0.x)
        add_box(col, f"Rib_ArchSeg_{ai}", (seg_len, 0.56, 0.46), (pm.x, 0.0, pm.z), m_plinth, rot=(0.0, -tilt, 0.0), parent=root, bevel=0.010)
        # Bolted steel splice plates at haunches & crown
        if ai in (2, 5, 9):
            add_box(col, f"Rib_SplicePlate_{ai}", (0.44, 0.60, 0.50), (pm.x * 0.982, 0.0, pm.z - 0.02), m_iron, rot=(0.0, -tilt, 0.0), parent=root, bevel=0.004)
            for by in (-0.20, 0.20):
                add_cyl(col, f"Rib_SpliceBolt_{ai}_{by:.2f}", 0.026, 0.06, (pm.x * 0.955, by, pm.z - 0.14), m_dark, verts=6, parent=root, bevel=0.001)

    # Overhead matte painted steel ventilation duct & hanger straps along crown (Y = 8.75m, zero specular mirror strip!)
    add_box(col, "Tunnel_CrownVentDuct", (0.86, BAY_L, 0.48), (0.0, 0.0, 8.75), m_duct, parent=root, bevel=0.008)
    add_box(col, "Tunnel_VentFlange", (0.94, 0.08, 0.56), (0.0, 0.0, 8.75), m_dark, parent=root, bevel=0.003)
    for hx in (-0.46, 0.46):
        add_box(col, f"Tunnel_VentHanger_{int(hx*10)}", (0.05, 0.06, 0.72), (hx, 0.0, 9.08), m_iron, parent=root, bevel=0.002)

    # 2. Flanking Raised Concrete Maintenance Catwalks (X = +/-4.20..5.78m, Y = 0..0.72m) & Steel Handrails
    for sx in (-1.0, 1.0):
        cx_walk = sx * 4.98
        cx_edge = sx * 4.24
        add_box(col, f"Catwalk_ConcreteDeck_{int(sx)}", (1.58, BAY_L, 0.72), (cx_walk, 0.0, 0.36), m_conc, parent=root, bevel=0.008)
        add_box(col, f"Catwalk_CurbLip_{int(sx)}", (0.14, BAY_L, 0.12), (cx_edge, 0.0, 0.68), m_yellow, parent=root, bevel=0.004)
        add_box(col, f"Catwalk_KickPlate_{int(sx)}", (0.03, BAY_L, 0.14), (cx_edge, 0.0, 0.80), m_dark, parent=root, bevel=0.002)
        # Tubular steel handrails (top rail 1.74m, mid rail 1.24m)
        add_cyl(col, f"Catwalk_TopRail_{int(sx)}", 0.022, BAY_L, (cx_edge, 0.0, 1.74), m_yellow, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, parent=root, bevel=0.002)
        add_cyl(col, f"Catwalk_MidRail_{int(sx)}", 0.016, BAY_L, (cx_edge, 0.0, 1.24), m_olive, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, parent=root, bevel=0.002)
        for py in (-1.35, 0.65):
            add_cyl(col, f"Catwalk_Post_{int(sx)}_{int(py*10)}", 0.022, 1.04, (cx_edge, py, 1.24), m_dark, verts=10, parent=root, bevel=0.002)
            add_box(col, f"Catwalk_PostPlate_{int(sx)}_{int(py*10)}", (0.12, 0.12, 0.025), (cx_edge, py, 0.73), m_iron, parent=root, bevel=0.002)
            add_cyl(col, f"Catwalk_CollarTop_{int(sx)}_{int(py*10)}", 0.032, 0.06, (cx_edge, py, 1.74), m_iron, verts=10, parent=root, bevel=0.001)
            add_cyl(col, f"Catwalk_CollarMid_{int(sx)}_{int(py*10)}", 0.028, 0.05, (cx_edge, py, 1.24), m_iron, verts=10, parent=root, bevel=0.001)

    # 3. Wall-Mounted 3-Tier Cable Trays + Continuous GOST Color-Coded Pipes + Pipe Clamp Bolts on BOTH walls
    for sx in (-1.0, 1.0):
        # Perforated cable tray & 3 armored power cables at Y = 4.95m
        tx = sx * 5.28
        add_box(col, f"CableTray_Deck_{int(sx)}", (0.42, BAY_L, 0.03), (tx, 0.0, 4.92), m_galv, parent=root, bevel=0.002)
        add_box(col, f"CableTray_Lip_{int(sx)}", (0.03, BAY_L, 0.09), (tx - sx * 0.20, 0.0, 4.96), m_dark, parent=root, bevel=0.002)
        for ci in range(3):
            add_cyl(col, f"CableTray_Cable_{int(sx)}_{ci}", 0.026, BAY_L, (tx - sx * (0.10 - ci * 0.10), 0.0, 4.96), m_rubber, rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=root, bevel=0.001)
        for by in (-1.0, 1.0):
            add_box(col, f"CableTray_Bracket_{int(sx)}_{int(by)}", (0.54, 0.06, 0.06), (sx * 5.45, by, 4.88), m_iron, parent=root, bevel=0.002)
            add_box(col, f"CableTray_Gusset_{int(sx)}_{int(by)}", (0.24, 0.04, 0.24), (sx * 5.58, by, 4.74), m_dark, parent=root, bevel=0.002)

        # 3 Continuous GOST pipes along wall (Red Steam Y=3.95, Blue Water Y=3.55, Yellow Gas Y=3.15)
        pipe_defs = [
            ("Red", 3.95, 0.068, m_red),
            ("Blue", 3.55, 0.068, m_blue),
            ("Yellow", 3.15, 0.056, m_yellow),
        ]
        for pname, pz, prad, pmat in pipe_defs:
            px = sx * 5.50
            add_cyl(col, f"GostPipe_{pname}_{int(sx)}", prad, BAY_L, (px, 0.0, pz), m_galv, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=root, bevel=0.002)
            add_cyl(col, f"GostBand_{pname}_{int(sx)}", prad + 0.006, 0.72, (px, 0.0, pz), pmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=root, bevel=0.001)
            add_cyl(col, f"GostFlange_{pname}_{int(sx)}", prad + 0.032, 0.05, (px, -1.85, pz), m_iron, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, parent=root, bevel=0.002)
            for b_ang in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
                add_cyl(col, f"GostBolt_{pname}_{int(sx)}_{int(b_ang*10)}", 0.011, 0.07, (px + math.cos(b_ang) * (prad + 0.02), -1.85, pz + math.sin(b_ang) * (prad + 0.02)), m_dark, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)
        for ry_s in (-1.2, 1.2):
            add_box(col, f"GostPipe_RackStrut_{int(sx)}_{int(ry_s*10)}", (0.28, 0.08, 1.15), (sx * 5.62, ry_s, 3.55), m_dark, parent=root, bevel=0.003)

    apply_merge_and_export(root, "reactor_tunnel_arch_rib_bay.glb", min_parts=100)


def build_tunnel_track_bed_bay():
    """4.0m dark oil-stained gravel ballast track bed, damp concrete aprons, creosote sleepers, tie plates & center trench."""
    col = reset_scene()
    root = bpy.data.objects.new("ReactorTunnelTrackBedBay", None)
    col.objects.link(root)

    m_ballast = make_mat("mat_tunnel_ballast", (0.11, 0.10, 0.09, 1.0), 0.02, 0.94)
    m_side_conc = make_mat("mat_tunnel_concrete", (0.14, 0.15, 0.16, 1.0), 0.04, 0.88)
    m_creosote = make_mat("mat_creosote_sleeper", (0.10, 0.075, 0.055, 1.0), 0.02, 0.90)
    m_iron = make_mat("mat_cast_iron", (0.07, 0.075, 0.08, 1.0), 0.82, 0.54)
    m_dark = make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.44)

    BAY_L = 4.00

    # 1. Dark oil-stained gravel ballast bed (X = +/-0.34..1.72) + sloped gravel shoulders + dark weathered concrete side aprons (X = +/-1.88..4.20)
    for sx in (-1.0, 1.0):
        add_box(col, f"TrackBed_BallastCore_{int(sx)}", (1.42, BAY_L, 0.10), (sx * 1.03, 0.0, -0.105), m_ballast, parent=root, bevel=0.008)
        add_box(col, f"TrackBed_BallastShoulder_{int(sx)}", (0.34, BAY_L, 0.08), (sx * 1.84, 0.0, -0.115), m_ballast, rot=(0.0, sx * 0.22, 0.0), parent=root, bevel=0.006)
        add_box(col, f"TrackBed_WetConcreteApron_{int(sx)}", (2.32, BAY_L, 0.10), (sx * 3.04, 0.0, -0.07), m_side_conc, parent=root, bevel=0.004)
        add_box(col, f"TrackBed_TrenchCurb_{int(sx)}", (0.06, BAY_L, 0.12), (sx * 0.32, 0.0, -0.08), m_iron, parent=root, bevel=0.003)

    # 2. 6 Dark Creosote Timber Sleepers embedded in ballast + forged cast-iron tie plates & clip bolts
    for si in range(6):
        sy = -1.66 + si * 0.665
        for sx in (-1.0, 1.0):
            add_box(col, f"Sleeper_{si}_{int(sx)}", (1.02, 0.25, 0.11), (sx * 0.85, sy, -0.065), m_creosote, parent=root, bevel=0.006)
            rx = sx * 0.75
            add_box(col, f"TiePlate_{si}_{int(sx)}", (0.24, 0.27, 0.024), (rx, sy, -0.012), m_iron, parent=root, bevel=0.002)
            for bx in (-0.08, 0.08):
                for by in (-0.08, 0.08):
                    add_cyl(col, f"ClipBolt_{si}_{int(sx)}_{bx:.2f}_{by:.2f}", 0.014, 0.030, (rx + bx, sy + by, 0.004), m_dark, verts=6, parent=root, bevel=0.001)

    # 3. Recessed central drainage trench bed + 16 cross-bar cast-iron grate slats
    add_box(col, "TrackBed_TrenchFloor", (0.64, BAY_L, 0.04), (0.0, 0.0, -0.18), m_ballast, parent=root, bevel=0.003)
    for gi in range(16):
        gy = -1.875 + gi * 0.25
        add_box(col, f"Trench_GrateSlat_{gi}", (0.56, 0.045, 0.022), (0.0, gy, -0.03), m_dark, parent=root, bevel=0.002)

    apply_merge_and_export(root, "reactor_tunnel_track_bed_bay.glb", min_parts=85)


if __name__ == "__main__":
    build_tunnel_arch_rib_bay()
    build_tunnel_track_bed_bay()
