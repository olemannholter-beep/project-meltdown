"""Blender 5.3 Hard-Surface CAD Forge: Floor 2 Control Room A (BShU-4) (6 GLB Assemblies).

Exports SIX 85-150+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/control_room/:
  1. bshu_cctv_monitor_bay.glb         (2-tier stacked open-bezel CCTV rack, knobs, BNC jacks, coax trunk)
  2. bshu_reactor_control_desk.glb     (sloped RBMK-1000 main desk w/ preserved interactive pivots)
  3. bshu_aux_instrument_console.glb   (curved wing / CCTV operator console w/ open CRT hood & keyboard)
  4. bshu_mimic_panel_section.glb      (monumental vertical RBMK mimic board cabinet w/ cornice & doors)
  5. bshu_chart_recorder_cabinet.glb   (KSP-4 strip-chart & telemetry relay cabinet w/ glass bays)
  6. bshu_overhead_lamp_baffle.glb     (ceiling-anchored Y=0..-0.42m louvered fluorescent baffle)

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

    def add_handwheel(self, prefix, godot_pos, radius, spoke_count, rim_mat, spoke_mat, rot_euler=(0.0, 0.0, 0.0), parent=None, preserve=False):
        piv = self.make_pivot(f"{prefix}_WheelPivot", g2b(*godot_pos), rot_euler, parent=parent, preserve=preserve)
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


def control_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.09, 0.10, 0.10, 1.0), metallic=0.82, roughness=0.52),
        "forged_steel": b.make_mat("forged_steel", (0.28, 0.30, 0.31, 1.0), metallic=0.88, roughness=0.36),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.64, 0.67, 0.69, 1.0), metallic=0.94, roughness=0.20),
        "brass": b.make_mat("brass", (0.58, 0.44, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "copper_bus": b.make_mat("copper_bus", (0.72, 0.36, 0.18, 1.0), metallic=0.92, roughness=0.28),
        "ceramic_white": b.make_mat("ceramic_white", (0.82, 0.78, 0.68, 1.0), metallic=0.04, roughness=0.35),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.56),
        "bakelite": b.make_mat("bakelite", (0.07, 0.07, 0.07, 1.0), metallic=0.05, roughness=0.30),
        "cable_jacket": b.make_mat("cable_jacket", (0.06, 0.07, 0.08, 1.0), metallic=0.08, roughness=0.72),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.76, 0.52, 0.06, 1.0), metallic=0.14, roughness=0.48),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.10, 0.09, 1.0), metallic=0.18, roughness=0.38),
        "glass_window": b.make_mat("glass_window", (0.68, 0.86, 0.80, 1.0), metallic=0.06, roughness=0.10, alpha=0.24),
        "led_green": b.make_mat("led_green", (0.15, 0.85, 0.35, 1.0), metallic=0.05, roughness=0.22, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=2.4),
        "led_amber": b.make_mat("led_amber", (0.90, 0.60, 0.10, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.68, 0.08, 1.0), emission_strength=2.2),
        "led_red": b.make_mat("led_red", (0.92, 0.12, 0.12, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.16, 0.16, 1.0), emission_strength=2.6),
        "lamp_bulb": b.make_mat("lamp_bulb", (0.88, 0.94, 0.84, 1.0), metallic=0.05, roughness=0.20, emission=(0.82, 0.92, 0.78, 1.0), emission_strength=2.4),
        "plaque_pad": b.make_mat("plaque_pad", (0.08, 0.10, 0.09, 1.0), metallic=0.35, roughness=0.60),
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


def add_analog_gauge_pod(b, prefix, loc_g, radius, mat_bezel, mat_dial, mat_needle, m_all=None, parent=None, rot_deg=(0.0, 0.0, 0.0)):
    piv = b.make_pivot(f"{prefix}_Pivot", g2b(*loc_g), rot_g2b(*rot_deg), parent=parent)
    b.add_cyl(f"{prefix}_Body", radius, 0.044, g2b(0.0, 0.0, -0.014), mat_bezel, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, parent=piv)
    b.add_torus(f"{prefix}_Ring", radius * 0.94, radius * 0.11, g2b(0.0, 0.0, 0.010), mat_bezel, rot=(math.pi * 0.5, 0.0, 0.0), major_segs=24, minor_segs=10, parent=piv)
    b.add_cyl(f"{prefix}_Dial", radius * 0.84, 0.008, g2b(0.0, 0.0, 0.008), mat_dial, rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=piv)
    b.add_box(f"{prefix}_Needle", (radius * 0.65, radius * 0.08, 0.006), g2b(radius * 0.18, radius * 0.10, 0.016), mat_needle, rot=rot_g2b(0.0, 0.0, 28.0), parent=piv, bevel=0.0005)
    b.add_cyl(f"{prefix}_CenterCap", radius * 0.14, 0.014, g2b(0.0, 0.0, 0.016), mat_bezel, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=piv)
    if m_all is not None:
        # 9 radial scale tick marks (-120..+120 deg; top-right 3 ticks in alarm_red redline zone!)
        for ti in range(9):
            deg = 120.0 - ti * 30.0
            rad_a = math.radians(deg)
            tx = math.cos(rad_a) * radius * 0.66
            ty = math.sin(rad_a) * radius * 0.66
            tmat = m_all["alarm_red"] if ti >= 6 else m_all["bakelite"]
            b.add_box(f"{prefix}_Tick_{ti}", (radius * 0.15, radius * 0.045, 0.004), g2b(tx, ty, 0.014), tmat, rot=rot_g2b(0.0, 0.0, deg), parent=piv, bevel=0.0003)
        for bi in range(4):
            ba = math.radians(45.0 + bi * 90.0)
            b.add_hex_bolt(f"{prefix}_BezelBolt_{bi}", 0.0045, 0.008, g2b(math.cos(ba) * radius * 0.96, math.sin(ba) * radius * 0.96, 0.016), m_all["chrome_bezel"], parent=piv)
        b.add_cyl(f"{prefix}_Lens", radius * 0.85, 0.004, g2b(0.0, 0.0, 0.022), m_all["glass_window"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=piv)


# ==============================================================================
# 1. bshu_cctv_monitor_bay.glb
#    2-Tier Soviet CCTV Surveillance Rack (1.70W x 2.95H x 0.84D, front +Z)
# ==============================================================================
def build_cctv_monitor_bay():
    b = CADBuilder("BShUCCTVMonitorBay")
    m = control_mats(b)

    # Split recessed monitor alcove behind open CRT bays so screens face +Z completely unobstructed!
    b.add_box("BasePlinth", (1.70, 0.14, 0.84), g2b(0.0, 0.07, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("HazardBaseTrim", (1.71, 0.045, 0.85), g2b(0.0, 0.16, 0.0), m["hazard_yellow"], bevel=0.002)
    b.add_box("CabinetRearSpine", (1.64, 2.74, 0.44), g2b(0.0, 1.54, -0.19), m["enamel_olive"], bevel=0.004)
    b.add_box("CabinetLowerSection", (1.64, 0.78, 0.78), g2b(0.0, 0.56, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("CabinetUpperHeader", (1.64, 0.28, 0.78), g2b(0.0, 2.74, -0.02), m["enamel_olive"], bevel=0.004)
    for sw_x in (-0.75, 0.75):
        b.add_box(f"CabinetSideCheek_{int(sw_x*100)}", (0.14, 1.66, 0.78), g2b(sw_x, 1.78, -0.02), m["enamel_olive"], bevel=0.003)
    b.add_box("CabinetMidShelf", (1.36, 0.08, 0.36), g2b(0.0, 1.81, 0.20), m["cast_iron"], bevel=0.003)
    b.add_box("TopRoofCap", (1.70, 0.08, 0.84), g2b(0.0, 2.91, 0.0), m["forged_steel"], bevel=0.003)

    for sx in (-0.80, 0.80):
        b.add_box(f"FrontChannel_{int(sx*100)}", (0.08, 2.72, 0.06), g2b(sx, 1.54, 0.39), m["cast_iron"], bevel=0.002)
        for bi in range(8):
            by = 0.34 + bi * 0.33
            b.add_hex_bolt(f"ChannelBolt_{int(sx*100)}_{bi}", 0.009, 0.014, g2b(sx, by, 0.425), m["brass"])

    # Lower vented service door + louver slats + T-handle latch
    b.add_box("LowerServiceDoor", (1.40, 0.74, 0.036), g2b(0.0, 0.56, 0.38), m["forged_steel"], bevel=0.003)
    for li in range(8):
        ly = 0.28 + li * 0.056
        b.add_box(f"LowerLouver_{li}", (1.16, 0.022, 0.024), g2b(0.0, ly, 0.402), m["cast_iron"], rot=rot_g2b(18.0, 0.0, 0.0), bevel=0.001)
    b.add_cyl("ServiceLockHub", 0.022, 0.024, g2b(0.56, 0.62, 0.404), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_box("ServiceHandle", (0.09, 0.018, 0.018), g2b(0.56, 0.62, 0.422), m["chrome_bezel"], bevel=0.002)

    # 2 Stacked Open-Bezel CRT Monitor Housings (1.04 x 0.60m open apertures flush in front bay!)
    mon_specs = [
        ("UpperMon", 2.22, 0.30, 8.0),
        ("LowerMon", 1.38, 0.30, 3.0),
    ]
    for mtag, my, mz, tilt_deg in mon_specs:
        mpiv = b.make_pivot(f"{mtag}_Pivot", g2b(0.0, my, mz), rot_g2b(tilt_deg, 0.0, 0.0))
        add_open_crt_shroud(b, mtag, 1.04, 0.60, 0.34, m, mpiv, brass_bolts=True)
        # Side mounting ears + top visors + dual side grab rails
        b.add_box(f"{mtag}_Visor", (1.16, 0.028, 0.14), g2b(0.0, 0.35, 0.06), m["forged_steel"], parent=mpiv, bevel=0.002)
        for gs in (-0.60, 0.60):
            b.add_cyl(f"{mtag}_Grab_{int(gs*100)}", 0.012, 0.42, g2b(gs, 0.0, 0.05), m["chrome_bezel"], verts=14, parent=mpiv)
        # Control sub-panel under monitor: 4 Bakelite knobs + 3 BNC jacks + toggle + tally LEDs + plaque pad
        sub_y = my - 0.395
        b.add_box(f"{mtag}_CtrlStrip", (1.36, 0.11, 0.045), g2b(0.0, sub_y, 0.37), m["cast_iron"], bevel=0.002)
        b.add_box(f"{mtag}_PlaquePad", (0.34, 0.075, 0.018), g2b(0.0, sub_y, 0.398), m["plaque_pad"], bevel=0.001)
        for ki, kx in enumerate((-0.56, -0.44, -0.32, -0.22)):
            b.add_cyl(f"{mtag}_Knob_{ki}", 0.018, 0.028, g2b(kx, sub_y, 0.405), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
            b.add_cyl(f"{mtag}_KnobCap_{ki}", 0.011, 0.008, g2b(kx, sub_y, 0.421), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        for bi, bx in enumerate((0.26, 0.34, 0.42)):
            b.add_cyl(f"{mtag}_BNC_{bi}", 0.012, 0.032, g2b(bx, sub_y, 0.405), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        b.add_cyl(f"{mtag}_TallyRed", 0.015, 0.022, g2b(0.54, sub_y, 0.403), m["led_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        b.add_cyl(f"{mtag}_TallyGreen", 0.015, 0.022, g2b(0.61, sub_y, 0.403), m["led_green"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    # Overhead BNC coaxial distribution header + bolted brass surround + rear conduit drops
    b.add_box("TopHeaderPlaquePad", (1.44, 0.16, 0.03), g2b(0.0, 2.74, 0.40), m["plaque_pad"], bevel=0.002)
    b.add_box("TopPadTrimT", (1.48, 0.024, 0.038), g2b(0.0, 2.83, 0.402), m["brass"], bevel=0.001)
    b.add_box("TopPadTrimB", (1.48, 0.024, 0.038), g2b(0.0, 2.65, 0.402), m["brass"], bevel=0.001)
    for cx_s in (-0.70, 0.70):
        for cy_s in (2.67, 2.81):
            b.add_hex_bolt(f"TopPadBolt_{int(cx_s*100)}_{int(cy_s*100)}", 0.007, 0.012, g2b(cx_s, cy_s, 0.422), m["brass"])
    for fx in (-0.42, 0.42):
        b.add_cyl(f"RoofBlowerRing_{int(fx*100)}", 0.16, 0.06, g2b(fx, 2.97, -0.04), m["cast_iron"], verts=24)
        b.add_cyl(f"RoofConduitHub_{int(fx*100)}", 0.055, 0.18, g2b(fx, 3.04, -0.22), m["brass"], verts=16)
        b.add_cyl(f"RearConduitDrop_{int(fx*100)}", 0.028, 2.55, g2b(fx, 1.50, -0.43), m["forged_steel"], verts=14)
        b.add_cyl(f"DoorHinge_{int(fx*100)}", 0.015, 0.12, g2b(-0.69, 0.36 if fx < 0 else 0.76, 0.405), m["brass"], verts=12)
    for ci, cx in enumerate((-0.26, -0.10, 0.10, 0.26)):
        b.add_swept_tube(
            f"CoaxTrunkLoop_{ci}",
            [g2b(cx, 2.95, 0.12), g2b(cx * 1.15, 3.16 + (ci % 2) * 0.05, 0.0), g2b(cx, 2.98, -0.26)],
            0.018,
            m["cable_jacket"],
            sides=8,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_cctv_monitor_bay.glb"), "CCTVBay", cube_size=0.50)


# ==============================================================================
# 2. bshu_reactor_control_desk.glb
#    Main RBMK-1000 Operator Console (2.20W x 1.38H x 1.18D, operator on +Z side)
#    Preserved pivots: ShiftClutchPivot, LeverPivot_0..2, CoolantWheelPivot, AZ5CoverPivot, AZ5ButtonPivot
# ==============================================================================
def build_reactor_control_desk():
    b = CADBuilder("BShUReactorControlDesk")
    m = control_mats(b)

    # Heavy cast-iron base plinth + toe kick + dual pedestal cabinets + knee well + steel modesty panel
    b.add_box("DeskPlinthL", (0.58, 0.12, 1.10), g2b(-0.76, 0.06, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("DeskPlinthR", (0.58, 0.12, 1.10), g2b(0.76, 0.06, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("PedestalL", (0.52, 0.68, 0.96), g2b(-0.76, 0.44, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("PedestalR", (0.52, 0.68, 0.96), g2b(0.76, 0.44, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("KneeWellBack", (1.04, 0.68, 0.44), g2b(0.0, 0.44, -0.28), m["enamel_olive"], bevel=0.003)

    # Pedestal doors + louver vents + anchor bolts
    for sx in (-0.76, 0.76):
        b.add_box(f"PedDoor_{int(sx*100)}", (0.42, 0.56, 0.03), g2b(sx, 0.44, 0.47), m["forged_steel"], bevel=0.002)
        b.add_cyl(f"PedLock_{int(sx*100)}", 0.016, 0.022, g2b(sx + (-0.14 if sx > 0 else 0.14), 0.50, 0.49), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        for li in range(5):
            b.add_box(f"PedLouver_{int(sx*100)}_{li}", (0.30, 0.018, 0.02), g2b(sx, 0.28 + li * 0.045, 0.49), m["cast_iron"], bevel=0.001)
        for bz in (-0.46, 0.46):
            b.add_hex_bolt(f"PlinthBolt_{int(sx*100)}_{int(bz*100)}", 0.014, 0.022, g2b(sx, 0.128, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main Desk Tabletop + Sloped Control Deck (pitched 14 deg toward +Z operator) + Front Bakelite Wrist Bolster
    b.add_box("DeskMainChassis", (2.18, 0.14, 1.12), g2b(0.0, 0.80, -0.02), m["cast_iron"], bevel=0.005)
    b.add_box("FrontWristBolster", (2.20, 0.075, 0.11), g2b(0.0, 0.835, 0.54), m["bakelite"], bevel=0.008)
    b.add_box("HazardFrontStrip", (2.18, 0.035, 0.02), g2b(0.0, 0.76, 0.55), m["hazard_yellow"], bevel=0.001)

    deck_piv = b.make_pivot("SlopedControlDeck", g2b(0.0, 0.88, 0.18), rot_g2b(12.0, 0.0, 0.0))
    b.add_box("ControlDeckPlate", (2.10, 0.04, 0.62), g2b(0.0, -0.02, 0.0), m["enamel_olive"], parent=deck_piv, bevel=0.004)
    for dbx in (-1.00, -0.52, 0.0, 0.52, 1.00):
        for dbz in (-0.27, 0.27):
            b.add_hex_bolt(f"DeckFastener_{int(dbx*100)}_{int(dbz*100)}", 0.007, 0.010, g2b(dbx, 0.004, dbz), m["brass"], parent=deck_piv)

    # PRESERVED INTERACTIVE PIVOTS ON WORLD-ALIGNED DECK COORDINATES (easy to raycast + drag!)
    # 1. [SHIFT] Bakelite Mechanical Clutch Gate + Lever (-0.74, 0.88, 0.20)
    b.add_box("ShiftGateFrame", (0.14, 0.03, 0.22), g2b(-0.74, 0.895, 0.20), m["cast_iron"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.002)
    b.add_box("ShiftSlotBezel", (0.045, 0.015, 0.18), g2b(-0.74, 0.912, 0.20), m["brass"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.001)
    shift_piv = b.make_pivot("ShiftClutchPivot", g2b(-0.74, 0.89, 0.20), preserve=True)
    b.add_cyl("ShiftShaft", 0.014, 0.22, g2b(0.0, 0.11, 0.0), m["chrome_bezel"], verts=16, parent=shift_piv)
    b.add_box("ShiftClutchCrossGrip", (0.11, 0.038, 0.042), g2b(0.0, 0.22, 0.0), m["bakelite"], parent=shift_piv, bevel=0.005)
    b.add_cyl("ShiftClutchCapL", 0.022, 0.016, g2b(-0.055, 0.22, 0.0), m["hazard_yellow"], rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=shift_piv)
    b.add_cyl("ShiftClutchCapR", 0.022, 0.016, g2b(0.055, 0.22, 0.0), m["hazard_yellow"], rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=shift_piv)

    # 2. Three Pointer-Dragged Spaker Power-Routing Levers (-0.32, -0.08, +0.16)
    lever_xs = (-0.32, -0.08, 0.16)
    for li, lx in enumerate(lever_xs):
        b.add_box(f"SpakerPlate_{li}", (0.14, 0.026, 0.24), g2b(lx, 0.895, 0.20), m["cast_iron"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"SpakerSlotRim_{li}", (0.042, 0.014, 0.19), g2b(lx, 0.910, 0.20), m["chrome_bezel"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.001)
        b.add_cyl(f"SpakerScaleLamp_{li}", 0.012, 0.014, g2b(lx, 0.922, 0.09), m["led_green"] if li != 1 else m["led_amber"], verts=12)
        lpiv = b.make_pivot(f"LeverPivot_{li}", g2b(lx, 0.89, 0.20), preserve=True)
        b.add_cyl(f"LeverArm_{li}", 0.011, 0.20, g2b(0.0, 0.10, 0.0), m["chrome_bezel"], verts=14, parent=lpiv)
        b.add_sphere(f"LeverKnob_{li}", 0.032, g2b(0.0, 0.21, 0.0), m["bakelite"] if li != 0 else m["alarm_red"], parent=lpiv)

    # 3. Spoked Crimson Coolant Rotary Valve Wheel (+0.48, 0.90, 0.22)
    b.add_cyl("CoolantStemBase", 0.068, 0.04, g2b(0.48, 0.89, 0.22), m["brass"], rot=rot_g2b(12.0, 0.0, 0.0), verts=22)
    b.add_cyl("CoolantStemShaft", 0.018, 0.07, g2b(0.48, 0.92, 0.22), m["chrome_bezel"], rot=rot_g2b(12.0, 0.0, 0.0), verts=16)
    cw_piv = b.make_pivot("CoolantWheelPivot", g2b(0.48, 0.955, 0.22), rot_g2b(12.0, 0.0, 0.0), preserve=True)
    b.add_handwheel("CoolantWheel", (0.0, 0.0, 0.0), 0.125, 5, m["alarm_red"], m["brass"], rot_euler=rot_g2b(90.0, 0.0, 0.0), parent=cw_piv)

    # 4. Hinged AZ-5 Safety Guard Cover + Crimson Scram Mushroom (+0.82, 0.91, 0.20)
    b.add_box("AZ5GuardBase", (0.19, 0.030, 0.19), g2b(0.82, 0.895, 0.20), m["hazard_yellow"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.002)
    b.add_cyl("AZ5Collar", 0.056, 0.032, g2b(0.82, 0.914, 0.20), m["cast_iron"], rot=rot_g2b(12.0, 0.0, 0.0), verts=24)
    az_btn = b.make_pivot("AZ5ButtonPivot", g2b(0.82, 0.922, 0.20), rot_g2b(12.0, 0.0, 0.0), preserve=True)
    b.add_cyl("AZ5Stem", 0.020, 0.036, g2b(0.0, 0.012, 0.0), m["chrome_bezel"], verts=16, parent=az_btn)
    b.add_cyl("AZ5Mushroom", 0.044, 0.028, g2b(0.0, 0.038, 0.0), m["alarm_red"], verts=26, parent=az_btn, bevel=0.004)
    # Hinged cover pivots around back hinge line (+0.82, 0.935, 0.115)
    az_cov = b.make_pivot("AZ5CoverPivot", g2b(0.82, 0.935, 0.115), rot_g2b(12.0, 0.0, 0.0), preserve=True)
    b.add_box("AZ5HingeBarrel", (0.14, 0.020, 0.022), g2b(0.0, 0.0, 0.0), m["brass"], parent=az_cov, bevel=0.002)
    b.add_box("AZ5CoverFrameL", (0.016, 0.055, 0.175), g2b(-0.072, 0.025, 0.088), m["forged_steel"], parent=az_cov, bevel=0.002)
    b.add_box("AZ5CoverFrameR", (0.016, 0.055, 0.175), g2b(0.072, 0.025, 0.088), m["forged_steel"], parent=az_cov, bevel=0.002)
    b.add_box("AZ5CoverGlassTop", (0.128, 0.008, 0.165), g2b(0.0, 0.050, 0.088), m["glass_window"], parent=az_cov, bevel=0.001)

    # Tactile Soviet toggle switch & illuminated pushbutton banks along front apron
    for ti in range(14):
        tx = -0.94 + ti * 0.145
        b.add_cyl(f"DeckToggleBase_{ti}", 0.011, 0.014, g2b(tx, 0.872, 0.39), m["brass"], rot=rot_g2b(12.0, 0.0, 0.0), verts=10)
        b.add_cyl(f"DeckToggleBat_{ti}", 0.004, 0.032, g2b(tx, 0.888, 0.39), m["chrome_bezel"], rot=rot_g2b(18.0 if ti % 2 == 0 else -12.0, 0.0, 0.0), verts=8)
    for bi in range(10):
        bx = -0.88 + bi * 0.195
        b.add_box(f"DeskSquareBtn_{bi}", (0.036, 0.020, 0.036), g2b(bx, 0.862, 0.455), m["led_green"] if bi % 3 == 0 else (m["led_amber"] if bi % 3 == 1 else m["led_red"]), rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.002)

    # Upper Canted Meter Bridge (Y = 0.96..1.38m, facing +Z operator) w/ 6 Brass Analog Gauges + Annunciator Strip
    b.add_box("UpperBridgeHousing", (2.12, 0.40, 0.46), g2b(0.0, 1.15, -0.34), m["enamel_olive"], bevel=0.005)
    b.add_box("UpperBridgeFacePlate", (2.06, 0.34, 0.03), g2b(0.0, 1.16, -0.10), m["cast_iron"], rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.003)
    b.add_box("UpperBridgeRoofCap", (2.14, 0.04, 0.48), g2b(0.0, 1.37, -0.34), m["forged_steel"], bevel=0.003)
    for gi, gx in enumerate((-0.82, -0.50, -0.18, 0.18, 0.50, 0.82)):
        add_analog_gauge_pod(
            b,
            f"BridgeGauge_{gi}",
            (gx, 1.17, -0.085),
            0.095,
            m["brass"],
            m["ceramic_white"],
            m["alarm_red"] if gi == 2 else m["bakelite"],
            m_all=m,
            rot_deg=(-14.0, 0.0, 0.0),
        )
    # 8-cell Annunciator status lamp strip above gauges
    for ai in range(8):
        ax = -0.77 + ai * 0.22
        lmat = m["led_amber"] if ai in (2, 5) else (m["led_red"] if ai == 7 else m["led_green"])
        b.add_box(f"BridgeAnnuncCell_{ai}", (0.16, 0.042, 0.020), g2b(ax, 1.305, -0.13), lmat, rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.001)

    # Rear (-Z) Service Access Panels, Fan Louvers & Floor Cable Umbilicals for full 360 detail
    for sx in (-0.76, 0.76):
        b.add_box(f"RearServiceDoor_{int(sx*100)}", (0.44, 0.56, 0.026), g2b(sx, 0.44, -0.51), m["forged_steel"], bevel=0.002)
        b.add_cyl(f"RearDoorLatch_{int(sx*100)}", 0.014, 0.022, g2b(sx, 0.54, -0.525), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        for li in range(4):
            b.add_box(f"RearLouver_{int(sx*100)}_{li}", (0.30, 0.018, 0.018), g2b(sx, 0.26 + li * 0.05, -0.526), m["cast_iron"], bevel=0.001)
    for ui, ux in enumerate((-0.44, -0.16, 0.16, 0.44)):
        b.add_cyl(f"RearCableGland_{ui}", 0.032, 0.045, g2b(ux, 0.72, -0.52), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_swept_tube(f"RearUmbilical_{ui}", [g2b(ux, 0.72, -0.53), g2b(ux, 0.34, -0.60), g2b(ux, 0.02, -0.44)], 0.022, m["cable_jacket"], sides=10)

    return b.finalize_and_export(
        os.path.join(OUT_DIR, "bshu_reactor_control_desk.glb"),
        "ReactorDesk",
        cube_size=0.50,
        expected_pivots=(
            "ShiftClutchPivot",
            "LeverPivot_0",
            "LeverPivot_1",
            "LeverPivot_2",
            "CoolantWheelPivot",
            "AZ5CoverPivot",
            "AZ5ButtonPivot",
        ),
    )


# ==============================================================================
# 3. bshu_aux_instrument_console.glb
#    Secondary Wing / CCTV Operator Console (1.86W x 1.34H x 1.02D, operator on +Z)
# ==============================================================================
def build_aux_instrument_console():
    b = CADBuilder("BShUAuxInstrumentConsole")
    m = control_mats(b)

    for sx in (-0.64, 0.64):
        b.add_box(f"AuxPlinth_{int(sx*100)}", (0.50, 0.10, 0.94), g2b(sx, 0.05, 0.0), m["cast_iron"], bevel=0.004)
        b.add_box(f"AuxPedestal_{int(sx*100)}", (0.46, 0.66, 0.88), g2b(sx, 0.42, 0.0), m["enamel_olive"], bevel=0.004)
        for dy in (0.28, 0.56):
            b.add_box(f"AuxDrawer_{int(sx*100)}_{int(dy*100)}", (0.38, 0.22, 0.025), g2b(sx, dy, 0.45), m["forged_steel"], bevel=0.002)
            b.add_box(f"AuxDrawerPull_{int(sx*100)}_{int(dy*100)}", (0.16, 0.02, 0.022), g2b(sx, dy, 0.472), m["chrome_bezel"], bevel=0.002)

    b.add_box("AuxModestyPanel", (0.94, 0.64, 0.36), g2b(0.0, 0.42, -0.24), m["enamel_olive"], bevel=0.003)
    b.add_box("AuxTableTop", (1.86, 0.09, 1.00), g2b(0.0, 0.78, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("AuxFrontBolster", (1.86, 0.055, 0.08), g2b(0.0, 0.81, 0.49), m["bakelite"], bevel=0.006)

    # Open Recessed CRT Monitor Hood on Left-Center (-0.34, 1.14, -0.08), pitched -8 deg up
    crt_piv = b.make_pivot("AuxCRT_Pivot", g2b(-0.34, 1.14, -0.08), rot_g2b(-8.0, 0.0, 0.0))
    add_open_crt_shroud(b, "AuxCRT", 0.48, 0.32, 0.38, m, crt_piv, brass_bolts=True)
    b.add_cyl("AuxCRTStandCol", 0.08, 0.16, g2b(-0.34, 0.88, -0.14), m["cast_iron"], verts=20)

    # Sculpted 4x12 Soviet Mechanical Keyboard on Left Deck (-0.34, 0.84, 0.24)
    kb_piv = b.make_pivot("KeyboardBay", g2b(-0.34, 0.84, 0.24), rot_g2b(9.0, 0.0, 0.0))
    b.add_box("KBChassis", (0.64, 0.044, 0.24), g2b(0.0, 0.0, 0.0), m["cast_iron"], parent=kb_piv, bevel=0.003)
    for r in range(4):
        for c in range(12):
            kx = -0.255 + c * 0.044
            kz = -0.068 + r * 0.044
            kmat = m["alarm_red"] if (r == 0 and c == 11) else (m["hazard_yellow"] if (r == 3 and c == 0) else m["bakelite"])
            b.add_box(f"KBKey_{r}_{c}", (0.032, 0.022, 0.030), g2b(kx, 0.026, kz), kmat, parent=kb_piv, bevel=0.0015)

    # Right-Side Canted Analog Telemetry Pod + Detailed Backside + Sculpted Hotline Telephone
    b.add_box("RightPodHousing", (0.76, 0.44, 0.42), g2b(0.48, 1.04, -0.20), m["enamel_olive"], rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.004)
    for gi, gx in enumerate((0.26, 0.48, 0.70)):
        add_analog_gauge_pod(b, f"AuxGauge_{gi}", (gx, 1.11, -0.005), 0.072, m["brass"], m["ceramic_white"], m["bakelite"], m_all=m, rot_deg=(-14.0, 0.0, 0.0))
    for ri in range(4):
        rx = 0.22 + ri * 0.16
        b.add_cyl(f"AuxRotary_{ri}", 0.024, 0.026, g2b(rx, 0.94, 0.04), m["bakelite"], rot=rot_g2b(76.0, 0.0, 0.0), verts=14)
        b.add_cyl(f"AuxPilot_{ri}", 0.012, 0.018, g2b(rx, 0.985, 0.025), m["led_green"] if ri != 2 else m["led_amber"], rot=rot_g2b(76.0, 0.0, 0.0), verts=10)

    # Rear (-Z) details for CRT hood & Telemetry Pod (prominent from CCTV wide angle!)
    for fi in range(5):
        b.add_box(f"AuxCRTRearFin_{fi}", (0.40, 0.018, 0.03), g2b(-0.34, 1.00 + fi * 0.055, -0.365), m["cast_iron"], bevel=0.001)
    b.add_cyl("AuxCRTRearGland", 0.028, 0.045, g2b(-0.34, 0.92, -0.36), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_swept_tube("AuxCRTRearCable", [g2b(-0.34, 0.92, -0.37), g2b(-0.34, 0.85, -0.45), g2b(-0.26, 0.80, -0.38)], 0.014, m["cable_jacket"], sides=8)
    b.add_cyl("PodRearFanRing", 0.13, 0.03, g2b(0.48, 1.06, -0.415), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22)
    b.add_cyl("PodRearFanHub", 0.045, 0.035, g2b(0.48, 1.06, -0.422), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    for bi in range(4):
        bx = 0.24 + bi * 0.14
        b.add_cyl(f"PodRearPlug_{bi}", 0.018, 0.035, g2b(bx, 0.88, -0.425), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    for ui, ux in enumerate((-0.44, 0.0, 0.44)):
        b.add_swept_tube(f"AuxDeskRearUmb_{ui}", [g2b(ux, 0.72, -0.48), g2b(ux, 0.34, -0.56), g2b(ux, 0.02, -0.42)], 0.020, m["cable_jacket"], sides=8)

    # Sculpted Soviet Hotline Telephone w/ slanted body, brass rotary dial, twin cradles & coiled cord
    b.add_box("PhoneBaseCase", (0.17, 0.055, 0.21), g2b(0.58, 0.852, 0.25), m["alarm_red"], bevel=0.006)
    b.add_box("PhoneSlopedFace", (0.14, 0.040, 0.15), g2b(0.58, 0.880, 0.26), m["alarm_red"], rot=rot_g2b(18.0, 0.0, 0.0), bevel=0.004)
    b.add_cyl("PhoneDialWheel", 0.044, 0.014, g2b(0.58, 0.900, 0.275), m["chrome_bezel"], rot=rot_g2b(18.0, 0.0, 0.0), verts=20)
    b.add_cyl("PhoneDialCenter", 0.018, 0.018, g2b(0.58, 0.904, 0.276), m["ceramic_white"], rot=rot_g2b(18.0, 0.0, 0.0), verts=14)
    b.add_box("PhoneCradleProngs", (0.09, 0.025, 0.12), g2b(0.58, 0.892, 0.19), m["brass"], bevel=0.002)
    b.add_box("PhoneHandsetBar", (0.038, 0.026, 0.21), g2b(0.58, 0.935, 0.22), m["alarm_red"], bevel=0.006)
    b.add_cyl("PhoneCupFront", 0.034, 0.032, g2b(0.58, 0.916, 0.31), m["bakelite"], verts=16)
    b.add_cyl("PhoneCupBack", 0.034, 0.032, g2b(0.58, 0.916, 0.13), m["bakelite"], verts=16)
    b.add_swept_tube("PhoneCordLoop", [g2b(0.58, 0.84, 0.34), g2b(0.68, 0.84, 0.36), g2b(0.66, 0.88, 0.31), g2b(0.58, 0.91, 0.31)], 0.007, m["bakelite"], sides=8)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_aux_instrument_console.glb"), "AuxConsole", cube_size=0.50)


# ==============================================================================
# 4. bshu_mimic_panel_section.glb
#    Vertical RBMK Core Mimic Wall Section (1.90W x 3.20H x 0.72D, front +Z)
# ==============================================================================
def build_mimic_panel_section():
    b = CADBuilder("BShUMimicPanelSection")
    m = control_mats(b)

    b.add_box("MimicPlinth", (1.90, 0.14, 0.72), g2b(0.0, 0.07, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("MimicHazardBand", (1.91, 0.04, 0.73), g2b(0.0, 0.16, 0.0), m["hazard_yellow"], bevel=0.002)
    b.add_box("MimicBody", (1.84, 2.94, 0.66), g2b(0.0, 1.65, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("MimicRoofCap", (1.90, 0.08, 0.72), g2b(0.0, 3.16, 0.0), m["forged_steel"], bevel=0.003)

    # Central Open Mimic Display Bay Frame (0.0, 1.82, 0.32 -> 1.58 x 1.58m opening)
    fw, fh, ft = 1.58, 1.58, 0.075
    b.add_box("MimicBayBack", (fw - 0.04, fh - 0.04, 0.02), g2b(0.0, 1.82, 0.295), m["bakelite"], bevel=0.001)
    b.add_box("MimicTrimT", (fw + ft * 2.0, ft, 0.065), g2b(0.0, 1.82 + fh * 0.5 + ft * 0.5, 0.325), m["cast_iron"], bevel=0.003)
    b.add_box("MimicTrimB", (fw + ft * 2.0, ft, 0.065), g2b(0.0, 1.82 - fh * 0.5 - ft * 0.5, 0.325), m["cast_iron"], bevel=0.003)
    b.add_box("MimicTrimL", (ft, fh, 0.065), g2b(-(fw * 0.5 + ft * 0.5), 1.82, 0.325), m["cast_iron"], bevel=0.003)
    b.add_box("MimicTrimR", (ft, fh, 0.065), g2b(fw * 0.5 + ft * 0.5, 1.82, 0.325), m["cast_iron"], bevel=0.003)
    for bi in range(8):
        bx = -0.78 + bi * 0.222
        b.add_hex_bolt(f"MimicTopBolt_{bi}", 0.009, 0.014, g2b(bx, 1.82 + fh * 0.5 + ft * 0.5, 0.362), m["brass"])
        b.add_hex_bolt(f"MimicBotBolt_{bi}", 0.009, 0.014, g2b(bx, 1.82 - fh * 0.5 - ft * 0.5, 0.362), m["brass"])
    for si in range(6):
        sy = 1.15 + si * 0.268
        b.add_hex_bolt(f"MimicSideBoltL_{si}", 0.009, 0.014, g2b(-(fw * 0.5 + ft * 0.5), sy, 0.362), m["brass"])
        b.add_hex_bolt(f"MimicSideBoltR_{si}", 0.009, 0.014, g2b(fw * 0.5 + ft * 0.5, sy, 0.362), m["brass"])

    # Side structural channel pilasters & nameplate pad
    for sx in (-0.90, 0.90):
        b.add_box(f"MimicSideChannel_{int(sx*100)}", (0.06, 2.94, 0.06), g2b(sx, 1.65, 0.32), m["cast_iron"], bevel=0.002)
    b.add_box("MimicPlaquePad", (0.86, 0.09, 0.02), g2b(0.0, 2.71, 0.34), m["plaque_pad"], bevel=0.001)
    for ki in range(6):
        kx = -0.55 + ki * 0.22
        b.add_cyl(f"MimicKeySwitch_{ki}", 0.014, 0.022, g2b(kx, 0.96, 0.345), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    # Top Angled Annunciator Cornice (Y=2.76..3.10m) with 10 hooded status windows
    corn_piv = b.make_pivot("AnnuncCornice", g2b(0.0, 2.90, 0.36), rot_g2b(16.0, 0.0, 0.0))
    b.add_box("CorniceHousing", (1.82, 0.28, 0.22), g2b(0.0, 0.0, -0.06), m["cast_iron"], parent=corn_piv, bevel=0.003)
    for ai in range(10):
        ax = -0.74 + ai * 0.164
        lmat = m["led_red"] if ai in (0, 9) else (m["led_amber"] if ai % 3 == 1 else m["led_green"])
        b.add_box(f"CorniceCell_{ai}", (0.125, 0.075, 0.025), g2b(ax, 0.04, 0.052), lmat, parent=corn_piv, bevel=0.0015)
        b.add_box(f"CorniceBotCell_{ai}", (0.125, 0.055, 0.025), g2b(ax, -0.05, 0.052), m["led_amber"] if ai % 2 == 0 else m["led_green"], parent=corn_piv, bevel=0.0015)

    # Lower double steel relay doors + handles + edge bolts + louvers + top conduit risers
    for s_tag, dx in (("L", -0.43), ("R", 0.43)):
        b.add_box(f"LowerDoor_{s_tag}", (0.82, 0.72, 0.036), g2b(dx, 0.56, 0.32), m["forged_steel"], bevel=0.003)
        b.add_cyl(f"DoorLatch_{s_tag}", 0.020, 0.028, g2b(dx + (0.30 if s_tag == "L" else -0.30), 0.62, 0.345), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        for li in range(5):
            b.add_box(f"DoorLouver_{s_tag}_{li}", (0.64, 0.020, 0.018), g2b(dx, 0.30 + li * 0.052, 0.342), m["cast_iron"], bevel=0.001)
    for ri in range(6):
        rx = -0.68 + ri * 0.272
        b.add_cyl(f"MimicTopFlange_{ri}", 0.052, 0.03, g2b(rx, 3.21, -0.10), m["cast_iron"], verts=16)
        b.add_cyl(f"MimicTopPipe_{ri}", 0.032, 0.32, g2b(rx, 3.36, -0.10), m["copper_bus"] if ri % 2 == 0 else m["forged_steel"], verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_mimic_panel_section.glb"), "MimicPanel", cube_size=0.50)


# ==============================================================================
# 5. bshu_chart_recorder_cabinet.glb
#    Soviet KSP-4 Strip-Chart Recorder & Telemetry Cabinet (1.06W x 2.65H x 0.78D)
# ==============================================================================
def build_chart_recorder_cabinet():
    b = CADBuilder("BShUChartRecorderCabinet")
    m = control_mats(b)

    b.add_box("KSPPlinth", (1.06, 0.12, 0.78), g2b(0.0, 0.06, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("KSPChassis", (1.02, 2.46, 0.72), g2b(0.0, 1.35, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("KSPRoofCap", (1.06, 0.07, 0.78), g2b(0.0, 2.615, 0.0), m["forged_steel"], bevel=0.003)

    # 3 Stacked KSP-4 Strip-Chart Paper Recorder Bays
    for bi, by in enumerate((2.14, 1.56, 0.98)):
        b.add_box(f"ChartFrame_{bi}", (0.82, 0.44, 0.05), g2b(0.0, by, 0.35), m["cast_iron"], bevel=0.003)
        b.add_box(f"ChartCavity_{bi}", (0.72, 0.34, 0.03), g2b(0.0, by, 0.33), m["bakelite"], bevel=0.001)
        b.add_cyl(f"ChartRoll_{bi}", 0.068, 0.64, g2b(0.0, by, 0.34), m["ceramic_white"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
        b.add_box(f"ChartScaleBar_{bi}", (0.66, 0.035, 0.016), g2b(0.0, by + 0.11, 0.365), m["brass"], bevel=0.001)
        b.add_box(f"ChartPenCarriage_{bi}", (0.045, 0.045, 0.025), g2b(-0.14 + bi * 0.14, by + 0.04, 0.375), m["alarm_red"], bevel=0.001)
        b.add_box(f"ChartGlass_{bi}", (0.70, 0.32, 0.008), g2b(0.0, by, 0.382), m["glass_window"], bevel=0.001)
        b.add_cyl(f"ChartPilotLed_{bi}", 0.013, 0.018, g2b(0.36, by + 0.17, 0.378), m["led_green"] if bi != 1 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        for sx in (-0.39, 0.39):
            for sy in (-0.19, 0.19):
                b.add_hex_bolt(f"ChartBolt_{bi}_{int(sx*100)}_{int(sy*100)}", 0.007, 0.012, g2b(sx, by + sy, 0.380), m["brass"])

    # Lower relay panel + 6 edgewise meters + 8 toggle switches + bottom louvers
    for ei in range(6):
        ex = -0.35 + ei * 0.14
        b.add_box(f"EdgeMeter_{ei}", (0.095, 0.055, 0.025), g2b(ex, 0.62, 0.365), m["ceramic_white"], bevel=0.001)
        b.add_box(f"EdgeNeedle_{ei}", (0.012, 0.045, 0.012), g2b(ex + 0.015, 0.62, 0.382), m["alarm_red"], bevel=0.0005)
    for ti in range(8):
        tx = -0.35 + ti * 0.10
        b.add_cyl(f"RelayToggle_{ti}", 0.009, 0.026, g2b(tx, 0.50, 0.375), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8)
    for li in range(5):
        b.add_box(f"KSPLouver_{li}", (0.76, 0.020, 0.020), g2b(0.0, 0.22 + li * 0.045, 0.362), m["cast_iron"], bevel=0.001)

    for rx in (-0.30, 0.0, 0.30):
        b.add_cyl(f"TopGland_{int(rx*100)}", 0.042, 0.06, g2b(rx, 2.68, -0.10), m["brass"], verts=14)
        b.add_cyl(f"TopRiser_{int(rx*100)}", 0.024, 0.22, g2b(rx, 2.78, -0.10), m["cable_jacket"], verts=12)
    for sx in (-0.49, 0.49):
        b.add_box(f"KSPChannel_{int(sx*100)}", (0.05, 2.44, 0.05), g2b(sx, 1.35, 0.35), m["cast_iron"], bevel=0.002)
        for bi in range(8):
            b.add_hex_bolt(f"KSPSideBolt_{int(sx*100)}_{bi}", 0.008, 0.012, g2b(sx, 0.24 + bi * 0.32, 0.382), m["brass"])
    for bi in range(3):
        by = 2.14 - bi * 0.58
        for kx in (-0.28, 0.28):
            b.add_cyl(f"ChartKnob_{bi}_{int(kx*100)}", 0.014, 0.022, g2b(kx, by - 0.17, 0.385), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        b.add_box(f"ChartPlaquePad_{bi}", (0.28, 0.036, 0.016), g2b(0.0, by - 0.17, 0.380), m["plaque_pad"], bevel=0.001)
    for fi in range(4):
        fx = -0.36 + fi * 0.24
        b.add_cyl(f"KSPRelayLamp_{fi}", 0.014, 0.018, g2b(fx, 0.72, 0.378), m["led_green"] if fi != 2 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_chart_recorder_cabinet.glb"), "ChartCabinet", cube_size=0.50)


# ==============================================================================
# 6. bshu_overhead_lamp_baffle.glb
#    Ceiling-Anchored Soviet Egg-Crate Fluorescent Baffle (2.30L x 0.56W, Y=0..-0.42m)
# ==============================================================================
def build_overhead_lamp_baffle():
    b = CADBuilder("BShUOverheadLampBaffle")
    m = control_mats(b)

    # 4 Ceiling flanges + threaded suspension rods + central conduit J-box (origin Y=0.0 ceiling)
    for sx in (-0.86, 0.86):
        for sz in (-0.18, 0.18):
            b.add_cyl(f"CeilRose_{int(sx*100)}_{int(sz*100)}", 0.048, 0.022, g2b(sx, -0.011, sz), m["cast_iron"], verts=16)
            b.add_cyl(f"SuspRod_{int(sx*100)}_{int(sz*100)}", 0.012, 0.22, g2b(sx, -0.12, sz), m["forged_steel"], verts=12)
            b.add_hex_bolt(f"RodNut_{int(sx*100)}_{int(sz*100)}", 0.018, 0.020, g2b(sx, -0.225, sz), m["brass"], rot=(0.0, 0.0, 0.0))

    b.add_cyl("ConduitJunctionHub", 0.078, 0.09, g2b(0.0, -0.045, 0.0), m["cast_iron"], verts=18)
    b.add_box("UpperReflectorHood", (2.30, 0.07, 0.54), g2b(0.0, -0.265, 0.0), m["enamel_olive"], bevel=0.004)
    b.add_box("HoodTrimSideF", (2.32, 0.11, 0.028), g2b(0.0, -0.34, 0.27), m["cast_iron"], bevel=0.002)
    b.add_box("HoodTrimSideB", (2.32, 0.11, 0.028), g2b(0.0, -0.34, -0.27), m["cast_iron"], bevel=0.002)
    b.add_box("HoodEndCapL", (0.04, 0.12, 0.56), g2b(-1.14, -0.34, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("HoodEndCapR", (0.04, 0.12, 0.56), g2b(1.14, -0.34, 0.0), m["cast_iron"], bevel=0.002)

    # Twin long fluorescent tubes + 4 bakelite tombstones
    for tz in (-0.12, 0.12):
        b.add_cyl(f"FluorTube_{int(tz*100)}", 0.024, 2.12, g2b(0.0, -0.325, tz), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
        for ex in (-1.08, 1.08):
            b.add_box(f"Tombstone_{int(tz*100)}_{int(ex*100)}", (0.04, 0.055, 0.048), g2b(ex, -0.32, tz), m["bakelite"], bevel=0.002)

    # Dense Egg-Crate Steel Anti-Glare Louver Grid (14 cross vanes x 2 longitudinal vanes + rivets)
    for lv in (-0.09, 0.09):
        b.add_box(f"LongBaffleVane_{int(lv*100)}", (2.22, 0.065, 0.010), g2b(0.0, -0.385, lv), m["forged_steel"], bevel=0.001)
    for bi in range(15):
        bx = -1.05 + bi * 0.15
        b.add_box(f"CrossBaffle_{bi}", (0.012, 0.072, 0.52), g2b(bx, -0.385, 0.0), m["forged_steel"], bevel=0.001)
        for sz in (-0.27, 0.27):
            b.add_hex_bolt(f"BaffleRivet_{bi}_{int(sz*100)}", 0.005, 0.008, g2b(bx, -0.35, sz), m["brass"])
    for sx in (-0.86, 0.86):
        for sz in (-0.18, 0.18):
            b.add_cyl(f"Turnbuckle_{int(sx*100)}_{int(sz*100)}", 0.022, 0.07, g2b(sx, -0.12, sz), m["brass"], verts=12)
    for bx in (-0.64, -0.22, 0.22, 0.64):
        b.add_box(f"BallastHousing_{int(bx*100)}", (0.24, 0.055, 0.24), g2b(bx, -0.21, 0.0), m["cast_iron"], bevel=0.002)
        b.add_cyl(f"BallastCapacitor_{int(bx*100)}", 0.024, 0.05, g2b(bx + 0.06, -0.175, 0.06), m["chrome_bezel"], verts=14)
        b.add_hex_bolt(f"EndBoltL_{int(bx*100)}", 0.007, 0.010, g2b(bx, -0.34, 0.29), m["brass"])
        b.add_hex_bolt(f"EndBoltR_{int(bx*100)}", 0.007, 0.010, g2b(bx, -0.34, -0.29), m["brass"])
    for cx in (-0.42, 0.42):
        b.add_swept_tube(f"HoodConduit_{int(cx*100)}", [g2b(0.0, -0.04, 0.0), g2b(cx * 0.6, -0.12, 0.0), g2b(cx, -0.22, 0.0)], 0.016, m["cable_jacket"], sides=8)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_overhead_lamp_baffle.glb"), "LampBaffle", cube_size=0.45)


# ==============================================================================
# 7. bshu_armored_archway_frame.glb
#    Heavy Stepped Armored Portal Surround (3.42W x 3.16H x 0.54D, 2.96x2.85m opening)
# ==============================================================================
def build_armored_archway_frame():
    b = CADBuilder("BShUArmoredArchwayFrame")
    m = control_mats(b)

    # Twin stepped cast-iron jamb columns (X = ±1.56) + floor anchor shoes + 12 brass bolts
    for sx in (-1.0, 1.0):
        jx = sx * 1.56
        b.add_box(f"JambFootShoe_{int(sx)}", (0.34, 0.14, 0.60), g2b(jx, 0.07, 0.0), m["cast_iron"], bevel=0.004)
        for bx in (-0.11, 0.11):
            for bz in (-0.23, 0.23):
                b.add_hex_bolt(f"ShoeBolt_{int(sx)}_{int(bx*100)}_{int(bz*100)}", 0.012, 0.020, g2b(jx + bx, 0.145, bz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"JambOuterPier_{int(sx)}", (0.24, 2.96, 0.48), g2b(jx, 1.56, 0.0), m["cast_iron"], bevel=0.004)
        b.add_box(f"JambInnerStop_{int(sx)}", (0.09, 2.86, 0.36), g2b(jx - sx * 0.11, 1.43, 0.0), m["forged_steel"], bevel=0.003)
        b.add_box(f"JambRubberSeal_{int(sx)}", (0.04, 2.82, 0.08), g2b(jx - sx * 0.15, 1.41, 0.0), m["bakelite"], bevel=0.002)
        for bi in range(6):
            by = 0.35 + bi * 0.46
            b.add_hex_bolt(f"JambFaceBoltF_{int(sx)}_{bi}", 0.009, 0.014, g2b(jx, by, 0.245), m["brass"])
            b.add_hex_bolt(f"JambFaceBoltB_{int(sx)}_{bi}", 0.009, 0.014, g2b(jx, by, -0.245), m["brass"])
            b.add_hex_bolt(f"JambInnerBoltF_{int(sx)}_{bi}", 0.007, 0.012, g2b(jx - sx * 0.11, by, 0.185), m["brass"])
            b.add_hex_bolt(f"JambInnerBoltB_{int(sx)}_{bi}", 0.007, 0.012, g2b(jx - sx * 0.11, by, -0.185), m["brass"])
        # Side vertical conduit riser + brass clamps + hinge lugs
        b.add_cyl(f"JambConduit_{int(sx)}", 0.022, 2.74, g2b(jx + sx * 0.14, 1.48, 0.16), m["forged_steel"], verts=14)
        for cy in (0.60, 1.48, 2.36):
            b.add_box(f"ConduitClamp_{int(sx)}_{int(cy*100)}", (0.055, 0.032, 0.065), g2b(jx + sx * 0.14, cy, 0.16), m["brass"], bevel=0.001)
            b.add_box(f"ArmorLug_{int(sx)}_{int(cy*100)}", (0.045, 0.11, 0.08), g2b(jx - sx * 0.13, cy, 0.20), m["cast_iron"], bevel=0.002)
    b.add_box("ThresholdSteelSill", (3.00, 0.018, 0.46), g2b(0.0, 0.009, 0.0), m["forged_steel"], bevel=0.002)
    for ti in range(4):
        b.add_box(f"ThresholdTread_{ti}", (2.86, 0.006, 0.045), g2b(0.0, 0.020, -0.15 + ti * 0.10), m["brass"], bevel=0.001)

    # Top heavy steel lintel beam (Y = 2.94m) + corner gussets + front/back hazard brow strips + cable glands
    b.add_box("LintelMainBeam", (3.44, 0.24, 0.52), g2b(0.0, 2.97, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("LintelTopFlange", (3.50, 0.05, 0.56), g2b(0.0, 3.11, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("LintelRubberSeal", (2.94, 0.04, 0.08), g2b(0.0, 2.84, 0.0), m["bakelite"], bevel=0.002)
    for sz in (-0.265, 0.265):
        b.add_box(f"HazardBrowStrip_{int(sz*100)}", (3.12, 0.095, 0.028), g2b(0.0, 2.89, sz), m["hazard_yellow"], bevel=0.002)
        for bi in range(8):
            bx = -1.40 + bi * 0.40
            b.add_hex_bolt(f"LintelBolt_{int(sz*100)}_{bi}", 0.010, 0.016, g2b(bx, 3.01, sz), m["brass"])
    for sx in (-1.0, 1.0):
        b.add_box(f"CornerGusset_{int(sx)}", (0.28, 0.28, 0.34), g2b(sx * 1.38, 2.77, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, sx * 45.0), bevel=0.002)
        b.add_cyl(f"HeaderGland_{int(sx)}", 0.042, 0.08, g2b(sx * 0.90, 3.15, 0.0), m["brass"], verts=14)
        b.add_cyl(f"HeaderPipe_{int(sx)}", 0.024, 0.28, g2b(sx * 0.90, 3.24, 0.0), m["copper_bus"], verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_armored_archway_frame.glb"), "ArchFrame", cube_size=0.50)


# ==============================================================================
# 8. bshu_overhead_cable_tray.glb
#    Ceiling-Anchored Steel Cable Ladder & Pipe Trunk (3.40L x 0.54W, Y=0..-0.48m)
# ==============================================================================
def build_overhead_cable_tray():
    b = CADBuilder("BShUOverheadCableTray")
    m = control_mats(b)

    # 4 Ceiling anchor flanges + threaded suspension rods + cross hanger yokes (origin Y=0 ceiling)
    for sx in (-1.35, 1.35):
        for sz in (-0.25, 0.25):
            b.add_cyl(f"TrayCeilFlange_{int(sx*100)}_{int(sz*100)}", 0.045, 0.022, g2b(sx, -0.011, sz), m["cast_iron"], verts=16)
            b.add_cyl(f"TraySuspRod_{int(sx*100)}_{int(sz*100)}", 0.011, 0.42, g2b(sx, -0.22, sz), m["forged_steel"], verts=10)
            b.add_hex_bolt(f"TrayRodNut_{int(sx*100)}_{int(sz*100)}", 0.017, 0.020, g2b(sx, -0.43, sz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"TrayHangerBar_{int(sx*100)}", (0.045, 0.032, 0.56), g2b(sx, -0.415, 0.0), m["cast_iron"], bevel=0.002)

    # Twin C-Channel Side Stringers running along X + 15 cross rungs + bolts
    for sz in (-0.24, 0.24):
        b.add_box(f"TraySideRail_{int(sz*100)}", (3.40, 0.085, 0.028), g2b(0.0, -0.365, sz), m["forged_steel"], bevel=0.002)
    for ri in range(15):
        rx = -1.54 + ri * 0.22
        b.add_box(f"TrayRung_{ri}", (0.028, 0.022, 0.48), g2b(rx, -0.39, 0.0), m["cast_iron"], bevel=0.001)
        for sz in (-0.24, 0.24):
            b.add_hex_bolt(f"RungRivet_{ri}_{int(sz*100)}", 0.006, 0.010, g2b(rx, -0.365, sz + (0.016 if sz > 0 else -0.016)), m["brass"])

    # 5 Heavy Coax/Power Cable Bundles + 2 Copper Control Air Pipes + U-Bolt Clamps along X
    for bi, bz in enumerate((-0.17, -0.09, 0.0, 0.09, 0.17)):
        cmat = m["copper_bus"] if bi in (1, 3) else m["cable_jacket"]
        rad = 0.020 if bi in (1, 3) else 0.026
        b.add_cyl(f"TrayCableRun_{bi}", rad, 3.42, g2b(0.0, -0.34, bz), cmat, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    for ci, cx in enumerate((-1.20, -0.40, 0.40, 1.20)):
        b.add_box(f"CableClampStrap_{ci}", (0.032, 0.060, 0.44), g2b(cx, -0.34, 0.0), m["brass"], bevel=0.002)
        b.add_box(f"TraySplicePlateL_{ci}", (0.08, 0.065, 0.016), g2b(cx, -0.365, -0.262), m["cast_iron"], bevel=0.001)
        b.add_box(f"TraySplicePlateR_{ci}", (0.08, 0.065, 0.016), g2b(cx, -0.365, 0.262), m["cast_iron"], bevel=0.001)
        for cz in (-0.19, 0.19):
            b.add_hex_bolt(f"ClampNut_{ci}_{int(cz*100)}", 0.007, 0.014, g2b(cx, -0.305, cz), m["chrome_bezel"], rot=(0.0, 0.0, 0.0))
            b.add_hex_bolt(f"SpliceBolt_{ci}_{int(cz*100)}", 0.007, 0.014, g2b(cx, -0.365, (0.275 if cz > 0 else -0.275)), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_overhead_cable_tray.glb"), "CableTray", cube_size=0.45)


# ==============================================================================
# 9. bshu_floor_cable_duct_plate.glb
#    Bolted Steel Floor Cable Duct Cover (2.70L x 0.34W x 0.032H, along X, Y=0)
# ==============================================================================
def build_floor_cable_duct_plate():
    b = CADBuilder("BShUFloorCableDuctPlate")
    m = control_mats(b)

    # Outer beveled cast-iron ramp rails + hazard warning edges
    b.add_box("DuctSubPan", (2.70, 0.016, 0.34), g2b(0.0, 0.008, 0.0), m["cast_iron"], bevel=0.002)
    for sz in (-0.155, 0.155):
        b.add_box(f"DuctRampRail_{int(sz*100)}", (2.70, 0.024, 0.032), g2b(0.0, 0.012, sz), m["hazard_yellow"], bevel=0.003)

    # 4 Segmented Steel Access Lids w/ dense non-slip ribs, splice bars, lifting grommets & countersunk brass bolts
    for li in range(4):
        lx = -0.99 + li * 0.66
        b.add_box(f"DuctLid_{li}", (0.635, 0.018, 0.265), g2b(lx, 0.022, 0.0), m["forged_steel"], bevel=0.002)
        for ri in range(10):
            rx = lx - 0.27 + ri * 0.060
            b.add_box(f"DuctTreadRib_{li}_{ri}", (0.016, 0.005, 0.19), g2b(rx, 0.032, 0.0), m["cast_iron"], bevel=0.001)
        for sx in (-0.27, 0.27):
            b.add_cyl(f"LiftGrommet_{li}_{int(sx*100)}", 0.014, 0.008, g2b(lx + sx, 0.031, 0.0), m["bakelite"], verts=12)
            for sz in (-0.105, 0.105):
                b.add_hex_bolt(f"LidBolt_{li}_{int(sx*100)}_{int(sz*100)}", 0.008, 0.010, g2b(lx + sx, 0.032, sz), m["brass"], rot=(0.0, 0.0, 0.0))
                b.add_hex_bolt(f"RailBolt_{li}_{int(sx*100)}_{int(sz*100)}", 0.007, 0.010, g2b(lx + sx, 0.026, (0.155 if sz > 0 else -0.155)), m["chrome_bezel"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_floor_cable_duct_plate.glb"), "FloorDuct", cube_size=0.45)


# ==============================================================================
# 10. bshu_shift_supervisor_station.glb
#     Shift Supervisor Log Credenza & RTA-80 Teletype Dispatch Desk (1.86W x 1.18H x 0.82D)
# ==============================================================================
def build_shift_supervisor_station():
    b = CADBuilder("BShUShiftSupervisorStation")
    m = control_mats(b)

    # Tubular steel leg frames + foot pads + twin pedestals + desktop (Y = 0.78m)
    for sx in (-0.86, -0.32, 0.32, 0.86):
        for sz in (-0.34, 0.34):
            b.add_cyl(f"DeskLeg_{int(sx*100)}_{int(sz*100)}", 0.022, 0.74, g2b(sx, 0.37, sz), m["cast_iron"], verts=14)
            b.add_cyl(f"DeskFoot_{int(sx*100)}_{int(sz*100)}", 0.034, 0.020, g2b(sx, 0.010, sz), m["brass"], verts=16)
    b.add_box("LeftDrawerPedestal", (0.50, 0.56, 0.68), g2b(-0.60, 0.44, 0.0), m["enamel_olive"], bevel=0.004)
    for dy in (0.28, 0.54):
        b.add_box(f"LeftDrawerFront_{int(dy*100)}", (0.44, 0.22, 0.024), g2b(-0.60, dy, 0.345), m["forged_steel"], bevel=0.002)
        b.add_box(f"LeftDrawerPull_{int(dy*100)}", (0.18, 0.020, 0.022), g2b(-0.60, dy, 0.365), m["chrome_bezel"], bevel=0.002)
    b.add_box("RightRelayPedestal", (0.50, 0.56, 0.68), g2b(0.60, 0.44, 0.0), m["enamel_olive"], bevel=0.004)
    for li in range(5):
        b.add_box(f"RightPedLouver_{li}", (0.36, 0.020, 0.020), g2b(0.60, 0.28 + li * 0.06, 0.348), m["cast_iron"], bevel=0.001)
    b.add_box("CredenzaWorktop", (1.86, 0.06, 0.82), g2b(0.0, 0.76, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("WorktopMat", (1.78, 0.010, 0.72), g2b(0.0, 0.794, 0.02), m["bakelite"], bevel=0.002)

    # Left Tabletop: 1984 Soviet RTA-80 Teletype Dot-Matrix Printer (-0.46, 0.80, -0.04)
    b.add_box("TeletypeBaseChassis", (0.62, 0.14, 0.48), g2b(-0.46, 0.87, -0.06), m["enamel_olive"], bevel=0.004)
    b.add_box("TeletypeHoodUpper", (0.58, 0.16, 0.28), g2b(-0.46, 1.00, -0.14), m["forged_steel"], bevel=0.004)
    b.add_cyl("TeletypePlatenRoller", 0.036, 0.48, g2b(-0.46, 1.03, -0.12), m["bakelite"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    b.add_cyl("TeletypePlatenKnobL", 0.024, 0.030, g2b(-0.74, 1.03, -0.12), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("TeletypePlatenKnobR", 0.024, 0.030, g2b(-0.18, 1.03, -0.12), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_box("TeletypePaperRoll", (0.42, 0.16, 0.012), g2b(-0.46, 1.13, -0.15), m["ceramic_white"], rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.001)
    b.add_cyl("TeletypeTearBar", 0.007, 0.46, g2b(-0.46, 1.09, -0.10), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    b.add_cyl("TeletypeLedG", 0.010, 0.014, g2b(-0.22, 0.96, 0.01), m["led_green"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    b.add_cyl("TeletypeLedA", 0.010, 0.014, g2b(-0.18, 0.96, 0.01), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    # 3x10 sculpted mechanical teletype keys
    for r in range(3):
        for c in range(10):
            kx = -0.66 + c * 0.044
            kz = 0.05 + r * 0.042
            b.add_box(f"TTKey_{r}_{c}", (0.030, 0.022, 0.028), g2b(kx, 0.85 + (2 - r) * 0.012, kz), m["alarm_red"] if (r == 0 and c == 9) else m["bakelite"], bevel=0.002)

    # Right Tabletop: Stacked Crimson Logbooks + Articulated Desk Work Lamp + Stainless Thermos & Mug
    b.add_box("LogbookCoverBot", (0.30, 0.032, 0.38), g2b(0.24, 0.816, 0.06), m["alarm_red"], rot=rot_g2b(0.0, 6.0, 0.0), bevel=0.002)
    b.add_box("LogbookPagesBot", (0.28, 0.024, 0.36), g2b(0.24, 0.816, 0.06), m["ceramic_white"], rot=rot_g2b(0.0, 6.0, 0.0), bevel=0.001)
    b.add_box("LogbookCoverTop", (0.28, 0.028, 0.34), g2b(0.26, 0.846, 0.04), m["enamel_olive"], rot=rot_g2b(0.0, -10.0, 0.0), bevel=0.002)
    b.add_cyl("DeskLampBase", 0.085, 0.032, g2b(0.68, 0.816, -0.18), m["cast_iron"], verts=20)
    b.add_cyl("DeskLampArm", 0.011, 0.36, g2b(0.66, 0.99, -0.14), m["brass"], rot=rot_g2b(18.0, 0.0, 8.0), verts=12)
    b.add_box("DeskLampShade", (0.22, 0.085, 0.14), g2b(0.62, 1.16, -0.06), m["enamel_olive"], rot=rot_g2b(16.0, 0.0, 0.0), bevel=0.004)
    b.add_cyl("DeskLampBulb", 0.024, 0.14, g2b(0.62, 1.12, -0.06), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    b.add_cyl("SovietThermosBody", 0.052, 0.28, g2b(0.72, 0.94, 0.14), m["chrome_bezel"], verts=22)
    b.add_cyl("SovietThermosCupCap", 0.054, 0.065, g2b(0.72, 1.09, 0.14), m["alarm_red"], verts=22)
    b.add_cyl("TeaMugBody", 0.040, 0.095, g2b(0.56, 0.848, 0.22), m["ceramic_white"], verts=18)
    b.add_box("CredenzaBackModesty", (1.42, 0.48, 0.03), g2b(0.0, 0.46, -0.32), m["forged_steel"], bevel=0.002)
    for bi in range(8):
        bx = -0.64 + bi * 0.182
        b.add_hex_bolt(f"CredenzaBackBolt_{bi}", 0.008, 0.012, g2b(bx, 0.65, -0.34), m["brass"])
    for si in range(4):
        sx = -0.68 + si * 0.14
        b.add_box(f"TeletypeDialBadge_{si}", (0.032, 0.018, 0.016), g2b(sx, 0.96, 0.01), m["brass"], bevel=0.001)
    for dy in (0.28, 0.54):
        b.add_cyl(f"LeftDrawerLock_{int(dy*100)}", 0.012, 0.018, g2b(-0.42, dy + 0.06, 0.358), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_shift_supervisor_station.glb"), "SupervisorStation", cube_size=0.45)


def main():
    builders = [
        build_cctv_monitor_bay,
        build_reactor_control_desk,
        build_aux_instrument_console,
        build_mimic_panel_section,
        build_chart_recorder_cabinet,
        build_overhead_lamp_baffle,
        build_armored_archway_frame,
        build_overhead_cable_tray,
        build_floor_cable_duct_plate,
        build_shift_supervisor_station,
    ]
    results = []
    for fn in builders:
        results.append(fn())
    print(f"[FORGE-CONTROL-ROOM] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
