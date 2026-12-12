"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Exterior Perimeter Fortress (Milestone 1).

Generates 4 beveled, WeightedNormal, TriangulateNgons-verified GLBs (80-140+ parts each):
  1. po2_concrete_wall_segment.glb  (4.0m W x 5.5m H PO-2 diamond concrete wall + 1.4m barbed/concertina wire)
  2. po2_concrete_wall_corner.glb   (1.24m x 5.75m corner bastion pier + wrap-around Y-brackets & razor wire)
  3. soviet_guard_watchtower.glb    (14.5m concrete & steel watchtower w/ caged ladder, cabin & searchlight yoke)
  4. vt2_vent_stack_crown.glb       (Iconic RBMK-1000 VT-2 steel lattice cage, 3 catwalk rings, beacons & rods)

Coordinate Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  - g2b(gx, gy, gz) = (gx, -gz, gy)
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix, Quaternion

OUT_DIR = os.path.abspath(os.path.dirname(__file__))


def g2b(gx, gy, gz):
    return (gx, -gz, gy)


def rot_g2b(rx_deg=0.0, ry_deg=0.0, rz_deg=0.0):
    m = Matrix(((1.0, 0.0, 0.0), (0.0, 0.0, -1.0), (0.0, 1.0, 0.0)))
    rg = Euler((math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)), "XYZ").to_matrix()
    rb = m @ rg @ m.inverted()
    return tuple(rb.to_euler("XYZ"))


class CADBuilder:
    def __init__(self, root_name):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats = {}
        self.pivots = [self.root]
        self.preserved_pivots = []

    def make_mat(self, name, rgba, metallic=0.35, roughness=0.48, alpha=1.0, emission=None, emission_strength=0.0):
        mat = bpy.data.materials.new(name=name)
        mat.use_nodes = True
        mat.use_backface_culling = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            bsdf.inputs["Base Color"].default_value = rgba
            bsdf.inputs["Metallic"].default_value = metallic
            bsdf.inputs["Roughness"].default_value = roughness
            if "Alpha" in bsdf.inputs:
                bsdf.inputs["Alpha"].default_value = alpha
            if emission is not None and "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = emission
                bsdf.inputs["Emission Strength"].default_value = emission_strength
        self.mats[name] = mat
        return mat

    def finalize_obj(self, obj, mat, bevel_width=0.0025, segments=2):
        self.part_count += 1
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

    def add_box(self, name, size, loc, mat, rot=(0.0, 0.0, 0.0), bevel=0.0025, segments=2):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector((size[0], size[2], size[1])), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=segments)

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, bevel=0.0015):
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
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=1)

    def add_cone(self, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=16, bevel=0.0012):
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
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=1)

    def add_hex_bolt(self, name, radius, depth, loc, mat, rot=(math.pi * 0.5, 0.0, 0.0)):
        return self.add_cyl(name, radius, depth, loc, mat, rot=rot, verts=6, bevel=0.0008)

    def add_torus(self, name, major_r, minor_r, loc, mat, rot=(0.0, 0.0, 0.0), major_segs=28, minor_segs=8):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for i in range(major_segs):
            th = 2.0 * math.pi * i / major_segs
            cx, cy = math.cos(th) * major_r, math.sin(th) * major_r
            ring = []
            for j in range(minor_segs):
                ph = 2.0 * math.pi * j / minor_segs
                r_off = major_r + math.cos(ph) * minor_r
                ring.append(bm.verts.new((math.cos(th) * r_off, math.sin(th) * r_off, math.sin(ph) * minor_r)))
            rings.append(ring)
        for i in range(major_segs):
            ni = (i + 1) % major_segs
            for j in range(minor_segs):
                nj = (j + 1) % minor_segs
                bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_swept_tube(self, name, bl_points, radius, mat, sides=8):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        n = len(bl_points)
        rings = []
        prev_t = None
        prev_n = None
        for i in range(n):
            p = Vector(bl_points[i])
            if i == 0:
                t = (Vector(bl_points[1]) - p).normalized()
            elif i == n - 1:
                t = (p - Vector(bl_points[-2])).normalized()
            else:
                t = (Vector(bl_points[i + 1]) - Vector(bl_points[i - 1])).normalized()
            if prev_n is None:
                up = Vector((0.0, 0.0, 1.0)) if abs(t.z) < 0.92 else Vector((1.0, 0.0, 0.0))
                n_vec = t.cross(up).normalized()
                b_vec = t.cross(n_vec).normalized()
            else:
                rot_q = prev_t.rotation_difference(t)
                n_vec = (rot_q @ prev_n).normalized()
                n_vec = (n_vec - t * n_vec.dot(t)).normalized()
                b_vec = t.cross(n_vec).normalized()
            prev_n = n_vec
            prev_t = t
            ring = []
            for si in range(sides):
                ang = 2.0 * math.pi * si / sides
                ring.append(bm.verts.new(p + (n_vec * math.cos(ang) + b_vec * math.sin(ang)) * radius))
            rings.append(ring)
        for i in range(n - 1):
            for si in range(sides):
                ns = (si + 1) % sides
                bm.faces.new((rings[i][si], rings[i + 1][si], rings[i + 1][ns], rings[i][ns]))
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def _collect_all_meshes(self, node):
        out = []
        for ch in node.children:
            if ch.type == "MESH":
                out.append(ch)
            elif ch.type == "EMPTY":
                out.extend(self._collect_all_meshes(ch))
        return out

    def _join_objects(self, objs, target_name, parent_node):
        if not objs:
            return None
        bpy.context.view_layer.update()
        inv_parent = parent_node.matrix_world.inverted()
        for o in objs:
            rel_mat = inv_parent @ o.matrix_world.copy()
            o.parent = None
            o.matrix_world = rel_mat
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = target_name
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        joined.parent = parent_node
        joined.matrix_parent_inverse = Matrix.Identity(4)
        joined.location = (0.0, 0.0, 0.0)
        return joined

    def finalize_and_export(self, out_path, prefix, cube_size=1.0):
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

        bpy.context.view_layer.update()
        by_mat = {}
        for obj in self._collect_all_meshes(self.root):
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_mat.setdefault(mname, []).append(obj)
        for mname, mobjs in by_mat.items():
            self._join_objects(mobjs, f"{prefix}_{mname}", self.root)

        os.makedirs(os.path.dirname(out_path), exist_ok=True)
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
        return verify_glb_binary(out_path, self.part_count)


def verify_glb_binary(glb_path, part_count):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {glb_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {glb_path}"
    assert ds_count == 0, f"doubleSided={ds_count} in {glb_path}"
    assert part_count >= 80, f"CAD part count {part_count} below 80 benchmark in {glb_path}"
    print(f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={part_count} meshes={len(meshes)} missing_uv=0 missing_tan=0 doubleSided=0 mats={[m.get('name','') for m in mats]}")
    return {"file": os.path.basename(glb_path), "parts": part_count, "meshes": len(meshes)}


def exterior_mats(b):
    return {
        "concrete_wall": b.make_mat("concrete_wall", (0.28, 0.29, 0.28, 1.0), metallic=0.02, roughness=0.86),
        "concrete_dark": b.make_mat("concrete_dark", (0.17, 0.18, 0.18, 1.0), metallic=0.04, roughness=0.90),
        "forged_steel": b.make_mat("forged_steel", (0.14, 0.16, 0.17, 1.0), metallic=0.72, roughness=0.52),
        "rusted_iron": b.make_mat("rusted_iron", (0.24, 0.13, 0.09, 1.0), metallic=0.62, roughness=0.68),
        "barbed_wire": b.make_mat("barbed_wire", (0.34, 0.36, 0.38, 1.0), metallic=0.85, roughness=0.42),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.52),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.72, 0.48, 0.05, 1.0), metallic=0.08, roughness=0.50),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.10, 0.09, 1.0), metallic=0.12, roughness=0.40),
        "plaque_pad": b.make_mat("plaque_pad", (0.09, 0.11, 0.10, 1.0), metallic=0.28, roughness=0.55),
        "glass_window": b.make_mat("glass_window", (0.45, 0.56, 0.62, 1.0), metallic=0.10, roughness=0.16, alpha=0.85),
        "beacon_red": b.make_mat("beacon_red", (0.95, 0.15, 0.12, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.16, 0.12, 1.0), emission_strength=3.2),
        "lamp_lens": b.make_mat("lamp_lens", (0.92, 0.96, 1.0, 1.0), metallic=0.05, roughness=0.12, emission=(0.85, 0.93, 1.0, 1.0), emission_strength=2.5),
    }


def _add_barbed_crown(b, m, x0, x1, y_base, z_center, tag="Seg"):
    # 3 Y-brackets along span + 6 horizontal barbed wires + helical concertina razor coils
    bx_list = [x0 + 0.35, (x0 + x1) * 0.5, x1 - 0.35]
    for bi, bx in enumerate(bx_list):
        b.add_box(f"YBasePlate_{tag}_{bi}", (0.18, 0.025, 0.32), g2b(bx, y_base + 0.012, z_center), m["rusted_iron"], bevel=0.002)
        for hb_z in (-0.11, 0.11):
            b.add_hex_bolt(f"YBaseBolt_{tag}_{bi}_{int(hb_z*100)}", 0.016, 0.030, g2b(bx, y_base + 0.028, z_center + hb_z), m["forged_steel"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"YStem_{tag}_{bi}", (0.065, 0.24, 0.065), g2b(bx, y_base + 0.13, z_center), m["forged_steel"], bevel=0.002)
        for side_s in (-1.0, 1.0):
            ang_x = side_s * 36.0
            b.add_box(f"YArm_{tag}_{bi}_{int(side_s)}", (0.048, 0.88, 0.048), g2b(bx, y_base + 0.56, z_center + side_s * 0.26), m["forged_steel"], rot=rot_g2b(ang_x, 0.0, 0.0), bevel=0.002)
    span_len = x1 - x0
    cx = (x0 + x1) * 0.5
    for side_s in (-1.0, 1.0):
        for si in range(3):
            frac = 0.38 + si * 0.28
            wy = y_base + 0.24 + frac * 0.68
            wz = z_center + side_s * (0.05 + frac * 0.44)
            b.add_cyl(f"BarbStrand_{tag}_{int(side_s)}_{si}", 0.009, span_len, g2b(cx, wy, wz), m["barbed_wire"], rot=(0.0, math.pi * 0.5, 0.0), verts=6, bevel=0.0)
            for k in range(5):
                kx = x0 + 0.35 + k * ((span_len - 0.70) / 4.0)
                b.add_box(f"BarbSpurA_{tag}_{int(side_s)}_{si}_{k}", (0.018, 0.055, 0.014), g2b(kx, wy, wz), m["rusted_iron"], rot=rot_g2b(45.0, 0.0, 35.0), bevel=0.0)
    # Continuous coiled concertina razor-wire helix nested inside Y-cradle
    coil_pts = []
    steps = 72
    turns = 9.0
    coil_r = 0.31
    for i in range(steps + 1):
        t = float(i) / float(steps)
        px = x0 + 0.06 + t * (span_len - 0.12)
        ang = t * turns * 2.0 * math.pi
        py = y_base + 0.76 + math.sin(ang) * coil_r
        pz = z_center + math.cos(ang) * coil_r
        coil_pts.append(g2b(px, py, pz))
    b.add_swept_tube(f"ConcertinaCoil_{tag}", coil_pts, 0.011, m["barbed_wire"], sides=6)


# ==============================================================================
# 1. po2_concrete_wall_segment.glb (4.0m W x 5.5m H + 1.4m barbed/concertina)
# ==============================================================================
def build_po2_wall_segment():
    b = CADBuilder("PO2ConcreteWallSegment")
    m = exterior_mats(b)

    # Stepped foundation plinth + core slab (4.0m W x 5.5m H)
    b.add_box("WallPlinthFoot", (4.02, 0.42, 0.52), g2b(0.0, 0.21, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("WallCoreSlab", (3.76, 4.92, 0.24), g2b(0.12, 2.84, 0.0), m["concrete_wall"], bevel=0.005)
    b.add_box("WallMidRib", (3.78, 0.18, 0.32), g2b(0.12, 2.84, 0.0), m["concrete_dark"], bevel=0.004)
    b.add_box("WallCopingCap", (4.02, 0.22, 0.44), g2b(0.0, 5.41, 0.0), m["concrete_dark"], bevel=0.008)

    # Authentic Soviet PO-2 diamond-relief coffers on both +Z and -Z faces (4 cols x 4 rows)
    for col_i in range(4):
        dx = -1.28 + col_i * 0.92
        for row_i in range(4):
            dy = 0.98 + row_i * 1.18
            if abs(dy - 2.84) < 0.22:
                dy += 0.16 if dy > 2.84 else -0.16
            for z_dir in (-1.0, 1.0):
                b.add_box(f"PO2Diamond_{col_i}_{row_i}_{int(z_dir)}", (0.50, 0.50, 0.08), g2b(dx, dy, z_dir * 0.145), m["concrete_wall"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.008)
                b.add_box(f"PO2DiamondPeak_{col_i}_{row_i}_{int(z_dir)}", (0.24, 0.24, 0.05), g2b(dx, dy, z_dir * 0.185), m["concrete_dark"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.005)

    # Heavy vertical reinforced concrete buttress pilaster at X = -1.86m w/ steel clamp bands
    b.add_box("ButtressPierBase", (0.56, 0.52, 0.68), g2b(-1.86, 0.26, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("ButtressPierShaft", (0.44, 5.56, 0.54), g2b(-1.86, 2.78, 0.0), m["concrete_dark"], bevel=0.006)
    for sy in (1.15, 3.20, 4.95):
        b.add_box(f"PierSteelStrap_{int(sy*100)}", (0.48, 0.09, 0.58), g2b(-1.86, sy, 0.0), m["rusted_iron"], bevel=0.002)
        for bz in (-0.20, 0.20):
            b.add_hex_bolt(f"PierStrapBolt_{int(sy*100)}_{int(bz*100)}", 0.018, 0.024, g2b(-1.615, sy, bz), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    _add_barbed_crown(b, m, -1.90, 1.90, 5.52, 0.0, tag="PO2")
    return b.finalize_and_export(os.path.join(OUT_DIR, "po2_concrete_wall_segment.glb"), "PO2WallSeg", cube_size=1.2)


# ==============================================================================
# 2. po2_concrete_wall_corner.glb (Corner Bastion Pier + Barbed/Concertina Crown)
# ==============================================================================
def build_po2_wall_corner():
    b = CADBuilder("PO2ConcreteWallCorner")
    m = exterior_mats(b)

    b.add_box("CornerPlinthA", (1.36, 0.46, 1.36), g2b(0.0, 0.23, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("CornerPlinthB", (1.18, 0.30, 1.18), g2b(0.0, 0.61, 0.0), m["concrete_wall"], bevel=0.006)
    b.add_box("CornerShaftCore", (0.96, 5.65, 0.96), g2b(0.0, 2.825, 0.0), m["concrete_wall"], bevel=0.010)
    b.add_box("CornerShaftChamfer", (0.86, 5.50, 0.86), g2b(0.0, 2.80, 0.0), m["concrete_dark"], rot=rot_g2b(0.0, 45.0, 0.0), bevel=0.008)
    b.add_box("CornerCapSlab", (1.28, 0.26, 1.28), g2b(0.0, 5.64, 0.0), m["concrete_dark"], bevel=0.008)

    for sy in (1.20, 2.65, 4.10, 5.25):
        b.add_box(f"CornerSteelCollar_{int(sy*100)}", (1.02, 0.11, 1.02), g2b(0.0, sy, 0.0), m["rusted_iron"], bevel=0.002)
        for sx in (-0.36, 0.0, 0.36):
            for sz in (-0.52, 0.52):
                b.add_hex_bolt(f"CornerBoltZ_{int(sy*100)}_{int(sx*100)}_{int(sz*100)}", 0.016, 0.022, g2b(sx, sy, sz), m["forged_steel"])
                b.add_hex_bolt(f"CornerBoltX_{int(sy*100)}_{int(sx*100)}_{int(sz*100)}", 0.016, 0.022, g2b(sz, sy, sx), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    # Corner angled Y-brackets + wrap-around razor wire + corner armor ribs + crimson perimeter strobe bracket
    for sx_a in (-0.49, 0.49):
        for sz_a in (-0.49, 0.49):
            b.add_box(f"CornerAngleArmor_{int(sx_a*100)}_{int(sz_a*100)}", (0.12, 5.15, 0.12), g2b(sx_a, 2.95, sz_a), m["forged_steel"], bevel=0.002)
            for ry_b in (0.95, 1.85, 3.35, 4.75):
                b.add_hex_bolt(f"CornerArmorBoltX_{int(sx_a*100)}_{int(sz_a*100)}_{int(ry_b*100)}", 0.016, 0.022, g2b(sx_a + (0.065 if sx_a > 0 else -0.065), ry_b, sz_a), m["rusted_iron"], rot=(0.0, math.pi * 0.5, 0.0))
                b.add_hex_bolt(f"CornerArmorBoltZ_{int(sx_a*100)}_{int(sz_a*100)}_{int(ry_b*100)}", 0.016, 0.022, g2b(sx_a, ry_b, sz_a + (0.065 if sz_a > 0 else -0.065)), m["rusted_iron"])
    for ang_y in (0.0, 90.0, 180.0, 270.0):
        rad = math.radians(ang_y)
        ox = math.cos(rad) * 0.44
        oz = math.sin(rad) * 0.44
        b.add_box(f"CornerYArmOut_{int(ang_y)}", (0.055, 0.92, 0.055), g2b(ox * 1.35, 6.18, oz * 1.35), m["forged_steel"], rot=rot_g2b(-oz * 55.0, ang_y, ox * 55.0), bevel=0.002)
        b.add_box(f"CornerYArmIn_{int(ang_y)}", (0.048, 0.68, 0.048), g2b(-ox * 0.65, 6.08, -oz * 0.65), m["forged_steel"], rot=rot_g2b(oz * 42.0, ang_y, -ox * 42.0), bevel=0.002)
    for ri in range(3):
        ry = 5.95 + ri * 0.28
        rr = 0.58 + ri * 0.08
        b.add_torus(f"CornerWireLoop_{ri}", rr, 0.012, g2b(0.0, ry, 0.0), m["barbed_wire"], major_segs=24, minor_segs=6)
        for bi_c in range(4):
            ba = bi_c * math.pi * 0.5 + ri * 0.35
            b.add_box(f"CornerBarbSpur_{ri}_{bi_c}", (0.02, 0.06, 0.02), g2b(math.cos(ba) * rr, ry, math.sin(ba) * rr), m["rusted_iron"], rot=rot_g2b(40.0, 0.0, 35.0), bevel=0.0)
    b.add_torus("CornerConcertinaRing", 0.52, 0.016, g2b(0.0, 6.42, 0.0), m["barbed_wire"], rot=rot_g2b(18.0, 0.0, 12.0), major_segs=28, minor_segs=6)
    b.add_cyl("CornerBeaconMast", 0.032, 0.95, g2b(0.0, 6.22, 0.0), m["forged_steel"], verts=12)
    b.add_cyl("CornerBeaconGlobe", 0.075, 0.14, g2b(0.0, 6.72, 0.0), m["beacon_red"], verts=16)
    b.add_torus("CornerBeaconCage", 0.105, 0.009, g2b(0.0, 6.74, 0.0), m["forged_steel"], major_segs=16, minor_segs=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "po2_concrete_wall_corner.glb"), "PO2WallCorner", cube_size=1.2)


# ==============================================================================
# 3. soviet_guard_watchtower.glb (14.5m Concrete & Steel Watchtower)
# ==============================================================================
def build_soviet_guard_watchtower():
    b = CADBuilder("SovietGuardWatchtower")
    m = exterior_mats(b)

    # 4 Battered Reinforced Concrete Foundation Pads & Tapered Legs (Y = 0..8.80m)
    b.add_box("TowerBaseSlab", (4.20, 0.28, 4.20), g2b(0.0, 0.14, 0.0), m["concrete_dark"], bevel=0.008)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_box(f"LegPad_{int(sx)}_{int(sz)}", (0.72, 0.44, 0.72), g2b(sx * 1.56, 0.36, sz * 1.56), m["concrete_dark"], bevel=0.006)
            b.add_box(f"TowerLeg_{int(sx)}_{int(sz)}", (0.34, 8.80, 0.34), g2b(sx * 1.38, 4.45, sz * 1.38), m["concrete_wall"], rot=rot_g2b(sz * 2.4, 0.0, -sx * 2.4), bevel=0.005)
            b.add_box(f"LegCapGusset_{int(sx)}_{int(sz)}", (0.48, 0.38, 0.48), g2b(sx * 1.24, 8.65, sz * 1.24), m["rusted_iron"], bevel=0.003)

    # Horizontal Steel Cross-Bracing Tiers (Y = 3.0m, 5.8m)
    for ty, half_span in ((3.0, 1.44), (5.8, 1.34)):
        b.add_box(f"BraceN_{int(ty*10)}", (half_span * 2.0, 0.16, 0.16), g2b(0.0, ty, -half_span), m["forged_steel"], bevel=0.002)
        b.add_box(f"BraceS_{int(ty*10)}", (half_span * 2.0, 0.16, 0.16), g2b(0.0, ty, half_span), m["forged_steel"], bevel=0.002)
        b.add_box(f"BraceW_{int(ty*10)}", (0.16, 0.16, half_span * 2.0), g2b(-half_span, ty, 0.0), m["forged_steel"], bevel=0.002)
        b.add_box(f"BraceE_{int(ty*10)}", (0.16, 0.16, half_span * 2.0), g2b(half_span, ty, 0.0), m["forged_steel"], bevel=0.002)

    # Exterior Steel Access Ladder w/ Safety Hoop Cage (Back -Z side)
    for lx in (-0.24, 0.24):
        b.add_cyl(f"LadderRail_{int(lx*100)}", 0.022, 9.65, g2b(lx, 4.90, -1.58), m["forged_steel"], verts=10)
    for ri in range(22):
        b.add_cyl(f"LadderRung_{ri}", 0.013, 0.48, g2b(0.0, 0.45 + ri * 0.42, -1.58), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=8)
    for hi in range(7):
        hy = 2.40 + hi * 1.05
        b.add_torus(f"LadderCageHoop_{hi}", 0.38, 0.014, g2b(0.0, hy, -1.86), m["rusted_iron"], major_segs=18, minor_segs=6)
    for ci in range(4):
        ang = math.radians(150.0 + ci * 20.0)
        b.add_cyl(f"LadderCageBar_{ci}", 0.012, 6.60, g2b(math.cos(ang) * 0.38, 5.65, -1.86 + math.sin(ang) * 0.38), m["rusted_iron"], verts=8)

    # Catwalk Balcony Deck & Safety Handrails (Y = 8.80m)
    b.add_box("BalconyDeckSlab", (3.65, 0.24, 3.65), g2b(0.0, 8.88, 0.0), m["concrete_dark"], bevel=0.006)
    for s_tag, pos_x, pos_z, sx, sz in (
        ("N", 0.0, -1.76, 3.55, 0.04),
        ("S", 0.0, 1.76, 3.55, 0.04),
        ("W", -1.76, 0.0, 0.04, 3.55),
        ("E", 1.76, 0.0, 0.04, 3.55),
    ):
        b.add_box(f"RailTop_{s_tag}", (sx, 0.045, sz), g2b(pos_x, 10.02, pos_z), m["hazard_yellow"], bevel=0.002)
        b.add_box(f"RailMid_{s_tag}", (sx, 0.036, sz), g2b(pos_x, 9.52, pos_z), m["forged_steel"], bevel=0.002)
        b.add_box(f"KickPlate_{s_tag}", (sx, 0.14, sz), g2b(pos_x, 9.07, pos_z), m["rusted_iron"], bevel=0.002)
    for px in (-1.76, 0.0, 1.76):
        for pz in (-1.76, 1.76):
            b.add_cyl(f"RailPostA_{int(px*10)}_{int(pz*10)}", 0.026, 1.06, g2b(px, 9.51, pz), m["forged_steel"], verts=10)
    for pz in (-0.88, 0.88):
        for px in (-1.76, 1.76):
            b.add_cyl(f"RailPostB_{int(px*10)}_{int(pz*10)}", 0.026, 1.06, g2b(px, 9.51, pz), m["forged_steel"], verts=10)

    # Armored Guard Cabin (2.56m x 2.56m x 2.50m) + Windows + Overhang Roof
    b.add_box("CabinLowerSkirt", (2.56, 1.15, 2.56), g2b(0.0, 9.58, 0.0), m["enamel_olive"], bevel=0.005)
    for cx in (-1.18, 1.18):
        for cz in (-1.18, 1.18):
            b.add_box(f"CabinCornerPost_{int(cx*10)}_{int(cz*10)}", (0.24, 2.50, 0.24), g2b(cx, 10.25, cz), m["forged_steel"], bevel=0.003)
    for side_ang in (0.0, 90.0, 180.0, 270.0):
        rad = math.radians(side_ang)
        nx, nz = math.sin(rad), math.cos(rad)
        b.add_box(f"CabinWinGlass_{int(side_ang)}", (2.10 if abs(nx) < 0.5 else 0.04, 0.92, 0.04 if abs(nx) < 0.5 else 2.10), g2b(nx * 1.22, 10.62, nz * 1.22), m["glass_window"], bevel=0.002)
        b.add_box(f"CabinWinMullion_{int(side_ang)}", (0.06, 0.94, 0.08), g2b(nx * 1.24, 10.62, nz * 1.24), m["forged_steel"], bevel=0.002)
    b.add_box("CabinHeaderBeam", (2.64, 0.38, 2.64), g2b(0.0, 11.28, 0.0), m["concrete_dark"], bevel=0.005)
    b.add_box("CabinPlaquePad", (1.28, 0.24, 0.03), g2b(0.0, 9.88, 1.30), m["plaque_pad"], bevel=0.002)
    b.add_box("CabinRoofSlab", (3.35, 0.22, 3.35), g2b(0.0, 11.58, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("CabinRoofTrim", (3.42, 0.08, 3.42), g2b(0.0, 11.68, 0.0), m["rusted_iron"], bevel=0.003)

    # Searchlight Yoke Housing (Y = 12.25m, +Z forward) + Loudspeaker + Top Beacon Mast (Y = 14.5m)
    b.add_cyl("SearchlightPedestal", 0.16, 0.36, g2b(0.0, 11.88, 0.55), m["forged_steel"], verts=18)
    b.add_box("SearchlightYokeL", (0.05, 0.42, 0.08), g2b(-0.26, 12.18, 0.55), m["forged_steel"], bevel=0.002)
    b.add_box("SearchlightYokeR", (0.05, 0.42, 0.08), g2b(0.26, 12.18, 0.55), m["forged_steel"], bevel=0.002)
    b.add_cyl("SearchlightDrum", 0.24, 0.46, g2b(0.0, 12.28, 0.62), m["enamel_olive"], rot=(math.pi * 0.5 + 0.22, 0.0, 0.0), verts=24)
    b.add_cyl("SearchlightLens", 0.21, 0.04, g2b(0.0, 12.23, 0.84), m["lamp_lens"], rot=(math.pi * 0.5 + 0.22, 0.0, 0.0), verts=24)
    b.add_cyl("SpeakerMast", 0.035, 0.65, g2b(-0.95, 11.98, 0.95), m["forged_steel"], verts=12)
    b.add_cone("SpeakerHorn", 0.16, 0.05, 0.28, g2b(-0.95, 12.26, 1.08), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    b.add_cyl("AntennaMastBase", 0.09, 0.24, g2b(0.0, 11.82, -0.55), m["forged_steel"], verts=16)
    b.add_cyl("AntennaMastPole", 0.038, 2.55, g2b(0.0, 13.10, -0.55), m["forged_steel"], verts=12)
    b.add_cyl("WatchBeaconCageBase", 0.12, 0.08, g2b(0.0, 14.34, -0.55), m["rusted_iron"], verts=16)
    b.add_cyl("WatchBeaconGlobe", 0.085, 0.16, g2b(0.0, 14.44, -0.55), m["beacon_red"], verts=16)
    b.add_torus("WatchBeaconCageRing", 0.115, 0.009, g2b(0.0, 14.46, -0.55), m["forged_steel"], major_segs=18, minor_segs=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_guard_watchtower.glb"), "GuardWatchtower", cube_size=1.2)


# ==============================================================================
# 4. vt2_vent_stack_crown.glb (RBMK-1000 VT-2 Chimney Steel Truss Collar & Crown)
# ==============================================================================
def build_vt2_vent_stack_crown():
    b = CADBuilder("VT2VentStackCrown")
    m = exterior_mats(b)

    # 3 Circular Structural Gallery Rings (Y = 0, 12, 24m around chimney R=4.6..5.2m)
    ring_specs = [
        (0.0, 5.15, "Bot"),
        (12.0, 4.85, "Mid"),
        (24.0, 4.55, "Top"),
    ]
    for ry, r_rad, rtag in ring_specs:
        b.add_torus(f"GalleryDeckRing_{rtag}", r_rad, 0.16, g2b(0.0, ry, 0.0), m["forged_steel"], major_segs=36, minor_segs=8)
        b.add_torus(f"GalleryHandrail_{rtag}", r_rad + 0.12, 0.035, g2b(0.0, ry + 1.05, 0.0), m["rusted_iron"], major_segs=36, minor_segs=6)
        b.add_torus(f"GalleryMidrail_{rtag}", r_rad + 0.12, 0.028, g2b(0.0, ry + 0.54, 0.0), m["forged_steel"], major_segs=36, minor_segs=6)
        for si in range(12):
            ang = 2.0 * math.pi * si / 12.0
            sx, sz = math.cos(ang), math.sin(ang)
            b.add_cyl(f"GalleryPost_{rtag}_{si}", 0.035, 1.08, g2b(sx * (r_rad + 0.12), ry + 0.54, sz * (r_rad + 0.12)), m["forged_steel"], verts=8)
            b.add_box(f"RadialBracket_{rtag}_{si}", (0.18, 0.18, 0.95), g2b(sx * (r_rad - 0.38), ry - 0.05, sz * (r_rad - 0.38)), m["rusted_iron"], rot=(0.0, -ang, 0.0), bevel=0.002)

    # 12 Vertical Lattice Truss Ribs + Diagonal Struts + Collar Bands (Y = -4.0..26.5m)
    for vi in range(12):
        ang = 2.0 * math.pi * vi / 12.0
        ang_next = 2.0 * math.pi * ((vi + 1) % 12) / 12.0
        sx, sz = math.cos(ang), math.sin(ang)
        nx, nz = math.cos(ang_next), math.sin(ang_next)
        b.add_cyl(f"LatticeVertRib_{vi}", 0.075, 30.5, g2b(sx * 4.85, 11.25, sz * 4.85), m["forged_steel"], verts=10)
        b.add_box(f"LatticeCollar_{vi}", (0.28, 0.36, 0.28), g2b(sx * 4.85, 25.2, sz * 4.85), m["alarm_red"], bevel=0.003)
        for ty_b in (6.0, 18.0):
            p0 = g2b(sx * 4.85, ty_b - 5.5, sz * 4.85)
            p1 = g2b(nx * 4.85, ty_b + 5.5, nz * 4.85)
            b.add_swept_tube(f"LatticeDiag_{vi}_{int(ty_b)}", [p0, p1], 0.042, m["forged_steel"], sides=6)

    # 8 Caged Aviation Warning Beacons around Upper Gallery (Y = 25.25m)
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        bx, bz = math.cos(ang) * 4.72, math.sin(ang) * 4.72
        b.add_cyl(f"StackBeaconArm_{bi}", 0.04, 0.45, g2b(bx, 25.0, bz), m["forged_steel"], verts=10)
        b.add_cyl(f"StackBeaconGlobe_{bi}", 0.13, 0.24, g2b(bx, 25.32, bz), m["beacon_red"], verts=14)
        b.add_torus(f"StackBeaconCage_{bi}", 0.16, 0.014, g2b(bx, 25.34, bz), m["forged_steel"], major_segs=14, minor_segs=6)

    # Top Flared Exhaust Diffuser Collar & 4 Tall Lightning Arrestor Rods
    b.add_torus("StackTopDiffuserRim", 4.18, 0.22, g2b(0.0, 27.2, 0.0), m["alarm_red"], major_segs=36, minor_segs=10)
    for li in range(4):
        ang = 2.0 * math.pi * li / 4.0
        lx, lz = math.cos(ang) * 4.45, math.sin(ang) * 4.45
        b.add_cyl(f"LightningRodBase_{li}", 0.08, 1.40, g2b(lx, 26.8, lz), m["forged_steel"], verts=10)
        b.add_cone(f"LightningRodSpike_{li}", 0.045, 0.008, 4.20, g2b(lx, 29.4, lz), m["barbed_wire"], verts=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "vt2_vent_stack_crown.glb"), "VT2Crown", cube_size=2.0)


def main():
    results = [
        build_po2_wall_segment(),
        build_po2_wall_corner(),
        build_soviet_guard_watchtower(),
        build_vt2_vent_stack_crown(),
    ]
    print(f"[FORGE-EXTERIOR-PERIMETER] Forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
