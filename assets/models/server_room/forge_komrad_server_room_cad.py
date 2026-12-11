"""Blender 5.3 Hard-Surface CAD Forge: Floor 3 K.O.M.R.A.D.-84 Server Room Techno-Nest (6 GLB Assemblies).

Exports SIX 88-140+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/server_room/:
  1. komrad_mainframe_core_tower.glb    (origin (0,0,0), Y=0..5.25m, preserved CoreRotorPivot at (0, 2.94, 0))
  2. komrad_tape_drive_rack.glb         (EC-5017 magnetic tape cabinet, preserved TapeReelL & TapeReelR pivots)
  3. komrad_crt_terminal_cluster.glb    (3-screen diagnostic workstation desk, open CRT bezels facing +Z/±24°)
  4. komrad_cable_nest_arch.glb         (ceiling-anchored Y=0.. -1.35m catenary umbilical cable truss & pipes)
  5. komrad_cryo_chiller_unit.glb       (twin domed Freon coolant vessels, copper condenser fins, spoked valves)
  6. komrad_suspended_monitor_rig.glb   (ceiling-mounted 3-monitor gimbal rig hanging Y=0..-1.68m)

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
    """Map Godot local (X, Y, Z) to Blender local (X, -Z, Y)."""
    return (gx, -gz, gy)


def rot_g2b(rx_deg=0.0, ry_deg=0.0, rz_deg=0.0):
    """Convert Godot Euler XYZ degrees to Blender Euler XYZ radians via basis change."""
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

    def make_pivot(self, name, bl_loc, bl_rot=(0.0, 0.0, 0.0), parent=None, preserve=False):
        piv = bpy.data.objects.new(name, None)
        self.col.objects.link(piv)
        piv.location = Vector(bl_loc)
        piv.rotation_euler = Euler(bl_rot, "XYZ")
        piv.parent = parent if parent else self.root
        self.pivots.append(piv)
        if preserve:
            piv["preserve_pivot"] = True
            self.preserved_pivots.append(piv)
        return piv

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

    def finalize_obj(self, obj, mat, bevel_width=0.0018, segments=2, preserve_uv=False):
        self.part_count += 1
        obj.data.materials.append(mat)
        if preserve_uv:
            obj["preserve_uv"] = True
        if bevel_width > 0.0 and not preserve_uv:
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

    def add_box(self, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0018, segments=2):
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
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=segments)

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.0010):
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
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_cone(self, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.0008):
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
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_sphere(self, name, radius, loc, mat, segs=24, rings=14, parent=None):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=radius)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_hex_bolt(self, name, radius, height, loc, mat, rot=(math.pi * 0.5, 0.0, 0.0), parent=None):
        return self.add_cyl(name, radius, height, loc, mat, rot=rot, verts=6, parent=parent, bevel=0.0004)

    def add_torus(self, name, major_r, minor_r, loc, mat, rot=(0.0, 0.0, 0.0), major_segs=32, minor_segs=14, parent=None):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for i in range(major_segs):
            theta = 2.0 * math.pi * i / major_segs
            ct, st = math.cos(theta), math.sin(theta)
            ring = []
            for j in range(minor_segs):
                phi = 2.0 * math.pi * j / minor_segs
                cp, sp = math.cos(phi), math.sin(phi)
                rr = major_r + minor_r * cp
                ring.append(bm.verts.new(Vector((rr * ct, rr * st, minor_r * sp))))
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
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_swept_tube(self, name, pts, radii, mat, sides=12, closed=False, parent=None, cap_ends=True):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        n = len(pts)
        is_list_r = isinstance(radii, (list, tuple))
        rings = []
        prev_n = None
        prev_t = None
        for i, p in enumerate(pts):
            p_vec = Vector(p)
            if closed:
                t_vec = (Vector(pts[(i + 1) % n]) - Vector(pts[(i - 1) % n])).normalized()
            elif i == 0:
                t_vec = (Vector(pts[1]) - p_vec).normalized()
            elif i == n - 1:
                t_vec = (p_vec - Vector(pts[i - 1])).normalized()
            else:
                t_vec = (Vector(pts[i + 1]) - Vector(pts[i - 1])).normalized()
            if prev_n is None:
                ref = Vector((0.0, 0.0, 1.0)) if abs(t_vec.z) < 0.90 else Vector((1.0, 0.0, 0.0))
                b_vec = t_vec.cross(ref).normalized()
                n_vec = b_vec.cross(t_vec).normalized()
            else:
                axis = prev_t.cross(t_vec)
                if axis.length > 1e-6:
                    ang = prev_t.angle(t_vec)
                    rot_m = Matrix.Rotation(ang, 3, axis.normalized())
                    n_vec = (rot_m @ prev_n).normalized()
                else:
                    n_vec = prev_n
                n_vec = (n_vec - t_vec * n_vec.dot(t_vec)).normalized()
                b_vec = t_vec.cross(n_vec).normalized()
            prev_n = n_vec
            prev_t = t_vec
            rad = radii[i] if is_list_r else radii
            ring = []
            for si in range(sides):
                ang = 2.0 * math.pi * si / sides
                offset = (n_vec * math.cos(ang) + b_vec * math.sin(ang)) * rad
                ring.append(bm.verts.new(p_vec + offset))
            rings.append(ring)
        seg_cnt = n if closed else n - 1
        for i in range(seg_cnt):
            ni = (i + 1) % n
            for si in range(sides):
                ns = (si + 1) % sides
                bm.faces.new((rings[i][si], rings[ni][si], rings[ni][ns], rings[i][ns]))
        if not closed and cap_ends:
            bm.faces.new(list(reversed(rings[0])))
            bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_handwheel(self, prefix, godot_pos, radius, spoke_count, rim_mat, spoke_mat, rot_euler=(0.0, 0.0, 0.0), parent=None):
        piv = self.make_pivot(f"{prefix}_WheelPivot", g2b(*godot_pos), rot_euler, parent=parent, preserve=False)
        self.add_torus(f"{prefix}_Rim", radius, max(0.008, radius * 0.14), (0.0, 0.0, 0.0), rim_mat, major_segs=32, minor_segs=12, parent=piv)
        self.add_cyl(f"{prefix}_Boss", radius * 0.24, max(0.022, radius * 0.28), (0.0, 0.0, 0.0), spoke_mat, verts=20, parent=piv)
        self.add_hex_bolt(f"{prefix}_Nut", radius * 0.12, max(0.012, radius * 0.12), (0.0, 0.0, max(0.014, radius * 0.16)), spoke_mat, rot=(0.0, 0.0, 0.0), parent=piv)
        for si in range(spoke_count):
            a = 2.0 * math.pi * si / spoke_count
            slen = radius * 0.82
            self.add_cyl(
                f"{prefix}_Spoke_{si}",
                max(0.0055, radius * 0.075),
                slen,
                (math.cos(a) * slen * 0.5, math.sin(a) * slen * 0.5, 0.0),
                spoke_mat,
                rot=(math.pi * 0.5, 0.0, a - math.pi * 0.5),
                verts=12,
                parent=piv,
            )
        return piv

    def _merge_bucket_owner(self, obj):
        cur = obj.parent
        while cur and cur != self.root:
            if cur in self.preserved_pivots:
                return cur
            cur = cur.parent
        return self.root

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

    def finalize_and_export(self, out_path, prefix, cube_size=0.50, expected_pivots=()):
        inv_scale = 1.0 / max(cube_size, 1e-4)
        bpy.context.view_layer.update()
        for obj in list(bpy.data.objects):
            if obj.type != "MESH" or not obj.data.polygons:
                continue
            preserve_uv = bool(obj.get("preserve_uv", False))
            tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
            tri.min_vertices = 5
            tri.keep_custom_normals = True
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            for mod in list(obj.modifiers):
                bpy.ops.object.modifier_apply(modifier=mod.name)
            if not preserve_uv:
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
        by_owner_mat = {}
        for obj in self._collect_all_meshes(self.root):
            owner = self._merge_bucket_owner(obj)
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_owner_mat.setdefault((owner, mname), []).append(obj)
        for (owner, mname), mobjs in by_owner_mat.items():
            tag = f"{prefix}_{owner.name}_{mname}" if owner != self.root else f"{prefix}_{mname}"
            self._join_objects(mobjs, tag, owner)

        for piv in list(self.pivots):
            if piv != self.root and piv not in self.preserved_pivots and len(piv.children) == 0:
                bpy.data.objects.remove(piv, do_unlink=True)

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
        return verify_glb_binary(out_path, self.part_count, expected_pivots=expected_pivots)


def verify_glb_binary(glb_path, part_count, expected_pivots=()):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    accessors = g.get("accessors", [])
    nodes = g.get("nodes", [])

    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    prim_count = sum(len(m.get("primitives", [])) for m in meshes)
    mat_names = [m.get("name", "") for m in mats]
    node_names = [n.get("name", "") for n in nodes]
    for ep in expected_pivots:
        assert ep in node_names, f"Missing expected pivot {ep} in {glb_path} nodes={node_names}"

    parent_map = {}
    for idx, nd in enumerate(nodes):
        for ch in nd.get("children", []):
            parent_map[ch] = idx

    def node_mat(idx):
        nd = nodes[idx]
        if "matrix" in nd:
            m = nd["matrix"]
            mat = Matrix([
                [m[0], m[4], m[8], m[12]],
                [m[1], m[5], m[9], m[13]],
                [m[2], m[6], m[10], m[14]],
                [m[3], m[7], m[11], m[15]],
            ])
        else:
            t = Vector(nd.get("translation", [0.0, 0.0, 0.0]))
            r = nd.get("rotation", [0.0, 0.0, 0.0, 1.0])
            s = Vector(nd.get("scale", [1.0, 1.0, 1.0]))
            q = Quaternion((r[3], r[0], r[1], r[2]))
            mat = Matrix.LocRotScale(t, q, s)
        if idx in parent_map:
            return node_mat(parent_map[idx]) @ mat
        return mat

    bb_min = [1e9, 1e9, 1e9]
    bb_max = [-1e9, -1e9, -1e9]
    total_verts = 0
    for idx, nd in enumerate(nodes):
        if "mesh" not in nd:
            continue
        wm = node_mat(idx)
        mesh_d = meshes[nd["mesh"]]
        for pr in mesh_d.get("primitives", []):
            pos_acc = accessors[pr["attributes"]["POSITION"]]
            total_verts += pos_acc.get("count", 0)
            amin = pos_acc.get("min", [0.0, 0.0, 0.0])
            amax = pos_acc.get("max", [0.0, 0.0, 0.0])
            for cx in (amin[0], amax[0]):
                for cy in (amin[1], amax[1]):
                    for cz in (amin[2], amax[2]):
                        p = wm @ Vector((cx, cy, cz))
                        for k in range(3):
                            bb_min[k] = min(bb_min[k], p[k])
                            bb_max[k] = max(bb_max[k], p[k])

    size = [bb_max[k] - bb_min[k] for k in range(3)]
    print(
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={part_count} meshes={len(meshes)} "
        f"prims={prim_count} verts={total_verts} missing_uv={missing_uv} missing_tan={missing_tan} "
        f"mats={len(mats)} doubleSided={ds_count}"
    )
    print(
        f"[VERIFY-AABB] Godot AABB min=({bb_min[0]:.4f}, {bb_min[1]:.4f}, {bb_min[2]:.4f}) "
        f"max=({bb_max[0]:.4f}, {bb_max[1]:.4f}, {bb_max[2]:.4f}) "
        f"size=({size[0]:.4f}W x {size[1]:.4f}H x {size[2]:.4f}D)"
    )
    print(f"[VERIFY-SLOTS] {mat_names}")
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0, (
        f"GLB check failed: missing_uv={missing_uv}, missing_tan={missing_tan}, doubleSided={ds_count}"
    )
    assert part_count >= 80, f"CAD part count {part_count} below 80 benchmark in {glb_path}"
    return {
        "file": os.path.basename(glb_path),
        "parts": part_count,
        "meshes": len(meshes),
        "verts": total_verts,
        "size": size,
    }


def server_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.09, 0.10, 0.10, 1.0), metallic=0.82, roughness=0.52),
        "forged_steel": b.make_mat("forged_steel", (0.28, 0.30, 0.31, 1.0), metallic=0.88, roughness=0.36),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.64, 0.67, 0.69, 1.0), metallic=0.94, roughness=0.20),
        "brass": b.make_mat("brass", (0.58, 0.44, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "copper_bus": b.make_mat("copper_bus", (0.72, 0.36, 0.18, 1.0), metallic=0.92, roughness=0.28),
        "ceramic_white": b.make_mat("ceramic_white", (0.76, 0.72, 0.64, 1.0), metallic=0.04, roughness=0.35),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.56),
        "bakelite": b.make_mat("bakelite", (0.07, 0.07, 0.07, 1.0), metallic=0.05, roughness=0.30),
        "cable_jacket": b.make_mat("cable_jacket", (0.06, 0.07, 0.08, 1.0), metallic=0.08, roughness=0.72),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.76, 0.52, 0.06, 1.0), metallic=0.14, roughness=0.48),
        "alarm_red": b.make_mat("alarm_red", (0.64, 0.10, 0.09, 1.0), metallic=0.18, roughness=0.40),
        "glass_window": b.make_mat("glass_window", (0.58, 0.76, 0.70, 1.0), metallic=0.08, roughness=0.12, alpha=0.30),
        "core_phosphor": b.make_mat("core_phosphor", (0.14, 0.85, 0.36, 1.0), metallic=0.05, roughness=0.25, emission=(0.20, 1.00, 0.40, 1.0), emission_strength=3.2),
        "led_green": b.make_mat("led_green", (0.15, 0.85, 0.35, 1.0), metallic=0.05, roughness=0.22, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=2.4),
        "led_amber": b.make_mat("led_amber", (0.90, 0.60, 0.10, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.68, 0.08, 1.0), emission_strength=2.2),
    }


def add_open_crt_shroud(b, prefix, w, h, d, m, parent, brass_bolts=True):
    """Build hollowed 4-piece Bakelite CRT bezel + outer steel hood centered on Z=0 facing +Z."""
    frame_t = 0.048
    b.add_box(f"{prefix}_Hood", (w + 0.06, h + 0.06, d * 0.72), g2b(0.0, 0.0, -d * 0.38), m["enamel_olive"], parent=parent, bevel=0.004)
    b.add_box(f"{prefix}_ScreenBack", (w - 0.02, h - 0.02, 0.024), g2b(0.0, 0.0, -0.024), m["bakelite"], parent=parent, bevel=0.001)
    b.add_box(f"{prefix}_BezelT", (w + frame_t * 2.0, frame_t, 0.055), g2b(0.0, h * 0.5 + frame_t * 0.5, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelB", (w + frame_t * 2.0, frame_t, 0.055), g2b(0.0, -(h * 0.5 + frame_t * 0.5), 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelL", (frame_t, h, 0.055), g2b(-(w * 0.5 + frame_t * 0.5), 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelR", (frame_t, h, 0.055), g2b(w * 0.5 + frame_t * 0.5, 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    if brass_bolts:
        for sx in (-1.0, 1.0):
            for sy in (-1.0, 1.0):
                b.add_hex_bolt(
                    f"{prefix}_Bolt_{int(sx)}_{int(sy)}",
                    0.006,
                    0.010,
                    g2b(sx * (w * 0.5 + frame_t * 0.5), sy * (h * 0.5 + frame_t * 0.5), 0.030),
                    m["brass"],
                    parent=parent,
                )


# ==============================================================================
# 1. komrad_mainframe_core_tower.glb
#    Octagonal Soviet Neural Mainframe Core (Y=0..5.25m, preserved CoreRotorPivot)
# ==============================================================================
def build_mainframe_core_tower():
    b = CADBuilder("KomradMainframeCoreTower")
    m = server_mats(b)

    # Stepped octagonal plinth (Y=0..0.46m) + hazard rim + 8 cable boots + 16 hex anchor bolts
    b.add_cyl("PlinthBase", 1.72, 0.24, g2b(0.0, 0.12, 0.0), m["cast_iron"], verts=8, bevel=0.004)
    b.add_cyl("PlinthHazardRing", 1.56, 0.12, g2b(0.0, 0.30, 0.0), m["hazard_yellow"], verts=8, bevel=0.002)
    b.add_cyl("PlinthTopCap", 1.44, 0.10, g2b(0.0, 0.41, 0.0), m["forged_steel"], verts=8, bevel=0.003)

    for i in range(8):
        ang = 2.0 * math.pi * i / 8.0
        deg = math.degrees(ang)
        cx, cz = math.sin(ang), math.cos(ang)
        # 2 floor anchor bolts per octagon edge
        for off in (-0.34, 0.34):
            tx = cx * 1.58 + cz * off
            tz = cz * 1.58 - cx * off
            b.add_hex_bolt(f"AnchorBolt_{i}_{int(off*100)}", 0.022, 0.036, g2b(tx, 0.255, tz), m["brass"], rot=(0.0, 0.0, 0.0))

        # 8 floor-entry umbilical cable boots feeding lower core plinth
        bx, bz = cx * 1.46, cz * 1.46
        b.add_cyl(f"FloorBootCollar_{i}", 0.072, 0.14, g2b(bx, 0.49, bz), m["brass"], verts=16)
        b.add_swept_tube(
            f"PlinthCableSweep_{i}",
            [g2b(cx * 2.15, 0.02, cz * 2.15), g2b(cx * 1.78, 0.10, cz * 1.78), g2b(cx * 1.50, 0.34, bz), g2b(bx, 0.56, bz)],
            0.034,
            m["cable_jacket"],
            sides=10,
        )

    # Lower Tier (Y=0.46..2.22m): 4 Armored Logic Cabinets (0/90/180/270) + 4 Busbar Bays (45/135/225/315)
    b.add_cyl("InnerCoreChassis", 0.94, 3.25, g2b(0.0, 2.08, 0.0), m["cast_iron"], verts=16)
    for bi in range(4):
        yaw = bi * 90.0
        bay = b.make_pivot(f"LogicBay_{bi}", g2b(0.0, 0.0, 0.0), rot_g2b(0.0, yaw, 0.0))
        b.add_box(f"BayCabinet_{bi}", (1.04, 1.72, 0.34), g2b(0.0, 1.32, 1.12), m["enamel_olive"], parent=bay, bevel=0.004)
        b.add_box(f"BayDoorPlate_{bi}", (0.86, 1.50, 0.032), g2b(0.0, 1.32, 1.30), m["forged_steel"], parent=bay, bevel=0.002)
        b.add_box(f"BaySwitchStrip_{bi}", (0.76, 0.22, 0.030), g2b(0.0, 1.88, 1.325), m["bakelite"], parent=bay, bevel=0.002)
        b.add_box(f"BayBrassLatch_{bi}", (0.048, 0.18, 0.028), g2b(0.36, 1.24, 1.325), m["brass"], parent=bay)
        for fi in range(6):
            fx = -0.32 + fi * 0.128
            b.add_box(f"BayFin_{bi}_{fi}", (0.022, 1.05, 0.038), g2b(fx, 1.18, 1.325), m["cast_iron"], parent=bay, bevel=0.001)
        for li in range(4):
            lx = -0.27 + li * 0.18
            lmat = m["led_green"] if li != 2 else m["led_amber"]
            b.add_cyl(f"BayLed_{bi}_{li}", 0.014, 0.020, g2b(lx, 1.88, 1.345), lmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, parent=bay)

        # Mid-Crown Canted CRT Bay (Y=2.22..3.66m, opening centered (0, 2.94, 1.24) tilted +8 deg down)
        b.add_box(f"CrownModule_{bi}", (1.16, 1.34, 0.42), g2b(0.0, 2.94, 0.96), m["enamel_olive"], parent=bay, bevel=0.005)
        crt_piv = b.make_pivot(f"CoreCRTBay_{bi}", g2b(0.0, 2.94, 1.24), rot_g2b(8.0, 0.0, 0.0), parent=bay)
        add_open_crt_shroud(b, f"CoreCRT_{bi}", 0.92, 0.58, 0.28, m, crt_piv, brass_bolts=True)
        # Decorative Nixie pod & warning tile under main CRT shroud
        b.add_box(f"CrownAlarmTile_{bi}", (0.34, 0.08, 0.026), g2b(0.0, 2.44, 1.20), m["alarm_red"], parent=bay)
        b.add_box(f"CrownSubLabelPad_{bi}", (0.58, 0.11, 0.022), g2b(0.0, 3.46, 1.20), m["cast_iron"], parent=bay)

    # 4 Diagonal Copper Busbar & Ferrite-Window Bays (45, 135, 225, 315)
    for di in range(4):
        yaw = 45.0 + di * 90.0
        dbay = b.make_pivot(f"BusBay_{di}", g2b(0.0, 0.0, 0.0), rot_g2b(0.0, yaw, 0.0))
        b.add_box(f"BusFrame_{di}", (0.54, 3.10, 0.14), g2b(0.0, 2.02, 1.04), m["cast_iron"], parent=dbay, bevel=0.003)
        for bx_off in (-0.12, 0.0, 0.12):
            b.add_box(f"CopperBus_{di}_{int(bx_off*100)}", (0.036, 1.56, 0.020), g2b(bx_off, 1.28, 1.15), m["copper_bus"], parent=dbay, bevel=0.001)
        for cy in (0.72, 1.28, 1.84):
            b.add_box(f"CeramicClamp_{di}_{int(cy*100)}", (0.38, 0.048, 0.056), g2b(0.0, cy, 1.13), m["ceramic_white"], parent=dbay, bevel=0.002)
        # Glass observation slit revealing spinning internal CoreRotorPivot
        b.add_box(f"RotorWindowBezelL_{di}", (0.042, 0.96, 0.045), g2b(-0.18, 2.94, 1.10), m["forged_steel"], parent=dbay)
        b.add_box(f"RotorWindowBezelR_{di}", (0.042, 0.96, 0.045), g2b(0.18, 2.94, 1.10), m["forged_steel"], parent=dbay)
        b.add_box(f"RotorGlass_{di}", (0.32, 0.92, 0.012), g2b(0.0, 2.94, 1.09), m["glass_window"], parent=dbay, bevel=0.0)

    # Preserved Child Pivot CoreRotorPivot (spins gently inside the central glass observation core!)
    rotor = b.make_pivot("CoreRotorPivot", g2b(0.0, 2.94, 0.0), preserve=True)
    b.add_cyl("RotorGlowColumn", 0.62, 0.88, g2b(0.0, 0.0, 0.0), m["core_phosphor"], verts=16, parent=rotor, bevel=0.0)
    for ri in range(8):
        ra = 2.0 * math.pi * ri / 8.0
        b.add_box(
            f"RotorFerriteRib_{ri}",
            (0.06, 0.86, 0.08),
            g2b(math.sin(ra) * 0.68, 0.0, math.cos(ra) * 0.68),
            m["copper_bus"],
            rot=rot_g2b(0.0, math.degrees(ra), 0.0),
            parent=rotor,
            bevel=0.002,
        )
    b.add_torus("RotorTopRing", 0.66, 0.032, g2b(0.0, 0.36, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=24, minor_segs=10, parent=rotor)
    b.add_torus("RotorBotRing", 0.66, 0.032, g2b(0.0, -0.36, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=24, minor_segs=10, parent=rotor)

    # Upper Umbilical Crown (Y=3.66..5.25m): Plenum collar + coolant pipes + 16 radial swept umbilical cables!
    b.add_cyl("CrownFlangeRing", 1.48, 0.14, g2b(0.0, 3.74, 0.0), m["cast_iron"], verts=24, bevel=0.003)
    b.add_cyl("UpperPlenumDrum", 1.24, 0.88, g2b(0.0, 4.24, 0.0), m["enamel_olive"], verts=24, bevel=0.004)
    b.add_cyl("TopHazardBand", 1.28, 0.14, g2b(0.0, 4.68, 0.0), m["hazard_yellow"], verts=24, bevel=0.002)
    b.add_cyl("TopCapDome", 1.02, 0.42, g2b(0.0, 4.96, 0.0), m["cast_iron"], verts=24, bevel=0.004)
    b.add_cyl("TopRedBeaconHub", 0.22, 0.24, g2b(0.0, 5.26, 0.0), m["alarm_red"], verts=18, bevel=0.002)
    for ui in range(16):
        ua = 2.0 * math.pi * ui / 16.0
        ux, uz = math.sin(ua), math.cos(ua)
        r_gland = 1.26
        r_mid = 1.95 if (ui % 2 == 0) else 1.72
        r_top = 2.65 if (ui % 2 == 0) else 2.20
        b.add_cyl(f"UmbGland_{ui}", 0.055, 0.12, g2b(ux * r_gland, 4.18, uz * r_gland), m["brass"], rot=rot_g2b(90.0, math.degrees(ua), 0.0), verts=14)
        b.add_swept_tube(
            f"UmbCable_{ui}",
            [
                g2b(ux * 1.22, 4.18, uz * 1.22),
                g2b(ux * r_mid, 4.08 if (ui % 2 == 0) else 4.28, uz * r_mid),
                g2b(ux * (r_top * 0.90), 4.72, uz * (r_top * 0.90)),
                g2b(ux * r_top, 5.38, uz * r_top),
            ],
            0.036 if (ui % 2 == 0) else 0.026,
            m["cable_jacket"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_mainframe_core_tower.glb"), "CoreTower", cube_size=0.70, expected_pivots=("CoreRotorPivot",))


# ==============================================================================
# 2. komrad_tape_drive_rack.glb
#    Soviet EC-5017 Magnetic Tape & Logic Cabinet (0.98W x 2.38H x 0.86D, +Z front)
# ==============================================================================
def build_tape_drive_rack():
    b = CADBuilder("KomradTapeDriveRack")
    m = server_mats(b)

    # Heavy leveling base plinth + 4 anchor feet
    b.add_box("RackPlinth", (0.98, 0.14, 0.86), g2b(0.0, 0.07, 0.0), m["cast_iron"], bevel=0.003)
    for fx in (-0.42, 0.42):
        for fz in (-0.36, 0.36):
            b.add_hex_bolt(f"LevelFoot_{int(fx*100)}_{int(fz*100)}", 0.018, 0.030, g2b(fx, 0.155, fz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main cabinet shell + side trim stiles + rear vented exhaust panel
    b.add_box("RackBody", (0.94, 2.12, 0.80), g2b(0.0, 1.20, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("RackFrontHeader", (0.96, 0.14, 0.84), g2b(0.0, 2.28, 0.0), m["cast_iron"], bevel=0.004)
    for sx in (-0.455, 0.455):
        b.add_box(f"FrontTrimStile_{int(sx*100)}", (0.045, 2.08, 0.045), g2b(sx, 1.18, 0.388), m["forged_steel"], bevel=0.002)
        for ry in (0.28, 0.72, 1.16, 1.60, 2.04):
            b.add_hex_bolt(f"StileBolt_{int(sx*100)}_{int(ry*100)}", 0.008, 0.012, g2b(sx, ry, 0.415), m["brass"])

    # Lower intake door (Y=0.18..1.04) with stamped louvered grille slots + vertical brass handle + rear service panel bolts
    b.add_box("LowerDoorPanel", (0.82, 0.84, 0.032), g2b(0.0, 0.60, 0.388), m["forged_steel"], bevel=0.002)
    for li in range(8):
        ly = 0.26 + li * 0.068
        b.add_box(f"IntakeLouver_{li}", (0.64, 0.024, 0.016), g2b(0.0, ly, 0.408), m["cast_iron"], rot=rot_g2b(22.0, 0.0, 0.0))
    b.add_box("LowerHandle", (0.024, 0.16, 0.028), g2b(0.36, 0.72, 0.415), m["brass"], bevel=0.002)
    b.add_box("RearServiceDoor", (0.76, 1.84, 0.024), g2b(0.0, 1.20, -0.422), m["forged_steel"], bevel=0.002)
    for rbx in (-0.34, 0.34):
        for rby in (0.38, 0.94, 1.50, 2.04):
            b.add_hex_bolt(f"RearDoorBolt_{int(rbx*100)}_{int(rby*100)}", 0.009, 0.014, g2b(rbx, rby, -0.436), m["brass"])
    b.add_box("UpperNameplatePad", (0.64, 0.088, 0.018), g2b(0.0, 2.28, 0.426), m["cast_iron"], bevel=0.001)
    for nbx in (-0.28, 0.28):
        b.add_hex_bolt(f"NamePadBolt_{int(nbx*100)}", 0.006, 0.010, g2b(nbx, 2.28, 0.438), m["brass"])

    # Mid Patch-Cord & Telemetry Control Deck (Y=1.06..1.38)
    b.add_box("ControlDeckPlate", (0.84, 0.30, 0.036), g2b(0.0, 1.22, 0.395), m["bakelite"], bevel=0.002)
    for si in range(6):
        sx_t = -0.32 + si * 0.128
        b.add_cyl(f"SwitchBat_{si}", 0.008, 0.028, g2b(sx_t, 1.16, 0.422), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"StatusLamp_{si}", 0.012, 0.016, g2b(sx_t, 1.28, 0.418), m["led_green"] if si % 3 != 1 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    # Two sagging patch cords across mid plugboard + 4 brass jack collars
    for pi in (-0.18, 0.14):
        b.add_cyl(f"PatchJackL_{int(pi*100)}", 0.012, 0.018, g2b(pi - 0.10, 1.18, 0.416), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"PatchJackR_{int(pi*100)}", 0.012, 0.018, g2b(pi + 0.12, 1.20, 0.416), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_swept_tube(
            f"PatchCord_{int(pi*100)}",
            [g2b(pi - 0.10, 1.18, 0.415), g2b(pi, 1.07, 0.475), g2b(pi + 0.12, 1.20, 0.415)],
            0.008,
            m["alarm_red"] if pi < 0 else m["hazard_yellow"],
            sides=8,
        )

    # Upper Recessed Magnetic Tape Transport Bay (Y=1.40..2.18) + bright brushed backing + physical tape loop
    b.add_box("TapeDeckPlate", (0.82, 0.74, 0.032), g2b(0.0, 1.78, 0.335), m["chrome_bezel"], bevel=0.002)
    b.add_box("ReadWriteHeadBlock", (0.14, 0.12, 0.055), g2b(0.0, 1.54, 0.370), m["brass"], bevel=0.002)
    b.add_swept_tube(
        "MagneticTapePath",
        [
            g2b(-0.28, 1.84, 0.368),
            g2b(-0.32, 1.56, 0.368),
            g2b(-0.18, 1.54, 0.372),
            g2b(0.0, 1.52, 0.380),
            g2b(0.18, 1.54, 0.372),
            g2b(0.32, 1.56, 0.368),
            g2b(0.28, 1.84, 0.368),
        ],
        0.007,
        m["bakelite"],
        sides=6,
    )
    for tx in (-0.32, 0.32):
        b.add_box(f"VacuumColumn_{int(tx*100)}", (0.068, 0.38, 0.032), g2b(tx, 1.62, 0.365), m["cast_iron"], bevel=0.001)
        b.add_cyl(f"TensionRoller_{int(tx*100)}", 0.022, 0.042, g2b(tx * 0.62, 1.54, 0.372), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)

    # Two Preserved Child Pivots TapeReelL & TapeReelR (Y=1.84, X=±0.195, Z=0.365)
    for rname, rx in (("TapeReelL", -0.195), ("TapeReelR", 0.195)):
        rpiv = b.make_pivot(rname, g2b(rx, 1.84, 0.368), preserve=True)
        b.add_cyl(f"{rname}_BackFlange", 0.165, 0.008, g2b(0.0, 0.0, -0.014), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32, parent=rpiv)
        b.add_cyl(f"{rname}_TapePack", 0.132, 0.018, g2b(0.0, 0.0, 0.0), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28, parent=rpiv)
        b.add_torus(f"{rname}_FrontRim", 0.160, 0.008, g2b(0.0, 0.0, 0.016), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=8, parent=rpiv)
        b.add_cyl(f"{rname}_HubClamp", 0.044, 0.032, g2b(0.0, 0.0, 0.008), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=rpiv)
        for sp_i in range(6):
            sa = 2.0 * math.pi * sp_i / 6.0
            b.add_box(
                f"{rname}_Spoke_{sp_i}",
                (0.115, 0.022, 0.006),
                g2b(math.cos(sa) * 0.095, math.sin(sa) * 0.095, 0.016),
                m["chrome_bezel"],
                rot=rot_g2b(0.0, 0.0, math.degrees(sa)),
                parent=rpiv,
                bevel=0.0005,
            )

    # Clear glass cover frame around tape bay
    b.add_box("GlassDoorT", (0.86, 0.036, 0.024), g2b(0.0, 2.16, 0.405), m["cast_iron"])
    b.add_box("GlassDoorB", (0.86, 0.036, 0.024), g2b(0.0, 1.40, 0.405), m["cast_iron"])
    b.add_box("GlassDoorPane", (0.80, 0.72, 0.008), g2b(0.0, 1.78, 0.405), m["glass_window"], bevel=0.0)

    # Top cable gland manifold + rear trunk bus bar (continuous GDScript umbilicals connect cleanly up to ceiling)
    b.add_box("TopCableBusBar", (0.76, 0.06, 0.16), g2b(0.0, 2.38, -0.14), m["cast_iron"], bevel=0.002)
    b.add_cyl("RearCableSpine", 0.044, 2.28, g2b(0.0, 1.24, -0.45), m["cable_jacket"], verts=14)
    for gx in (-0.28, 0.0, 0.28):
        b.add_cyl(f"TopCableGland_{int(gx*100)}", 0.044, 0.09, g2b(gx, 2.43, -0.14), m["brass"], verts=16)
        b.add_swept_tube(
            f"TopUmbLoop_{int(gx*100)}",
            [g2b(gx, 2.44, -0.14), g2b(gx * 0.85, 2.54, -0.28), g2b(gx * 0.40, 2.46, -0.45), g2b(0.0, 2.36, -0.45)],
            0.024,
            m["cable_jacket"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_tape_drive_rack.glb"), "TapeRack", cube_size=0.55, expected_pivots=("TapeReelL", "TapeReelR"))


# ==============================================================================
# 3. komrad_crt_terminal_cluster.glb
#    3-Screen Soviet Mainframe Diagnostic Console Desk (1.62W x 1.98H x 0.96D)
# ==============================================================================
def build_crt_terminal_cluster():
    b = CADBuilder("KomradCrtTerminalCluster")
    m = server_mats(b)

    # Welded steel leg frames + bolted footpads + lower cable trough
    for sx in (-0.74, 0.74):
        b.add_box(f"DeskLegFront_{int(sx*100)}", (0.055, 0.76, 0.055), g2b(sx, 0.38, 0.38), m["cast_iron"], bevel=0.002)
        b.add_box(f"DeskLegBack_{int(sx*100)}", (0.055, 0.76, 0.055), g2b(sx, 0.38, -0.36), m["cast_iron"], bevel=0.002)
        b.add_box(f"DeskSkidFoot_{int(sx*100)}", (0.08, 0.028, 0.84), g2b(sx, 0.014, 0.01), m["forged_steel"], bevel=0.002)
        b.add_box(f"DeskKneeBrace_{int(sx*100)}", (0.045, 0.045, 0.72), g2b(sx, 0.22, 0.01), m["cast_iron"])
        for fz in (-0.36, 0.38):
            b.add_hex_bolt(f"DeskFootBolt_{int(sx*100)}_{int(fz*100)}", 0.012, 0.016, g2b(sx, 0.032, fz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Desk tabletop + angled Bakelite control/keyboard deck + under-desk electronics bay
    b.add_box("UnderChassis", (1.40, 0.38, 0.56), g2b(0.0, 0.56, -0.10), m["enamel_olive"], bevel=0.004)
    b.add_box("DeskWorktop", (1.62, 0.048, 0.96), g2b(0.0, 0.78, 0.02), m["forged_steel"], bevel=0.003)
    b.add_box("KeyboardConsoleBase", (1.36, 0.14, 0.34), g2b(0.0, 0.86, 0.28), m["bakelite"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.004)

    # Sculpted 1984 keyboard rows + analog gauge pods + toggle bank
    for r in range(4):
        for c in range(14):
            kx = -0.39 + c * 0.044
            kz = 0.20 + r * 0.042
            ky = 0.942 - r * 0.009
            b.add_box(f"KeyCap_{r}_{c}", (0.030, 0.018, 0.030), g2b(kx, ky, kz), m["ceramic_white"] if (r == 3 and c == 6) else m["forged_steel"], bevel=0.001)
    for ti in range(6):
        tx = 0.28 + ti * 0.056
        b.add_cyl(f"DeskToggle_{ti}", 0.007, 0.026, g2b(tx, 0.955, 0.25), m["chrome_bezel"], rot=rot_g2b(24.0, 0.0, 0.0), verts=10)
    b.add_cyl("PaperTapeSpool", 0.075, 0.028, g2b(-0.58, 0.94, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=22)

    # Upper CRT Bridge + 3 Open-Faced Soviet Monitors (Center + Left +24 deg + Right -24 deg)
    b.add_box("BridgeShelf", (1.58, 0.055, 0.44), g2b(0.0, 1.14, -0.20), m["cast_iron"], bevel=0.003)
    for sx in (-0.64, 0.64):
        b.add_box(f"BridgePillar_{int(sx*100)}", (0.075, 0.36, 0.36), g2b(sx, 0.96, -0.20), m["cast_iron"], bevel=0.002)

    crt_specs = [
        ("CenterCRT", (0.0, 1.48, -0.02), 0.0, 0.48, 0.32),
        ("LeftCRT", (-0.54, 1.46, 0.08), 24.0, 0.38, 0.28),
        ("RightCRT", (0.54, 1.46, 0.08), -24.0, 0.38, 0.28),
    ]
    for cname, cpos, cyaw, cw, ch in crt_specs:
        cpiv = b.make_pivot(f"{cname}_Pivot", g2b(*cpos), rot_g2b(-6.0, cyaw, 0.0))
        add_open_crt_shroud(b, cname, cw, ch, 0.36, m, cpiv, brass_bolts=True)
        b.add_cyl(f"{cname}_Pedestal", 0.068, 0.14, g2b(cpos[0], 1.21, cpos[2] - 0.14), m["forged_steel"], verts=18)

    # Rear umbilical braided trunk dropping cleanly from desk back to floor at Z=-0.46
    for ci, cx in enumerate((-0.24, 0.0, 0.24)):
        b.add_swept_tube(
            f"DeskRearCable_{ci}",
            [g2b(cx, 0.72, -0.32), g2b(cx, 0.38, -0.44), g2b(cx * 1.1, 0.06, -0.46)],
            0.026,
            m["cable_jacket"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_crt_terminal_cluster.glb"), "CRTTerminal", cube_size=0.50)


# ==============================================================================
# 4. komrad_cable_nest_arch.glb
#    Ceiling-Anchored Techno-Nest Cable Truss & Catenary Umbilicals (6.40W x 1.35H)
# ==============================================================================
def build_cable_nest_arch():
    b = CADBuilder("KomradCableNestArch")
    m = server_mats(b)

    # Ceiling anchor plates & vertical hanger struts (Y=0.0 ceiling -> -0.36m truss)
    for sx in (-2.90, -1.50, 0.0, 1.50, 2.90):
        b.add_box(f"CeilMountPlate_{int(sx*100)}", (0.28, 0.028, 0.28), g2b(sx, -0.014, 0.0), m["cast_iron"], bevel=0.002)
        for sz in (-0.36, 0.36):
            b.add_cyl(f"DropStrut_{int(sx*100)}_{int(sz*100)}", 0.022, 0.42, g2b(sx, -0.21, sz), m["forged_steel"], verts=14)
        for bx in (-0.10, 0.10):
            b.add_hex_bolt(f"CeilAnchor_{int(sx*100)}_{int(bx*100)}", 0.010, 0.018, g2b(sx + bx, -0.032, 0.09), m["brass"], rot=(0.0, 0.0, 0.0))

    # Dual steel cable-ladder rails + 17 cross rungs + diagonal web struts + U-clamp saddles
    for sz in (-0.36, 0.36):
        b.add_box(f"LadderRail_{int(sz*100)}", (6.40, 0.09, 0.045), g2b(0.0, -0.42, sz), m["forged_steel"], bevel=0.002)
        for bx in (-2.40, -1.20, 0.0, 1.20, 2.40):
            b.add_hex_bolt(f"RailSaddleBolt_{int(sz*100)}_{int(bx*100)}", 0.011, 0.016, g2b(bx, -0.42, sz + (0.028 if sz > 0 else -0.028)), m["brass"])
    for ri in range(17):
        rx = -3.0 + ri * 0.375
        b.add_box(f"LadderRung_{ri}", (0.045, 0.024, 0.72), g2b(rx, -0.45, 0.0), m["cast_iron"], bevel=0.001)
    for ux in (-2.60, -1.30, 0.0, 1.30, 2.60):
        b.add_box(f"CableSaddleClamp_{int(ux*100)}", (0.12, 0.04, 0.76), g2b(ux, -0.47, 0.0), m["forged_steel"], bevel=0.001)

    # Twin overhead GOST coolant mains + bolted junction flanges + 2 hanging junction boxes + brass glands
    for py, pz, pmat in ((-0.24, -0.22, m["alarm_red"]), (-0.24, 0.22, m["enamel_olive"])):
        b.add_cyl(f"CoolantPipe_{int(pz*100)}", 0.048, 6.40, g2b(0.0, py, pz), pmat, rot=(0.0, math.pi * 0.5, 0.0), verts=18)
        for fx in (-2.40, -0.80, 0.80, 2.40):
            b.add_cyl(f"PipeFlange_{int(pz*100)}_{int(fx*100)}", 0.076, 0.028, g2b(fx, py, pz), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
            b.add_box(f"PipeHanger_{int(pz*100)}_{int(fx*100)}", (0.032, 0.24, 0.032), g2b(fx, -0.12, pz), m["forged_steel"])

    for jx in (-1.65, 1.65):
        b.add_box(f"JunctionBox_{int(jx*100)}", (0.44, 0.24, 0.32), g2b(jx, -0.58, 0.0), m["cast_iron"], bevel=0.003)
        b.add_cyl(f"JBoxLamp_{int(jx*100)}", 0.018, 0.016, g2b(jx, -0.58, 0.17), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        for gx in (-0.14, 0.0, 0.14):
            b.add_cyl(f"JBoxGland_{int(jx*100)}_{int(gx*100)}", 0.024, 0.045, g2b(jx + gx, -0.71, 0.0), m["brass"], verts=14)
        for jcx in (-0.18, 0.18):
            b.add_hex_bolt(f"JBoxCorner_{int(jx*100)}_{int(jcx*100)}", 0.009, 0.012, g2b(jx + jcx, -0.50, 0.165), m["brass"])

    # 10 Organic sagging swept catenary cable bundles (creating the techno-nest canopy!)
    for ci in range(10):
        z_off = -0.32 + ci * 0.071
        sag = 0.55 + (ci % 4) * 0.20
        rad = 0.028 + (ci % 3) * 0.009
        pts = []
        for si in range(9):
            t = -1.0 + 2.0 * si / 8.0
            px = t * 3.10
            py = -0.44 - sag * (1.0 - t * t)
            pz = z_off + math.sin(t * math.pi + ci) * 0.06
            pts.append(g2b(px, py, pz))
        b.add_swept_tube(f"CatenaryBundle_{ci}", pts, rad, m["cable_jacket"] if ci % 4 != 2 else m["copper_bus"], sides=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_cable_nest_arch.glb"), "CableArch", cube_size=0.70)


# ==============================================================================
# 5. komrad_cryo_chiller_unit.glb
#    Soviet Freon/Water Mainframe Cooling Skid (1.84W x 2.52H x 1.12D)
# ==============================================================================
def build_cryo_chiller_unit():
    b = CADBuilder("KomradCryoChillerUnit")
    m = server_mats(b)

    # Welded steel skid frame + condensate drip tray + 8 anchor bolts
    b.add_box("SkidBaseFrame", (1.84, 0.14, 1.12), g2b(0.0, 0.07, 0.0), m["cast_iron"], bevel=0.003)
    b.add_box("DripPan", (1.68, 0.04, 0.96), g2b(0.0, 0.16, 0.0), m["forged_steel"], bevel=0.002)
    for fx in (-0.82, -0.28, 0.28, 0.82):
        for fz in (-0.48, 0.48):
            b.add_hex_bolt(f"SkidBolt_{int(fx*100)}_{int(fz*100)}", 0.016, 0.024, g2b(fx, 0.155, fz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Twin vertical domed pressure vessels on left (-0.46) & center (+0.12)
    for vi, vx in enumerate((-0.46, 0.12)):
        b.add_cyl(f"VesselBody_{vi}", 0.27, 1.48, g2b(vx, 1.06, -0.10), m["enamel_olive"], verts=32, bevel=0.003)
        b.add_sphere(f"VesselTopDome_{vi}", 0.27, g2b(vx, 1.80, -0.10), m["enamel_olive"], segs=28, rings=14)
        for ry in (0.48, 1.08, 1.68):
            b.add_cyl(f"VesselBand_{vi}_{int(ry*100)}", 0.288, 0.048, g2b(vx, ry, -0.10), m["cast_iron"], verts=32)
        b.add_cyl(f"VesselRiser_{vi}", 0.068, 0.44, g2b(vx, 2.18, -0.10), m["alarm_red"] if vi == 0 else m["forged_steel"], verts=20)
        b.add_cyl(f"VesselFlange_{vi}", 0.115, 0.036, g2b(vx, 2.40, -0.10), m["cast_iron"], verts=20)
        for bi in range(6):
            ang = 2.0 * math.pi * bi / 6.0
            b.add_hex_bolt(f"TopFlangeBolt_{vi}_{bi}", 0.010, 0.018, g2b(vx + math.cos(ang) * 0.088, 2.42, -0.10 + math.sin(ang) * 0.088), m["brass"], rot=(0.0, 0.0, 0.0))

    # Right-side copper condenser coil fin stack (12 plates) + header tubes + 8 return U-bends
    b.add_box("CondenserHousing", (0.58, 1.24, 0.72), g2b(0.58, 0.88, 0.02), m["cast_iron"], bevel=0.003)
    for fi in range(12):
        fy = 0.38 + fi * 0.088
        b.add_box(f"CopperFin_{fi}", (0.54, 0.014, 0.64), g2b(0.58, fy, 0.02), m["copper_bus"], bevel=0.001)
    for ui in range(6):
        uy = 0.44 + ui * 0.16
        b.add_torus(f"CoilUBend_{ui}", 0.044, 0.014, g2b(0.87, uy, 0.02), m["copper_bus"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=18, minor_segs=8)
    for px in (0.44, 0.72):
        b.add_cyl(f"CondenserPipe_{int(px*100)}", 0.030, 1.36, g2b(px, 0.94, 0.36), m["brass"], verts=16)

    # Dual front isolation handwheels + pressure gauge manifold pods + vessel sight glasses & drain cocks
    for hi, (hx, hy) in enumerate(((-0.46, 0.94), (0.12, 0.94))):
        b.add_cyl(f"ValveBody_{hi}", 0.056, 0.14, g2b(hx, hy, 0.24), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_handwheel(f"ChillerValve_{hi}", (hx, hy, 0.34), 0.14, 5, m["alarm_red"], m["brass"], rot_euler=rot_g2b(90.0, 0.0, 0.0))
        b.add_cyl(f"GaugePod_{hi}", 0.068, 0.045, g2b(hx, hy + 0.42, 0.26), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22)
        b.add_cyl(f"SightGlass_{hi}", 0.026, 0.28, g2b(hx - 0.18, hy + 0.24, 0.18), m["glass_window"], verts=14)
        b.add_cyl(f"DrainValve_{hi}", 0.020, 0.08, g2b(hx, 0.28, 0.22), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_cyl(f"TopGaugeLamp_{hi}", 0.016, 0.020, g2b(hx + 0.11, hy + 0.42, 0.22), m["led_green"] if hi == 0 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # Cross header pipe linking vessels & right condenser
    b.add_cyl("CrossHeaderMain", 0.052, 1.44, g2b(0.06, 2.02, -0.10), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    b.add_box("PumpMotorBase", (0.44, 0.34, 0.42), g2b(-0.18, 0.36, 0.30), m["cast_iron"], bevel=0.003)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_cryo_chiller_unit.glb"), "CryoChiller", cube_size=0.60)


# ==============================================================================
# 6. komrad_suspended_monitor_rig.glb
#    Ceiling-Mounted 3-Monitor Gimbal Array (origin Y=0 ceiling -> -1.68m down)
# ==============================================================================
def build_suspended_monitor_rig():
    b = CADBuilder("KomradSuspendedMonitorRig")
    m = server_mats(b)

    # Heavy ceiling mounting rose + 8 anchor bolts + 4 guy-wire struts + central suspension mast
    b.add_cyl("CeilingRosePlate", 0.32, 0.036, g2b(0.0, -0.018, 0.0), m["cast_iron"], verts=24, bevel=0.002)
    b.add_cyl("CeilingCollarHub", 0.14, 0.064, g2b(0.0, -0.056, 0.0), m["forged_steel"], verts=20)
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        b.add_hex_bolt(f"RoseBolt_{bi}", 0.012, 0.020, g2b(math.cos(ang) * 0.24, -0.040, math.sin(ang) * 0.24), m["brass"], rot=(0.0, 0.0, 0.0))
    for gi in range(4):
        ga = math.radians(45.0 + gi * 90.0)
        b.add_swept_tube(
            f"GuyStrut_{gi}",
            [g2b(math.cos(ga) * 0.24, -0.04, math.sin(ga) * 0.24), g2b(math.cos(ga) * 0.08, -0.62, math.sin(ga) * 0.08)],
            0.012,
            m["forged_steel"],
            sides=8,
        )
        b.add_cyl(f"Turnbuckle_{gi}", 0.020, 0.10, g2b(math.cos(ga) * 0.16, -0.34, math.sin(ga) * 0.16), m["brass"], verts=12)
    b.add_cyl("UpperStrutOuter", 0.072, 0.62, g2b(0.0, -0.34, 0.0), m["enamel_olive"], verts=20)
    b.add_cyl("LowerStrutInner", 0.048, 0.64, g2b(0.0, -0.88, 0.0), m["forged_steel"], verts=20)
    b.add_cyl("ShaftLockClamp", 0.082, 0.06, g2b(0.0, -0.64, 0.0), m["cast_iron"], verts=20)
    b.add_cyl("GimbalSplitterHub", 0.14, 0.16, g2b(0.0, -1.18, 0.0), m["cast_iron"], verts=20, bevel=0.003)

    # 3 Cantilevered Monitor Yoke Arms fanned (-28°, 0°, +28°) holding downward-tilted CRT housings + vents & glands
    for yi, yaw_deg in enumerate((-28.0, 0.0, 28.0)):
        arm_piv = b.make_pivot(f"RigArm_{yi}", g2b(0.0, -1.18, 0.0), rot_g2b(0.0, yaw_deg, 0.0))
        x_off = -0.56 if yi == 0 else (0.56 if yi == 2 else 0.0)
        z_off = 0.06 if yi != 1 else 0.14
        b.add_swept_tube(
            f"YokeBeam_{yi}",
            [g2b(0.0, 0.0, 0.0), g2b(x_off * 0.55, -0.14, z_off * 0.4 - 0.06), g2b(x_off, -0.34, z_off - 0.14)],
            0.026,
            m["forged_steel"],
            sides=10,
            parent=arm_piv,
        )
        b.add_cyl(f"ArmRootGland_{yi}", 0.038, 0.06, g2b(x_off * 0.18, -0.05, z_off * 0.15 - 0.02), m["brass"], verts=14, parent=arm_piv)
        crt_piv = b.make_pivot(f"SuspMonitor_{yi}", g2b(x_off, -0.36, z_off), rot_g2b(16.0, 0.0, 0.0), parent=arm_piv)
        add_open_crt_shroud(b, f"SuspCRT_{yi}", 0.50, 0.34, 0.34, m, crt_piv, brass_bolts=True)
        for fi in (-0.12, 0.0, 0.12):
            b.add_box(f"RigTopFin_{yi}_{int(fi*100)}", (0.028, 0.032, 0.22), g2b(fi, 0.21, -0.14), m["cast_iron"], parent=crt_piv)
        b.add_swept_tube(
            f"MonUmbLoop_{yi}",
            [g2b(0.0, 0.0, 0.0), g2b(x_off * 0.65, -0.08, -0.18), g2b(x_off, -0.32, z_off - 0.24)],
            0.015,
            m["cable_jacket"],
            sides=8,
            parent=arm_piv,
        )
        b.add_cyl(f"MonPowerLed_{yi}", 0.012, 0.016, g2b(0.18, -0.18, 0.03), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10, parent=crt_piv)
        for kn_x in (-0.18, -0.12):
            b.add_cyl(f"MonTrimKnob_{yi}_{int(kn_x*100)}", 0.011, 0.018, g2b(kn_x, -0.18, 0.032), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=crt_piv)

    # Coiled armored umbilical cable running down central mast into the splitter hub
    helix_pts = []
    for hi in range(25):
        t = hi / 24.0
        ha = t * 5.0 * math.pi
        hr = 0.10 + 0.02 * math.sin(t * math.pi)
        helix_pts.append(g2b(math.cos(ha) * hr, -0.06 - t * 1.12, math.sin(ha) * hr))
    b.add_swept_tube("UmbilicalCoil", helix_pts, 0.022, m["cable_jacket"], sides=10)

    # Reinforcing cross spreader bar tying the 3 monitor arms + indicator lamps
    b.add_cyl("SpreaderCrossBar", 0.020, 1.32, g2b(0.0, -1.26, 0.08), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    for li, lx in enumerate((-0.44, 0.0, 0.44)):
        b.add_cyl(f"RigStatusLamp_{li}", 0.016, 0.022, g2b(lx, -1.18, 0.14), m["led_green"] if li != 1 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_suspended_monitor_rig.glb"), "SuspRig", cube_size=0.45)


def main():
    builders = [
        build_mainframe_core_tower,
        build_tape_drive_rack,
        build_crt_terminal_cluster,
        build_cable_nest_arch,
        build_cryo_chiller_unit,
        build_suspended_monitor_rig,
    ]
    results = []
    for fn in builders:
        results.append(fn())
    print(f"[FORGE-SERVER-ROOM] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
