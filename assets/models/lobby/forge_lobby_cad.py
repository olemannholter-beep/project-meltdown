"""Blender 5.3 Hard-Surface CAD Forge: Floor 1 Retro-Soviet Security Lobby (6 GLB Assemblies).

Exports SIX 90-140+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/lobby/:
  1. lobby_security_booth.glb        (walnut + cream KGB security desk w/ clear glass, banker lamp, CRT shroud)
  2. lobby_soviet_turnstile.glb      (PROPUK tripod turnstile w/ stainless barrier arms & badge pads)
  3. lobby_main_entrance_portal.glb  (bronze double entrance doors, glass-block grid, Peace-Atom crest)
  4. lobby_waiting_bench_set.glb     (chrome cantilever bench, burgundy vinyl cushions, Pravda table, planter)
  5. lobby_honor_board_display.glb   (walnut-and-brass Board of Honor showcase w/ open display aperture)
  6. lobby_soviet_chandelier.glb     (ceiling-anchored Y=0..-0.68m brass & 8-globe opal chandelier)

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


def lobby_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.10, 0.11, 0.11, 1.0), metallic=0.80, roughness=0.50),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.72, 0.75, 0.76, 1.0), metallic=0.94, roughness=0.18),
        "brass": b.make_mat("brass", (0.64, 0.49, 0.18, 1.0), metallic=0.88, roughness=0.28),
        "wood_walnut": b.make_mat("wood_walnut", (0.28, 0.17, 0.10, 1.0), metallic=0.04, roughness=0.42),
        "enamel_cream": b.make_mat("enamel_cream", (0.68, 0.65, 0.56, 1.0), metallic=0.08, roughness=0.44),
        "terrazzo_stone": b.make_mat("terrazzo_stone", (0.62, 0.59, 0.52, 1.0), metallic=0.04, roughness=0.50),
        "vinyl_burgundy": b.make_mat("vinyl_burgundy", (0.36, 0.12, 0.11, 1.0), metallic=0.02, roughness=0.44),
        "bakelite": b.make_mat("bakelite", (0.07, 0.07, 0.07, 1.0), metallic=0.05, roughness=0.30),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.10, 0.09, 1.0), metallic=0.14, roughness=0.36),
        "aged_paper": b.make_mat("aged_paper", (0.86, 0.82, 0.70, 1.0), metallic=0.0, roughness=0.85),
        "plant_foliage": b.make_mat("plant_foliage", (0.14, 0.28, 0.16, 1.0), metallic=0.02, roughness=0.56),
        "enamel_green_shade": b.make_mat("enamel_green_shade", (0.10, 0.32, 0.19, 1.0), metallic=0.12, roughness=0.26),
        "glass_window": b.make_mat("glass_window", (0.76, 0.88, 0.84, 1.0), metallic=0.05, roughness=0.08, alpha=0.18),
        "glass_block_glow": b.make_mat("glass_block_glow", (0.56, 0.69, 0.77, 1.0), metallic=0.04, roughness=0.22, emission=(0.52, 0.70, 0.84, 1.0), emission_strength=1.2),
        "lamp_bulb": b.make_mat("lamp_bulb", (0.96, 0.90, 0.76, 1.0), metallic=0.02, roughness=0.18, emission=(1.0, 0.84, 0.58, 1.0), emission_strength=2.4),
        "led_green": b.make_mat("led_green", (0.15, 0.85, 0.35, 1.0), metallic=0.05, roughness=0.22, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=2.4),
        "led_amber": b.make_mat("led_amber", (0.90, 0.60, 0.10, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.68, 0.08, 1.0), emission_strength=2.2),
        "led_red": b.make_mat("led_red", (0.92, 0.12, 0.12, 1.0), metallic=0.05, roughness=0.22, emission=(1.0, 0.16, 0.16, 1.0), emission_strength=2.4),
        "plaque_pad": b.make_mat("plaque_pad", (0.09, 0.11, 0.10, 1.0), metallic=0.35, roughness=0.58),
    }


def add_open_crt_shroud(b, prefix, w, h, d, m, parent, brass_bolts=True):
    frame_t = 0.036
    b.add_box(f"{prefix}_Hood", (w + 0.05, h + 0.05, d * 0.72), g2b(0.0, 0.0, -d * 0.38), m["enamel_cream"], parent=parent, bevel=0.004)
    b.add_box(f"{prefix}_ScreenBack", (w - 0.02, h - 0.02, 0.020), g2b(0.0, 0.0, -0.020), m["bakelite"], parent=parent, bevel=0.001)
    b.add_box(f"{prefix}_BezelT", (w + frame_t * 2.0, frame_t, 0.044), g2b(0.0, h * 0.5 + frame_t * 0.5, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelB", (w + frame_t * 2.0, frame_t, 0.044), g2b(0.0, -(h * 0.5 + frame_t * 0.5), 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelL", (frame_t, h, 0.044), g2b(-(w * 0.5 + frame_t * 0.5), 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelR", (frame_t, h, 0.044), g2b(w * 0.5 + frame_t * 0.5, 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    if brass_bolts:
        for sx in (-1.0, 1.0):
            for sy in (-1.0, 1.0):
                b.add_hex_bolt(
                    f"{prefix}_Bolt_{int(sx)}_{int(sy)}",
                    0.005,
                    0.008,
                    g2b(sx * (w * 0.5 + frame_t * 0.5), sy * (h * 0.5 + frame_t * 0.5), 0.024),
                    m["brass"],
                    parent=parent,
                )


# ==============================================================================
# 1. lobby_security_booth.glb
#    Clean Retro-Soviet Security Reception Kiosk (3.10W x 2.58H x 2.10D, front +Z)
# ==============================================================================
def build_security_booth():
    b = CADBuilder("LobbySecurityBooth")
    m = lobby_mats(b)

    # Brushed brass floor plinth + walnut wainscot lower booth wrap (back open internally with interior desk)
    b.add_box("FrontPlinth", (3.12, 0.12, 0.14), g2b(0.0, 0.06, 0.96), m["brass"], bevel=0.003)
    b.add_box("SidePlinthL", (0.14, 0.12, 2.08), g2b(-1.49, 0.06, 0.0), m["brass"], bevel=0.003)
    b.add_box("SidePlinthR", (0.14, 0.12, 2.08), g2b(1.49, 0.06, 0.0), m["brass"], bevel=0.003)

    # Lower walnut & cream counter walls (front Z=+0.95, left X=-1.48, right X=+1.48, rear back wall Z=-0.95)
    b.add_box("FrontCounterWalnut", (3.08, 0.90, 0.16), g2b(0.0, 0.56, 0.95), m["wood_walnut"], bevel=0.004)
    b.add_box("FrontCounterTrim", (3.14, 0.06, 0.28), g2b(0.0, 1.02, 0.96), m["enamel_cream"], bevel=0.004)
    b.add_box("SideWallL", (0.16, 0.90, 2.04), g2b(-1.48, 0.56, 0.0), m["wood_walnut"], bevel=0.004)
    b.add_box("SideWallR", (0.16, 0.90, 2.04), g2b(1.48, 0.56, 0.0), m["wood_walnut"], bevel=0.004)
    b.add_box("SideCounterTrimL", (0.24, 0.06, 2.08), g2b(-1.48, 1.02, 0.0), m["enamel_cream"], bevel=0.004)
    b.add_box("SideCounterTrimR", (0.24, 0.06, 2.08), g2b(1.48, 1.02, 0.0), m["enamel_cream"], bevel=0.004)
    b.add_box("RearWallBase", (3.08, 2.24, 0.16), g2b(0.0, 1.12, -0.98), m["enamel_cream"], bevel=0.004)

    # Decorative front fluted walnut slats & brass sill strip + pass-through tray
    for fi in range(11):
        fx = -1.30 + fi * 0.26
        b.add_box(f"FrontFlute_{fi}", (0.045, 0.72, 0.025), g2b(fx, 0.56, 1.035), m["brass"] if fi % 5 == 0 else m["cast_iron"], bevel=0.002)
    b.add_box("PassThroughRecess", (0.58, 0.045, 0.34), g2b(0.0, 1.06, 0.95), m["chrome_bezel"], bevel=0.003)
    b.add_box("PassThroughSlotL", (0.03, 0.06, 0.30), g2b(-0.28, 1.08, 0.95), m["brass"], bevel=0.002)
    b.add_box("PassThroughSlotR", (0.03, 0.06, 0.30), g2b(0.28, 1.08, 0.95), m["brass"], bevel=0.002)

    # Vertical brass-and-steel window mullions (Y = 1.05..2.22m) framing clear booth glass panes
    for mx in (-1.48, -0.62, 0.62, 1.48):
        b.add_box(f"FrontMullion_{int(mx*100)}", (0.065, 1.18, 0.065), g2b(mx, 1.64, 0.95), m["brass"], bevel=0.003)
        b.add_hex_bolt(f"MullionBotBolt_{int(mx*100)}", 0.008, 0.014, g2b(mx, 1.10, 0.988), m["cast_iron"])
        b.add_hex_bolt(f"MullionTopBolt_{int(mx*100)}", 0.008, 0.014, g2b(mx, 2.18, 0.988), m["cast_iron"])
    for mz in (-0.92, 0.0):
        b.add_box(f"SideMullionL_{int(mz*100)}", (0.065, 1.18, 0.065), g2b(-1.48, 1.64, mz), m["brass"], bevel=0.003)
        b.add_box(f"SideMullionR_{int(mz*100)}", (0.065, 1.18, 0.065), g2b(1.48, 1.64, mz), m["brass"], bevel=0.003)

    # Clear front & side security glass panes (no overlapping glass in pass-through opening)
    b.add_box("GlassFrontL", (0.78, 1.12, 0.012), g2b(-1.05, 1.64, 0.95), m["glass_window"], bevel=0.001)
    b.add_box("GlassFrontR", (0.78, 1.12, 0.012), g2b(1.05, 1.64, 0.95), m["glass_window"], bevel=0.001)
    b.add_box("GlassFrontCenterUpper", (1.16, 0.94, 0.012), g2b(0.0, 1.73, 0.95), m["glass_window"], bevel=0.001)
    b.add_box("GlassSideL", (0.012, 1.12, 1.80), g2b(-1.48, 1.64, 0.02), m["glass_window"], bevel=0.001)
    b.add_box("GlassSideR", (0.012, 1.12, 1.80), g2b(1.48, 1.64, 0.02), m["glass_window"], bevel=0.001)

    # Circular Brass Speaking Grille on Center Glass (0.0, 1.56, 0.95)
    b.add_torus("SpeakGrilleRing", 0.095, 0.012, g2b(0.0, 1.56, 0.95), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=10)
    b.add_cyl("SpeakGrilleDisc", 0.088, 0.018, g2b(0.0, 1.56, 0.95), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    for si in range(6):
        ang = 2.0 * math.pi * si / 6.0
        b.add_hex_bolt(f"SpeakStud_{si}", 0.006, 0.022, g2b(math.cos(ang) * 0.056, 1.56 + math.sin(ang) * 0.056, 0.95), m["cast_iron"])

    # Overhead Canopy Fascia (Y=2.22..2.58m) w/ louvered vents, indicator lamps, plaque pad
    b.add_box("CanopyRoof", (3.24, 0.34, 2.18), g2b(0.0, 2.40, -0.02), m["enamel_cream"], bevel=0.005)
    b.add_box("CanopyBrassTrim", (3.26, 0.045, 2.20), g2b(0.0, 2.25, -0.02), m["brass"], bevel=0.002)
    b.add_box("CanopySignPad", (1.60, 0.22, 0.03), g2b(0.0, 2.41, 1.075), m["plaque_pad"], bevel=0.002)
    b.add_cyl("CanopyLampL", 0.032, 0.035, g2b(-1.12, 2.41, 1.075), m["led_green"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("CanopyLampR", 0.032, 0.035, g2b(1.12, 2.41, 1.075), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    for bi in range(8):
        bx = -1.36 + bi * 0.388
        b.add_hex_bolt(f"CanopyRivet_{bi}", 0.009, 0.012, g2b(bx, 2.52, 1.075), m["brass"])

    # Vertical brass corner trim flutes on exterior booth piers
    for cx_b in (-1.54, 1.54):
        for cz_b in (-0.98, 0.98):
            b.add_box(f"ExtCornerFlute_{int(cx_b*100)}_{int(cz_b*100)}", (0.045, 2.22, 0.045), g2b(cx_b, 1.12, cz_b), m["brass"], bevel=0.002)

    # Interior Guard Desk Worktop (Y=0.82m) + Banker Lamp + Sculpted Rotary Phone + Pass Card + Key Locker + Open CRT Shroud!
    b.add_box("InteriorDeskTop", (2.82, 0.05, 0.66), g2b(0.0, 0.80, 0.44), m["wood_walnut"], bevel=0.003)
    # Banker's lamp on right desk (+0.78, 0.82, 0.42)
    b.add_cyl("BankerBase", 0.085, 0.035, g2b(0.78, 0.84, 0.42), m["brass"], verts=20)
    b.add_cyl("BankerStem", 0.012, 0.26, g2b(0.78, 0.97, 0.42), m["brass"], verts=14)
    b.add_box("BankerShade", (0.24, 0.09, 0.14), g2b(0.78, 1.12, 0.44), m["enamel_green_shade"], rot=rot_g2b(14.0, 0.0, 0.0), bevel=0.004)
    b.add_cyl("BankerBulb", 0.025, 0.16, g2b(0.78, 1.08, 0.44), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    # Sculpted 1984 Soviet Rotary Desk Phone at (+0.18, 0.825, 0.48)
    b.add_box("PhoneFootBase", (0.18, 0.024, 0.21), g2b(0.18, 0.837, 0.48), m["bakelite"], bevel=0.004)
    b.add_box("PhoneUpperShell", (0.16, 0.068, 0.17), g2b(0.18, 0.875, 0.475), m["bakelite"], rot=rot_g2b(14.0, 0.0, 0.0), bevel=0.005)
    b.add_cyl("PhoneDialRing", 0.050, 0.016, g2b(0.18, 0.905, 0.52), m["brass"], rot=rot_g2b(28.0, 0.0, 0.0), verts=24)
    b.add_cyl("PhoneDialDisc", 0.042, 0.018, g2b(0.18, 0.909, 0.523), m["chrome_bezel"], rot=rot_g2b(28.0, 0.0, 0.0), verts=22)
    for fi_p in range(10):
        ang_p = 0.45 + fi_p * 0.46
        px = 0.18 + math.cos(ang_p) * 0.030
        pz_off = math.sin(ang_p) * 0.030
        b.add_cyl(f"PhoneFingerHole_{fi_p}", 0.0045, 0.008, g2b(px, 0.916 - pz_off * 0.42, 0.526 + pz_off * 0.88), m["bakelite"], rot=rot_g2b(28.0, 0.0, 0.0), verts=10)
    b.add_box("PhoneFingerStop", (0.010, 0.014, 0.024), g2b(0.218, 0.915, 0.535), m["chrome_bezel"], bevel=0.001)
    for cx_f in (-0.052, 0.052):
        b.add_cyl(f"PhoneCradleFork_{int(cx_f*1000)}", 0.008, 0.036, g2b(0.18 + cx_f, 0.918, 0.425), m["brass"], verts=10)
    b.add_box("PhoneHandsetBar", (0.20, 0.024, 0.032), g2b(0.18, 0.946, 0.425), m["bakelite"], bevel=0.006)
    for hx_c in (-0.088, 0.088):
        b.add_cyl(f"PhoneHandsetCup_{int(hx_c*1000)}", 0.026, 0.028, g2b(0.18 + hx_c, 0.930, 0.425), m["bakelite"], verts=16)
    coil_pts = []
    for ci_p in range(13):
        t_c = ci_p / 12.0
        coil_pts.append(g2b(0.08 + math.sin(t_c * math.pi * 6.0) * 0.014, 0.91 - t_c * 0.065, 0.43 + t_c * 0.07))
    b.add_swept_tube("PhoneCoiledCord", coil_pts, 0.0055, m["bakelite"], sides=8)
    # 3D Laminated Clearance Pass Card in Pass-Through Recess
    b.add_box("PassCardBody", (0.115, 0.008, 0.078), g2b(0.02, 1.088, 0.96), m["aged_paper"], rot=rot_g2b(0.0, 18.0, 0.0), bevel=0.001)
    b.add_box("PassCardRedBand", (0.116, 0.009, 0.018), g2b(0.024, 1.090, 0.942), m["alarm_red"], rot=rot_g2b(0.0, 18.0, 0.0), bevel=0.001)
    b.add_cyl("PassCardGrommet", 0.007, 0.011, g2b(-0.022, 1.090, 0.975), m["brass"], verts=12)
    # Open Recessed CRT Roster Monitor at (-0.78, 1.16, 0.14) facing +Z + rear cooling fins & power cable
    crt_piv = b.make_pivot("BoothCRT_Pivot", g2b(-0.78, 1.16, 0.14), rot_g2b(-6.0, 0.0, 0.0))
    add_open_crt_shroud(b, "BoothCRT", 0.44, 0.30, 0.32, m, crt_piv, brass_bolts=True)
    for fi_c in range(5):
        fx_c = -0.14 + fi_c * 0.07
        b.add_box(f"BoothCRTFins_{fi_c}", (0.014, 0.22, 0.032), g2b(fx_c, 0.0, -0.25), m["cast_iron"], parent=crt_piv, bevel=0.001)
    b.add_cyl("BoothCRTNeck", 0.065, 0.16, g2b(-0.78, 0.91, 0.10), m["cast_iron"], verts=16)
    b.add_swept_tube("BoothCRTPowerCord", [g2b(-0.78, 1.08, -0.10), g2b(-0.78, 0.90, -0.18), g2b(-0.78, 0.82, -0.26)], 0.010, m["bakelite"], sides=10)

    # Rear Wall Key Locker Cabinet (ЯЩИК ДЛЯ КЛЮЧЕЙ) w/ glass door & 8 brass key hooks + key tags + interior lamp
    b.add_box("KeyBoxFrame", (0.86, 0.68, 0.10), g2b(0.56, 1.56, -0.84), m["wood_walnut"], bevel=0.003)
    b.add_box("KeyBoxBack", (0.76, 0.58, 0.02), g2b(0.56, 1.56, -0.87), m["bakelite"], bevel=0.001)
    b.add_box("KeyBoxGlass", (0.76, 0.58, 0.008), g2b(0.56, 1.56, -0.785), m["glass_window"], bevel=0.001)
    b.add_box("KeyBoxDoorTrimT", (0.82, 0.032, 0.018), g2b(0.56, 1.85, -0.782), m["brass"], bevel=0.001)
    b.add_box("KeyBoxDoorTrimB", (0.82, 0.032, 0.018), g2b(0.56, 1.27, -0.782), m["brass"], bevel=0.001)
    for ki in range(8):
        kx = 0.26 + (ki % 4) * 0.20
        ky = 1.68 if ki < 4 else 1.42
        b.add_cyl(f"KeyHook_{ki}", 0.008, 0.032, g2b(kx, ky, -0.84), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_box(f"KeyTag_{ki}", (0.026, 0.042, 0.006), g2b(kx, ky - 0.034, -0.825), m["brass"] if ki % 2 == 0 else m["alarm_red"], bevel=0.001)
    b.add_box("BoothInteriorDome", (0.64, 0.08, 0.24), g2b(0.0, 2.20, 0.0), m["lamp_bulb"], bevel=0.003)
    # Leather-spined Shift Logbook + Brass Pen Holder
    b.add_box("PassLogbookCover", (0.29, 0.024, 0.37), g2b(-0.24, 0.838, 0.46), m["vinyl_burgundy"], bevel=0.002)
    b.add_box("PassLogbookPages", (0.27, 0.018, 0.34), g2b(-0.235, 0.844, 0.46), m["aged_paper"], bevel=0.001)
    b.add_box("PassLogbookBookmark", (0.016, 0.005, 0.40), g2b(-0.20, 0.854, 0.48), m["alarm_red"], bevel=0.001)
    b.add_cyl("DeskPenStand", 0.032, 0.018, g2b(-0.02, 0.835, 0.44), m["brass"], verts=16)
    b.add_cyl("DeskPenBarrel", 0.005, 0.14, g2b(-0.02, 0.895, 0.44), m["bakelite"], rot=rot_g2b(18.0, 0.0, -12.0), verts=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_security_booth.glb"), "SecBooth", cube_size=0.50)


# ==============================================================================
# 2. lobby_soviet_turnstile.glb
#    Soviet PROPUK Tripod Security Turnstile (0.38W x 1.08H x 1.38L, arms on +X)
# ==============================================================================
def build_soviet_turnstile():
    b = CADBuilder("LobbySovietTurnstile")
    m = lobby_mats(b)

    # Cast-iron floor base plate + 8 anchor bolts + rounded capsule/box pedestal housing
    b.add_box("TurnstileBase", (0.42, 0.06, 1.42), g2b(0.0, 0.03, 0.0), m["cast_iron"], bevel=0.004)
    for bx in (-0.16, 0.16):
        for bz in (-0.62, -0.22, 0.22, 0.62):
            b.add_hex_bolt(f"BaseAnchor_{int(bx*100)}_{int(bz*100)}", 0.012, 0.018, g2b(bx, 0.07, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    b.add_box("TurnstileBody", (0.30, 0.94, 1.04), g2b(0.0, 0.53, 0.0), m["enamel_cream"], bevel=0.006)
    for cz in (-0.52, 0.52):
        b.add_cyl(f"EndBullnose_{int(cz*100)}", 0.15, 0.94, g2b(0.0, 0.53, cz), m["enamel_cream"], verts=24, bevel=0.004)
        b.add_cyl(f"EndCap_{int(cz*100)}", 0.155, 0.055, g2b(0.0, 1.02, cz), m["chrome_bezel"], verts=24, bevel=0.003)

    b.add_box("TopStainlessDeck", (0.32, 0.055, 1.06), g2b(0.0, 1.02, 0.0), m["chrome_bezel"], bevel=0.004)
    # Recessed mechanical pass-counter window & 4 brass deck fasteners
    b.add_box("CounterBezelFrame", (0.14, 0.018, 0.22), g2b(0.0, 1.052, 0.0), m["bakelite"], bevel=0.002)
    b.add_box("CounterDialCard", (0.10, 0.012, 0.16), g2b(0.0, 1.055, 0.0), m["aged_paper"], bevel=0.001)
    b.add_box("CounterGlassCover", (0.11, 0.006, 0.18), g2b(0.0, 1.064, 0.0), m["glass_window"], bevel=0.001)
    for cx_d in (-0.055, 0.055):
        for cz_d in (-0.095, 0.095):
            b.add_hex_bolt(f"CounterBolt_{int(cx_d*1000)}_{int(cz_d*1000)}", 0.005, 0.010, g2b(cx_d, 1.062, cz_d), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_box("SideTrimBandL", (0.32, 0.036, 1.08), g2b(0.0, 0.14, 0.0), m["brass"], bevel=0.002)
    b.add_box("SideTrimBandU", (0.32, 0.032, 1.08), g2b(0.0, 0.92, 0.0), m["brass"], bevel=0.002)

    # Dual Angled Card-Reader Podiums on ends (Z = ±0.56) w/ status LEDs & brass badge emblem trim
    for sz in (-1.0, 1.0):
        pz = sz * 0.52
        b.add_box(f"ReaderBezel_{int(sz)}", (0.20, 0.05, 0.22), g2b(0.0, 1.06, pz), m["bakelite"], rot=rot_g2b(sz * 18.0, 0.0, 0.0), bevel=0.003)
        b.add_box(f"ReaderSlot_{int(sz)}", (0.12, 0.015, 0.03), g2b(0.0, 1.085, pz), m["brass"], rot=rot_g2b(sz * 18.0, 0.0, 0.0), bevel=0.001)
        b.add_box(f"ReaderEmblemTrim_{int(sz)}", (0.14, 0.010, 0.06), g2b(0.0, 1.095, pz - sz * 0.045), m["brass"], rot=rot_g2b(sz * 18.0, 0.0, 0.0), bevel=0.001)
        b.add_cyl(f"StatusGreen_{int(sz)}", 0.016, 0.016, g2b(-0.045, 1.08, pz + sz * 0.06), m["led_green"], rot=rot_g2b(sz * 18.0, 0.0, 0.0), verts=12)
        b.add_cyl(f"StatusRed_{int(sz)}", 0.016, 0.016, g2b(0.045, 1.08, pz + sz * 0.06), m["led_red"], rot=rot_g2b(sz * 18.0, 0.0, 0.0), verts=12)

    # Mechanical Tripod Rotor Hub + 8-Bolt Brass Collar + 3 Stainless Barrier Arms w/ rubber bumper rings
    b.add_box("RotorCollarHousing", (0.08, 0.30, 0.30), g2b(0.18, 0.80, 0.0), m["cast_iron"], bevel=0.003)
    b.add_cyl("RotorBrassRing", 0.115, 0.022, g2b(0.225, 0.80, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)
    for rbi in range(8):
        rb_a = 2.0 * math.pi * rbi / 8.0
        b.add_hex_bolt(f"RotorCollarBolt_{rbi}", 0.006, 0.014, g2b(0.236, 0.80 + math.sin(rb_a) * 0.095, math.cos(rb_a) * 0.095), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    b.add_cyl("RotorShaft", 0.068, 0.14, g2b(0.24, 0.80, 0.0), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)
    b.add_cone("RotorNoseCone", 0.072, 0.048, 0.12, g2b(0.32, 0.80, 0.0), m["chrome_bezel"], rot=(0.0, -math.pi * 0.5, 0.0), verts=24)

    # 3 Stainless Barrier Arms fanned outward (+X and slightly down) at 120 deg intervals around hub axis (25 deg tilt)
    hub_piv = b.make_pivot("TripodArmAssembly", g2b(0.29, 0.80, 0.0), rot_g2b(0.0, 0.0, -32.0))
    for ai in range(3):
        ang = 2.0 * math.pi * ai / 3.0
        arm_piv = b.make_pivot(f"TripodArm_{ai}", g2b(0.0, 0.0, 0.0), rot_g2b(math.degrees(ang), 0.0, 0.0), parent=hub_piv)
        # Tube extends outward along +Y then bends/angles +X; using swept tube for crisp 1984 curved elbow!
        b.add_cyl(f"ArmRootCollar_{ai}", 0.024, 0.055, g2b(0.0, 0.05, 0.0), m["brass"], verts=14, parent=arm_piv)
        b.add_swept_tube(
            f"ArmBar_{ai}",
            [g2b(0.0, 0.04, 0.0), g2b(0.10, 0.24, 0.0), g2b(0.14, 0.54, 0.0)],
            0.018,
            m["chrome_bezel"],
            sides=14,
            parent=arm_piv,
        )
        for by_r in (0.32, 0.44):
            b.add_cyl(f"ArmBumperRing_{ai}_{int(by_r*100)}", 0.023, 0.024, g2b(0.115 + (by_r - 0.30) * 0.14, by_r, 0.0), m["bakelite"], verts=14, parent=arm_piv)
        b.add_sphere(f"ArmTipCap_{ai}", 0.022, g2b(0.14, 0.54, 0.0), m["bakelite"], segs=16, rings=10, parent=arm_piv)

    # Recessed side access door + louver slots + rivets + front/rear direction arrows
    for sx in (-1.0, 1.0):
        b.add_box(f"SideDoor_{int(sx)}", (0.016, 0.54, 0.64), g2b(sx * 0.152, 0.44, 0.0), m["cast_iron"], bevel=0.002)
        for li in range(8):
            b.add_box(f"SideLouver_{int(sx)}_{li}", (0.012, 0.020, 0.44), g2b(sx * 0.162, 0.22 + li * 0.042, 0.0), m["chrome_bezel"], bevel=0.001)
        for bi in range(6):
            bz = -0.34 + bi * 0.136
            b.add_hex_bolt(f"DoorBoltU_{int(sx)}_{bi}", 0.007, 0.012, g2b(sx * 0.162, 0.72, bz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
            b.add_hex_bolt(f"DoorBoltL_{int(sx)}_{bi}", 0.007, 0.012, g2b(sx * 0.162, 0.16, bz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        b.add_box(f"EndArrowPlate_{int(sz)}", (0.18, 0.18, 0.018), g2b(0.0, 0.72, sz * 0.675), m["cast_iron"], bevel=0.002)
        b.add_box(f"EndArrowBar_{int(sz)}", (0.08, 0.032, 0.018), g2b(0.0, 0.72, sz * 0.688), m["led_green"], bevel=0.001)
        for rz in (-0.07, 0.07):
            b.add_hex_bolt(f"EndPlateBolt_{int(sz)}_{int(rz*100)}", 0.006, 0.010, g2b(rz, 0.78, sz * 0.688), m["brass"])
    b.add_box("InternalRelayCover", (0.24, 0.12, 0.34), g2b(0.0, 0.90, 0.0), m["cast_iron"], bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_soviet_turnstile.glb"), "Turnstile", cube_size=0.45)


# ==============================================================================
# 3. lobby_main_entrance_portal.glb
#    Monumental 1984 Soviet Double Doors + Frosted Glass-Block Grid + Atom Crest
#    (4.60W x 3.70H x 0.56D, front facing +Z into lobby)
# ==============================================================================
def build_main_entrance_portal():
    b = CADBuilder("LobbyMainEntrancePortal")
    m = lobby_mats(b)

    # Heavy Travertine Stone Surround Piers + Fluted Brass Collars + Lintel Cornice
    b.add_box("StonePierL", (0.52, 3.60, 0.52), g2b(-2.04, 1.80, 0.0), m["terrazzo_stone"], bevel=0.005)
    b.add_box("StonePierR", (0.52, 3.60, 0.52), g2b(2.04, 1.80, 0.0), m["terrazzo_stone"], bevel=0.005)
    for sp_x in (-2.04, 2.04):
        b.add_box(f"PierBaseBrass_{int(sp_x*100)}", (0.56, 0.16, 0.56), g2b(sp_x, 0.08, 0.0), m["cast_iron"], bevel=0.003)
        b.add_box(f"PierBrassBelt_{int(sp_x*100)}", (0.55, 0.05, 0.55), g2b(sp_x, 0.19, 0.0), m["brass"], bevel=0.002)
        b.add_box(f"PierCapBrass_{int(sp_x*100)}", (0.55, 0.06, 0.55), g2b(sp_x, 3.16, 0.0), m["brass"], bevel=0.002)
        for fl_i in (-0.12, 0.0, 0.12):
            b.add_box(f"PierFlute_{int(sp_x*100)}_{int(fl_i*100)}", (0.04, 2.86, 0.022), g2b(sp_x + fl_i, 1.68, 0.265), m["brass"], bevel=0.002)
    b.add_box("StoneLintelMain", (4.60, 0.48, 0.56), g2b(0.0, 3.46, 0.0), m["terrazzo_stone"], bevel=0.005)
    b.add_box("BronzeCorniceTrim", (4.64, 0.07, 0.58), g2b(0.0, 3.22, 0.0), m["brass"], bevel=0.003)
    b.add_box("PortalThresholdMat", (2.36, 0.025, 0.64), g2b(0.0, 0.0125, 0.06), m["bakelite"], bevel=0.002)
    b.add_box("BrassThresholdStrip", (2.36, 0.028, 0.06), g2b(0.0, 0.014, 0.36), m["brass"], bevel=0.002)

    # Bronze & Cast-Iron Inner Door Frame + Transom Mullion Bar + Weatherstrip Beads (Y=2.42m)
    b.add_box("DoorJambL", (0.14, 3.20, 0.34), g2b(-1.19, 1.60, 0.02), m["cast_iron"], bevel=0.003)
    b.add_box("DoorJambR", (0.14, 3.20, 0.34), g2b(1.19, 1.60, 0.02), m["cast_iron"], bevel=0.003)
    b.add_box("TransomCrossbar", (3.60, 0.14, 0.36), g2b(0.0, 2.46, 0.02), m["cast_iron"], bevel=0.003)
    b.add_box("TransomWeatherBeadT", (3.56, 0.028, 0.16), g2b(0.0, 3.13, -0.02), m["brass"], bevel=0.001)
    b.add_box("TransomWeatherBeadB", (3.56, 0.028, 0.16), g2b(0.0, 2.54, -0.02), m["brass"], bevel=0.001)

    # Twin Bronze-Framed Frosted-Glass Double Entrance Doors (X = -1.10..+1.10, Y = 0..2.38m)
    for sx in (-1.0, 1.0):
        dx = sx * 0.555
        b.add_box(f"DoorStileOut_{int(sx)}", (0.12, 2.36, 0.09), g2b(dx + sx * 0.48, 1.18, 0.04), m["brass"], bevel=0.003)
        b.add_box(f"DoorStileIn_{int(sx)}", (0.10, 2.36, 0.09), g2b(dx - sx * 0.49, 1.18, 0.04), m["brass"], bevel=0.003)
        b.add_box(f"DoorKickPanel_{int(sx)}", (0.86, 0.56, 0.075), g2b(dx, 0.28, 0.04), m["wood_walnut"], bevel=0.003)
        b.add_box(f"DoorKickBrass_{int(sx)}", (0.88, 0.18, 0.085), g2b(dx, 0.09, 0.04), m["brass"], bevel=0.002)
        b.add_box(f"DoorTopRail_{int(sx)}", (0.86, 0.18, 0.09), g2b(dx, 2.27, 0.04), m["brass"], bevel=0.003)
        b.add_box(f"DoorGlassLite_{int(sx)}", (0.86, 1.62, 0.03), g2b(dx, 1.37, 0.04), m["glass_block_glow"], bevel=0.002)
        # Tall vertical brushed-brass push/pull bar + escutcheon rosettes + deadbolt lock cylinder + closer
        hx = dx - sx * 0.36
        b.add_cyl(f"PullBar_{int(sx)}", 0.018, 0.72, g2b(hx, 1.16, 0.15), m["brass"], verts=16)
        for sy in (0.84, 1.48):
            b.add_cyl(f"PullStand_{int(sx)}_{int(sy*100)}", 0.015, 0.09, g2b(hx, sy, 0.105), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
            b.add_cyl(f"PullRosette_{int(sx)}_{int(sy*100)}", 0.036, 0.016, g2b(hx, sy, 0.088), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_box(f"LockEscutcheon_{int(sx)}", (0.045, 0.11, 0.018), g2b(dx - sx * 0.45, 0.96, 0.092), m["brass"], bevel=0.002)
        b.add_cyl(f"DeadboltCylinder_{int(sx)}", 0.014, 0.022, g2b(dx - sx * 0.45, 0.96, 0.102), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_box(f"DoorCloser_{int(sx)}", (0.24, 0.065, 0.075), g2b(dx + sx * 0.30, 2.28, 0.11), m["cast_iron"], bevel=0.002)
        for ri in range(4):
            b.add_hex_bolt(f"KickRivet_{int(sx)}_{ri}", 0.007, 0.012, g2b(dx - 0.34 + ri * 0.226, 0.12, 0.088), m["cast_iron"])
            b.add_hex_bolt(f"JambBolt_{int(sx)}_{ri}", 0.008, 0.012, g2b(sx * 1.19, 0.45 + ri * 0.62, 0.195), m["brass"])

    # Grand Frosted Glass-Block Sidelights (left/right columns) & Upper Transom Grid
    for side_x in (-1.52, 1.52):
        for r in range(6):
            by = 0.22 + r * 0.36
            b.add_box(f"SideGlassBlock_{int(side_x*100)}_{r}", (0.44, 0.30, 0.10), g2b(side_x, by, -0.02), m["glass_block_glow"], bevel=0.004)
            b.add_box(f"SideMullionH_{int(side_x*100)}_{r}", (0.52, 0.035, 0.14), g2b(side_x, by + 0.175, -0.02), m["cast_iron"], bevel=0.001)

    # Upper Transom Grid (8 columns x 2 rows) + vertical steel mullions
    for ti in range(8):
        tx = -1.48 + ti * 0.422
        b.add_box(f"TransomMullionV_{ti}", (0.032, 0.62, 0.14), g2b(tx + 0.21, 2.82, -0.02), m["cast_iron"], bevel=0.001)
        for tr in range(2):
            ty = 2.68 + tr * 0.28
            b.add_box(f"TransomBlock_{ti}_{tr}", (0.36, 0.23, 0.10), g2b(tx, ty, -0.02), m["glass_block_glow"], bevel=0.004)

    # Sculpted 1984 Soviet Peace-Atom Orbital Crest centered on cornice (0.0, 3.46, 0.32)
    b.add_sphere("AtomNucleus", 0.085, g2b(0.0, 3.46, 0.34), m["alarm_red"], segs=24, rings=14)
    for ang_deg in (0.0, 60.0, -60.0):
        b.add_torus(
            f"AtomOrbit_{int(ang_deg)}",
            0.22,
            0.015,
            g2b(0.0, 3.46, 0.34),
            m["brass"],
            rot=rot_g2b(90.0, 0.0, ang_deg),
            major_segs=32,
            minor_segs=10,
        )
    for wx in (-0.42, 0.42):
        b.add_box(f"CrestWingUpper_{int(wx*100)}", (0.34, 0.032, 0.04), g2b(wx, 3.50, 0.30), m["brass"], bevel=0.002)
        b.add_box(f"CrestWingLower_{int(wx*100)}", (0.26, 0.026, 0.04), g2b(wx * 0.9, 3.42, 0.30), m["brass"], bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_main_entrance_portal.glb"), "MainPortal", cube_size=0.50)


def build_main_entrance_frame():
    b = CADBuilder("LobbyMainEntranceFrame")
    m = lobby_mats(b)

    # Heavy Travertine Stone Surround Piers + Fluted Brass Collars + Lintel Cornice (open 2.22m x 2.38m doorway!)
    b.add_box("StonePierL", (0.52, 3.60, 0.56), g2b(-2.04, 1.80, -0.02), m["terrazzo_stone"], bevel=0.005)
    b.add_box("StonePierR", (0.52, 3.60, 0.56), g2b(2.04, 1.80, -0.02), m["terrazzo_stone"], bevel=0.005)
    for sp_x in (-2.04, 2.04):
        b.add_box(f"PierBaseBrass_{int(sp_x*100)}", (0.56, 0.16, 0.60), g2b(sp_x, 0.08, -0.02), m["cast_iron"], bevel=0.003)
        b.add_box(f"PierBrassBelt_{int(sp_x*100)}", (0.55, 0.05, 0.59), g2b(sp_x, 0.19, -0.02), m["brass"], bevel=0.002)
        b.add_box(f"PierCapBrass_{int(sp_x*100)}", (0.55, 0.06, 0.59), g2b(sp_x, 3.16, -0.02), m["brass"], bevel=0.002)
        for fl_i in (-0.12, 0.0, 0.12):
            b.add_box(f"PierFlute_{int(sp_x*100)}_{int(fl_i*100)}", (0.04, 2.86, 0.022), g2b(sp_x + fl_i, 1.68, 0.265), m["brass"], bevel=0.002)
    b.add_box("StoneLintelMain", (4.60, 0.48, 0.60), g2b(0.0, 3.46, -0.02), m["terrazzo_stone"], bevel=0.005)
    b.add_box("BronzeCorniceTrim", (4.64, 0.07, 0.62), g2b(0.0, 3.22, -0.02), m["brass"], bevel=0.003)
    b.add_box("PortalThresholdMat", (2.36, 0.024, 0.68), g2b(0.0, 0.012, -0.02), m["bakelite"], bevel=0.002)
    b.add_box("BrassThresholdStripIn", (2.36, 0.028, 0.06), g2b(0.0, 0.014, 0.31), m["brass"], bevel=0.002)
    b.add_box("BrassThresholdStripOut", (2.36, 0.028, 0.06), g2b(0.0, 0.014, -0.35), m["brass"], bevel=0.002)

    # Bronze & Cast-Iron Inner Door Frame + Transom Mullion Bar + Weatherstrip Beads (Y=2.42m)
    b.add_box("DoorJambL", (0.14, 3.20, 0.38), g2b(-1.19, 1.60, -0.01), m["cast_iron"], bevel=0.003)
    b.add_box("DoorJambR", (0.14, 3.20, 0.38), g2b(1.19, 1.60, -0.01), m["cast_iron"], bevel=0.003)
    b.add_box("TransomCrossbar", (3.60, 0.14, 0.40), g2b(0.0, 2.46, -0.01), m["cast_iron"], bevel=0.003)
    b.add_box("TransomWeatherBeadT", (3.56, 0.028, 0.16), g2b(0.0, 3.13, -0.02), m["brass"], bevel=0.001)
    b.add_box("TransomWeatherBeadB", (3.56, 0.028, 0.16), g2b(0.0, 2.54, -0.02), m["brass"], bevel=0.001)
    for sx in (-1.0, 1.0):
        for hy in (0.42, 1.20, 1.98):
            b.add_cyl(f"FrameHingeBarrel_{int(sx)}_{int(hy*100)}", 0.020, 0.11, g2b(sx * 1.11, hy, -0.18), m["brass"], verts=14)
        for ri in range(4):
            b.add_hex_bolt(f"FrameJambBolt_{int(sx)}_{ri}", 0.008, 0.012, g2b(sx * 1.19, 0.45 + ri * 0.62, 0.190), m["brass"])

    # Grand Frosted Glass-Block Sidelights & Upper Transom Grid
    for side_x in (-1.52, 1.52):
        for r in range(6):
            by = 0.22 + r * 0.36
            b.add_box(f"SideGlassBlock_{int(side_x*100)}_{r}", (0.44, 0.30, 0.10), g2b(side_x, by, -0.02), m["glass_block_glow"], bevel=0.004)
            b.add_box(f"SideMullionH_{int(side_x*100)}_{r}", (0.52, 0.035, 0.14), g2b(side_x, by + 0.175, -0.02), m["cast_iron"], bevel=0.001)
    for ti in range(8):
        tx = -1.48 + ti * 0.422
        b.add_box(f"TransomMullionV_{ti}", (0.032, 0.62, 0.14), g2b(tx + 0.21, 2.82, -0.02), m["cast_iron"], bevel=0.001)
        for tr in range(2):
            ty = 2.68 + tr * 0.28
            b.add_box(f"TransomBlock_{ti}_{tr}", (0.36, 0.23, 0.10), g2b(tx, ty, -0.02), m["glass_block_glow"], bevel=0.004)

    # Sculpted 1984 Soviet Peace-Atom Orbital Crest (both Lobby interior & exterior cornice faces!)
    for z_face in (-0.34, 0.34):
        tag_f = "Ext" if z_face < 0 else "Int"
        b.add_sphere(f"AtomNucleus_{tag_f}", 0.085, g2b(0.0, 3.46, z_face), m["alarm_red"], segs=24, rings=14)
        for ang_deg in (0.0, 60.0, -60.0):
            b.add_torus(
                f"AtomOrbit_{tag_f}_{int(ang_deg)}",
                0.22,
                0.015,
                g2b(0.0, 3.46, z_face),
                m["brass"],
                rot=rot_g2b(90.0, 0.0, ang_deg),
                major_segs=32,
                minor_segs=10,
            )
        for wx in (-0.42, 0.42):
            b.add_box(f"CrestWingUpper_{tag_f}_{int(wx*100)}", (0.34, 0.032, 0.04), g2b(wx, 3.50, z_face * 0.88), m["brass"], bevel=0.002)
            b.add_box(f"CrestWingLower_{tag_f}_{int(wx*100)}", (0.26, 0.026, 0.04), g2b(wx * 0.9, 3.42, z_face * 0.88), m["brass"], bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_main_entrance_frame.glb"), "MainFrame", cube_size=0.50)


def build_main_entrance_door_leaf():
    b = CADBuilder("LobbyMainEntranceDoorLeaf")
    m = lobby_mats(b)

    # Single hinged leaf (80+ parts): X = 0.0 (hinge edge) .. +1.105m (meeting stile), Y = 0.0..2.36m, symmetric around Z = 0.0
    b.add_box("DoorStileHinge", (0.12, 2.36, 0.09), g2b(0.06, 1.18, 0.0), m["brass"], bevel=0.003)
    b.add_box("DoorStileMeet", (0.105, 2.36, 0.09), g2b(1.052, 1.18, 0.0), m["brass"], bevel=0.003)
    b.add_box("DoorMeetAstragal", (0.024, 2.36, 0.032), g2b(1.104, 1.18, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("DoorMidRail", (0.88, 0.11, 0.088), g2b(0.56, 0.615, 0.0), m["brass"], bevel=0.003)
    b.add_box("DoorKickCore", (0.88, 0.56, 0.064), g2b(0.56, 0.28, 0.0), m["wood_walnut"], bevel=0.003)
    for si in range(7):
        sx = 0.20 + si * 0.12
        b.add_box(f"DoorKickSlat_{si}", (0.102, 0.38, 0.080), g2b(sx, 0.37, 0.0), m["wood_walnut"], bevel=0.003)
    b.add_box("DoorKickBrass", (0.90, 0.18, 0.088), g2b(0.56, 0.09, 0.0), m["brass"], bevel=0.002)
    b.add_box("DoorTopRail", (0.88, 0.18, 0.09), g2b(0.56, 2.27, 0.0), m["brass"], bevel=0.003)
    b.add_box("DoorGlassLite", (0.88, 1.51, 0.026), g2b(0.56, 1.425, 0.0), m["glass_window"], bevel=0.002)

    # Glass lite security muntin grid + brass glazing beads
    for gy in (1.02, 1.42, 1.82):
        b.add_box(f"DoorGlassMuntinH_{int(gy*100)}", (0.88, 0.028, 0.056), g2b(0.56, gy, 0.0), m["brass"], bevel=0.002)
    for gx in (0.34, 0.56, 0.78):
        b.add_box(f"DoorGlassMuntinV_{int(gx*100)}", (0.026, 1.51, 0.050), g2b(gx, 1.425, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("DoorGrilleDiamond", (0.16, 0.16, 0.062), g2b(0.56, 1.42, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.002)
    b.add_cyl("DoorGrilleBoss", 0.036, 0.068, g2b(0.56, 1.42, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # Hydraulic closer body + bracket + articulated arm
    b.add_box("DoorCloserBody", (0.26, 0.068, 0.078), g2b(0.24, 2.27, 0.068), m["cast_iron"], bevel=0.002)
    b.add_box("DoorCloserPlate", (0.30, 0.092, 0.014), g2b(0.24, 2.27, 0.048), m["brass"], bevel=0.002)
    b.add_cyl("DoorCloserSpindle", 0.018, 0.055, g2b(0.16, 2.31, 0.072), m["chrome_bezel"], verts=14)
    b.add_box("DoorCloserArmA", (0.24, 0.020, 0.024), g2b(0.26, 2.34, 0.088), m["cast_iron"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.001)
    b.add_box("DoorCloserArmB", (0.20, 0.020, 0.024), g2b(0.36, 2.34, 0.032), m["cast_iron"], rot=rot_g2b(0.0, 22.0, 0.0), bevel=0.001)

    for z_side in (-1.0, 1.0):
        stag = "Ext" if z_side < 0.0 else "Int"
        b.add_cyl(f"PullBar_{stag}", 0.018, 0.72, g2b(0.92, 1.16, z_side * 0.112), m["brass"], verts=16)
        b.add_cyl(f"PullGripSleeve_{stag}", 0.023, 0.36, g2b(0.92, 1.16, z_side * 0.112), m["bakelite"], verts=16)
        for sy in (0.84, 1.48):
            b.add_cyl(f"PullStand_{stag}_{int(sy*100)}", 0.015, 0.09, g2b(0.92, sy, z_side * 0.068), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
            b.add_cyl(f"PullRosette_{stag}_{int(sy*100)}", 0.036, 0.016, g2b(0.92, sy, z_side * 0.048), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_box(f"LockEscutcheon_{stag}", (0.048, 0.13, 0.018), g2b(1.03, 0.96, z_side * 0.050), m["brass"], bevel=0.002)
        b.add_cyl(f"DeadboltCylinder_{stag}", 0.014, 0.022, g2b(1.03, 0.96, z_side * 0.060), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_box(f"PushPlaque_{stag}", (0.28, 0.062, 0.014), g2b(0.56, 0.615, z_side * 0.048), m["cast_iron"], bevel=0.002)
        for ri in range(6):
            b.add_hex_bolt(f"KickRivet_{stag}_{ri}", 0.007, 0.012, g2b(0.17 + ri * 0.156, 0.12, z_side * 0.048), m["cast_iron"])
            b.add_hex_bolt(f"MidRailStud_{stag}_{ri}", 0.006, 0.010, g2b(0.17 + ri * 0.156, 0.615, z_side * 0.047), m["cast_iron"])
            b.add_hex_bolt(f"TopRailStud_{stag}_{ri}", 0.006, 0.010, g2b(0.17 + ri * 0.156, 2.27, z_side * 0.047), m["cast_iron"])
        for hi in range(6):
            b.add_hex_bolt(f"HingeStileBolt_{stag}_{hi}", 0.006, 0.010, g2b(0.06, 0.24 + hi * 0.38, z_side * 0.048), m["cast_iron"])
    for hy in (0.42, 1.20, 1.98):
        b.add_cyl(f"DoorHingeKnuckle_{int(hy*100)}", 0.018, 0.09, g2b(0.0, hy, 0.0), m["brass"], verts=14)
        b.add_box(f"DoorHingeStrap_{int(hy*100)}", (0.14, 0.068, 0.098), g2b(0.07, hy, 0.0), m["cast_iron"], bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_main_entrance_door_leaf.glb"), "MainDoorLeaf", cube_size=0.50)


# ==============================================================================
# 4. lobby_waiting_bench_set.glb
#    Mid-Century Soviet Chrome + Vinyl Bench, Coffee Table w/ Pravda, Terrazzo Planter
#    (2.86W x 0.88H x 0.84D, front facing +Z)
# ==============================================================================
def build_waiting_bench_set():
    b = CADBuilder("LobbyWaitingBenchSet")
    m = lobby_mats(b)

    # Brushed chrome steel frame rails & 6 legs with rubber glides
    for lx in (-0.82, 0.0, 0.82, 1.32):
        for lz in (-0.28, 0.28):
            b.add_cyl(f"LegCol_{int(lx*100)}_{int(lz*100)}", 0.018, 0.36, g2b(lx, 0.18, lz), m["chrome_bezel"], verts=14)
            b.add_cyl(f"LegFoot_{int(lx*100)}_{int(lz*100)}", 0.026, 0.025, g2b(lx, 0.012, lz), m["bakelite"], verts=14)
    b.add_cyl("FrontFrameBar", 0.016, 2.22, g2b(0.25, 0.35, 0.28), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("RearFrameBar", 0.016, 2.22, g2b(0.25, 0.35, -0.28), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)

    # 3 Tufted Burgundy-Vinyl Bench Cushions + Backrests + Walnut End Armrests (X = -0.82..+0.82)
    for si, sx in enumerate((-0.56, 0.0, 0.56)):
        b.add_box(f"SeatCushion_{si}", (0.52, 0.12, 0.58), g2b(sx, 0.44, 0.02), m["vinyl_burgundy"], bevel=0.012)
        b.add_box(f"BackCushion_{si}", (0.52, 0.38, 0.11), g2b(sx, 0.68, -0.24), m["vinyl_burgundy"], rot=rot_g2b(-10.0, 0.0, 0.0), bevel=0.012)
        for bx in (-0.14, 0.14):
            b.add_sphere(f"SeatTuft_{si}_{int(bx*100)}", 0.012, g2b(sx + bx, 0.502, 0.02), m["brass"], segs=10, rings=8)
            b.add_sphere(f"BackTuft_{si}_{int(bx*100)}", 0.012, g2b(sx + bx, 0.70, -0.18), m["brass"], segs=10, rings=8)

    for ax in (-0.84, 0.84):
        b.add_box(f"ArmSupport_{int(ax*100)}", (0.04, 0.22, 0.50), g2b(ax, 0.52, 0.0), m["chrome_bezel"], bevel=0.002)
        b.add_box(f"WalnutArmrest_{int(ax*100)}", (0.08, 0.045, 0.58), g2b(ax, 0.64, 0.02), m["wood_walnut"], bevel=0.006)
    for ri in range(6):
        rx = -0.68 + ri * 0.272
        b.add_box(f"BackSpinePost_{ri}", (0.028, 0.34, 0.022), g2b(rx, 0.54, -0.295), m["chrome_bezel"], bevel=0.002)
        b.add_hex_bolt(f"FrameScrew_{ri}", 0.007, 0.012, g2b(rx, 0.36, 0.295), m["brass"])

    # Right Side Attached Walnut Coffee Table (X = +1.10) + Slatted Shelf + Pravda Masthead + Stepped Ashtray
    b.add_box("SideTableTop", (0.52, 0.045, 0.62), g2b(1.10, 0.39, 0.0), m["wood_walnut"], bevel=0.004)
    b.add_box("SideTableBrassEdge", (0.53, 0.018, 0.63), g2b(1.10, 0.365, 0.0), m["brass"], bevel=0.001)
    for ms_i in range(4):
        ms_z = -0.18 + ms_i * 0.12
        b.add_box(f"MagShelfSlat_{ms_i}", (0.46, 0.016, 0.065), g2b(1.10, 0.16, ms_z), m["wood_walnut"], bevel=0.002)
    for mb_z in (-0.23, 0.23):
        b.add_cyl(f"MagShelfBar_{int(mb_z*100)}", 0.010, 0.48, g2b(1.10, 0.155, mb_z), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    b.add_box("PravdaStackBottom", (0.28, 0.016, 0.34), g2b(1.06, 0.422, 0.06), m["aged_paper"], rot=rot_g2b(0.0, 8.0, 0.0), bevel=0.002)
    b.add_box("PravdaStackTop", (0.27, 0.014, 0.33), g2b(1.08, 0.438, 0.04), m["aged_paper"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.002)
    b.add_box("PravdaMastheadRed", (0.22, 0.006, 0.042), g2b(1.06, 0.447, -0.07), m["alarm_red"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.001)
    b.add_box("PravdaFoldRidge", (0.012, 0.010, 0.32), g2b(1.08, 0.446, 0.04), m["aged_paper"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.001)
    b.add_cyl("AshtrayBase", 0.068, 0.018, g2b(1.14, 0.422, -0.18), m["bakelite"], verts=20, bevel=0.002)
    b.add_cyl("AshtrayRim", 0.062, 0.018, g2b(1.14, 0.438, -0.18), m["bakelite"], verts=20, bevel=0.002)
    b.add_cyl("AshtrayBrassBowl", 0.046, 0.010, g2b(1.14, 0.444, -0.18), m["brass"], verts=18)
    for ni in range(4):
        na = ni * math.pi * 0.5
        b.add_box(f"AshtrayNotch_{ni}", (0.012, 0.012, 0.022), g2b(1.14 + math.cos(na) * 0.056, 0.449, -0.18 + math.sin(na) * 0.056), m["brass"], rot=rot_g2b(0.0, -math.degrees(na), 0.0), bevel=0.001)

    # Left Side Brass-Banded Terrazzo Planter Box (-1.18) + Soil + Sculpted 2-Segment Sansevieria Blades
    b.add_box("PlanterBase", (0.56, 0.46, 0.56), g2b(-1.18, 0.23, 0.0), m["terrazzo_stone"], bevel=0.005)
    b.add_box("PlanterBrassBand", (0.57, 0.045, 0.57), g2b(-1.18, 0.41, 0.0), m["brass"], bevel=0.002)
    b.add_box("PlanterFootTrim", (0.58, 0.04, 0.58), g2b(-1.18, 0.02, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("PlanterSoil", (0.48, 0.04, 0.48), g2b(-1.18, 0.445, 0.0), m["bakelite"], bevel=0.002)
    for bi in range(4):
        bx = -1.36 + bi * 0.12
        b.add_hex_bolt(f"PlanterBandBolt_{bi}", 0.007, 0.012, g2b(bx, 0.41, 0.288), m["brass"])
    for li in range(22):
        ang = 2.0 * math.pi * li / 22.0
        r = 0.04 + (li % 4) * 0.045
        lh = 0.26 + (li % 5) * 0.055
        lx = -1.18 + math.cos(ang) * r
        lz = math.sin(ang) * r
        yaw_deg = -math.degrees(ang) + 90.0
        tilt_z = (li % 3 - 1) * 7.0
        b.add_box(
            f"PlantLeafBase_{li}",
            (0.050, lh * 0.62, 0.012),
            g2b(lx, 0.46 + lh * 0.28, lz),
            m["plant_foliage"],
            rot=rot_g2b(8.0, yaw_deg, tilt_z),
            bevel=0.002,
        )
        b.add_box(
            f"PlantLeafTip_{li}",
            (0.036, lh * 0.48, 0.009),
            g2b(lx + math.cos(ang) * 0.024, 0.46 + lh * 0.72, lz + math.sin(ang) * 0.024),
            m["plant_foliage"],
            rot=rot_g2b(20.0, yaw_deg, tilt_z * 1.3),
            bevel=0.002,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_waiting_bench_set.glb"), "BenchSet", cube_size=0.45)


# ==============================================================================
# 5. lobby_honor_board_display.glb
#    Wall-Mounted DOSKA POCHETA Honor Board (2.44W x 1.66H x 0.18D, ground Y=0.0)
#    Clean open central aperture (2.08 x 1.18m centered at (0.0, 0.82, 0.08))
# ==============================================================================
def build_honor_board_display():
    b = CADBuilder("LobbyHonorBoardDisplay")
    m = lobby_mats(b)

    # Split outer frame leaving open 2.08 x 1.18m window facing +Z!
    b.add_box("BoardBackPanel", (2.34, 1.48, 0.04), g2b(0.0, 0.82, 0.02), m["bakelite"], bevel=0.002)
    b.add_box("FrameBottom", (2.44, 0.16, 0.14), g2b(0.0, 0.08, 0.07), m["wood_walnut"], bevel=0.004)
    b.add_box("FrameTop", (2.44, 0.18, 0.16), g2b(0.0, 1.52, 0.08), m["wood_walnut"], bevel=0.004)
    b.add_box("FrameLeft", (0.18, 1.28, 0.14), g2b(-1.13, 0.82, 0.07), m["wood_walnut"], bevel=0.004)
    b.add_box("FrameRight", (0.18, 1.28, 0.14), g2b(1.13, 0.82, 0.07), m["wood_walnut"], bevel=0.004)

    # Inner brass trim molding + 16 decorative brass studs + bottom shelf molding
    b.add_box("BrassTrimB", (2.14, 0.032, 0.04), g2b(0.0, 0.21, 0.13), m["brass"], bevel=0.002)
    b.add_box("BrassTrimT", (2.14, 0.032, 0.04), g2b(0.0, 1.43, 0.13), m["brass"], bevel=0.002)
    b.add_box("BrassTrimL", (0.032, 1.25, 0.04), g2b(-1.05, 0.82, 0.13), m["brass"], bevel=0.002)
    b.add_box("BrassTrimR", (0.032, 1.25, 0.04), g2b(1.05, 0.82, 0.13), m["brass"], bevel=0.002)
    b.add_box("DisplayShelfLedge", (2.48, 0.04, 0.20), g2b(0.0, 0.02, 0.10), m["brass"], bevel=0.003)

    for si in range(12):
        sx = -1.12 + si * 0.203
        b.add_hex_bolt(f"TopFrameStud_{si}", 0.008, 0.012, g2b(sx, 1.52, 0.165), m["brass"])
        b.add_hex_bolt(f"BotFrameStud_{si}", 0.008, 0.012, g2b(sx, 0.09, 0.145), m["brass"])
        b.add_box(f"TopDentilBlock_{si}", (0.045, 0.025, 0.04), g2b(sx, 1.40, 0.14), m["brass"], bevel=0.001)
    for sy_i in range(6):
        sy = 0.32 + sy_i * 0.20
        b.add_hex_bolt(f"SideStudL_{sy_i}", 0.008, 0.012, g2b(-1.13, sy, 0.145), m["brass"])
        b.add_hex_bolt(f"SideStudR_{sy_i}", 0.008, 0.012, g2b(1.13, sy, 0.145), m["brass"])
        b.add_box(f"SideTrimTileL_{sy_i}", (0.04, 0.08, 0.016), g2b(-1.13, sy, 0.142), m["brass"], bevel=0.001)
        b.add_box(f"SideTrimTileR_{sy_i}", (0.04, 0.08, 0.016), g2b(1.13, sy, 0.142), m["brass"], bevel=0.001)
    for cx_s in (-1.04, 1.04):
        for cy_s in (0.21, 1.43):
            b.add_box(f"CornerBracePlate_{int(cx_s*100)}_{int(cy_s*100)}", (0.09, 0.09, 0.016), g2b(cx_s, cy_s, 0.152), m["brass"], bevel=0.002)
    b.add_box("ShelfPlaquePad", (0.68, 0.055, 0.018), g2b(0.0, 0.08, 0.145), m["plaque_pad"], bevel=0.001)

    # Sculpted Crimson & Brass Crest Medallion centered atop pediment (0.0, 1.66, 0.10)
    b.add_cyl("CrestBackDisc", 0.14, 0.032, g2b(0.0, 1.66, 0.10), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28)
    b.add_cyl("CrestCrimsonDisc", 0.11, 0.038, g2b(0.0, 1.66, 0.105), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28)
    b.add_torus("CrestWreath", 0.13, 0.014, g2b(0.0, 1.66, 0.115), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=24, minor_segs=8)
    for fi in range(6):
        fx = -0.34 + fi * 0.136
        if abs(fx) > 0.15:
            b.add_box(f"CrestWingRib_{fi}", (0.09, 0.026, 0.03), g2b(fx, 1.62, 0.10), m["brass"], bevel=0.002)

    # Twin Hooded Brass Picture Lamps hanging out above the frame + fluted rosettes
    for lx in (-0.64, 0.64):
        b.add_cyl(f"LampWallCup_{int(lx*100)}", 0.038, 0.04, g2b(lx, 1.56, 0.16), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        b.add_swept_tube(
            f"LampGooseneck_{int(lx*100)}",
            [g2b(lx, 1.56, 0.17), g2b(lx, 1.62, 0.30), g2b(lx, 1.54, 0.38)],
            0.012,
            m["brass"],
            sides=10,
        )
        b.add_cyl(f"PictureLampHood_{int(lx*100)}", 0.036, 0.34, g2b(lx, 1.52, 0.38), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
        b.add_cyl(f"PictureLampBulb_{int(lx*100)}", 0.022, 0.28, g2b(lx, 1.505, 0.38), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_honor_board_display.glb"), "HonorBoard", cube_size=0.45)


# ==============================================================================
# 6. lobby_soviet_chandelier.glb
#    Ceiling-Anchored Modernist Brass & 8-Globe Opal Chandelier (Y=0..-0.68m)
# ==============================================================================
def build_soviet_chandelier():
    b = CADBuilder("LobbySovietChandelier")
    m = lobby_mats(b)

    # Ceiling rose canopy + 8 brass anchor studs + central brass downrod
    b.add_cyl("CeilingRosePlate", 0.22, 0.036, g2b(0.0, -0.018, 0.0), m["brass"], verts=28)
    b.add_cyl("CeilingCup", 0.12, 0.065, g2b(0.0, -0.055, 0.0), m["cast_iron"], verts=24)
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        b.add_hex_bolt(f"CanopyBolt_{bi}", 0.008, 0.014, g2b(math.cos(ang) * 0.165, -0.036, math.sin(ang) * 0.165), m["chrome_bezel"], rot=(0.0, 0.0, 0.0))

    b.add_cyl("CenterStemOuter", 0.032, 0.44, g2b(0.0, -0.26, 0.0), m["brass"], verts=20)
    b.add_cyl("CenterHubDrum", 0.16, 0.11, g2b(0.0, -0.49, 0.0), m["brass"], verts=28, bevel=0.003)
    b.add_sphere("CenterDomeShade", 0.14, g2b(0.0, -0.56, 0.0), m["lamp_bulb"], segs=24, rings=12)

    # Dual concentric horizontal brass rings + 8 radial arms + 8 milk-glass opal globe lamps
    b.add_torus("OuterBrassRing", 0.62, 0.016, g2b(0.0, -0.48, 0.0), m["brass"], major_segs=32, minor_segs=10)
    b.add_torus("InnerBrassRing", 0.36, 0.012, g2b(0.0, -0.44, 0.0), m["chrome_bezel"], major_segs=28, minor_segs=8)

    for gi in range(8):
        ang = 2.0 * math.pi * gi / 8.0
        ca, sa = math.cos(ang), math.sin(ang)
        rx, rz = ca * 0.62, sa * 0.62
        b.add_swept_tube(
            f"RadialArm_{gi}",
            [g2b(ca * 0.14, -0.47, sa * 0.14), g2b(ca * 0.40, -0.44, sa * 0.40), g2b(rx, -0.48, rz)],
            0.012,
            m["brass"],
            sides=10,
        )
        b.add_cyl(f"GlobeSocket_{gi}", 0.038, 0.055, g2b(rx, -0.515, rz), m["brass"], verts=18)
        b.add_cyl(f"GlobeGallery_{gi}", 0.048, 0.020, g2b(rx, -0.54, rz), m["chrome_bezel"], verts=18)
        b.add_sphere(f"OpalGlobe_{gi}", 0.095, g2b(rx, -0.615, rz), m["lamp_bulb"], segs=22, rings=12)
        b.add_cyl(f"ArmStayWire_{gi}", 0.006, 0.36, g2b(ca * 0.24, -0.26, sa * 0.24), m["brass"], rot=rot_g2b(sa * 32.0, 0.0, -ca * 32.0), verts=8)
        b.add_cyl(f"UpperRingStud_{gi}", 0.016, 0.045, g2b(ca * 0.36, -0.44, sa * 0.36), m["brass"], verts=12)
        b.add_cyl(f"OuterRingCollar_{gi}", 0.022, 0.038, g2b(rx, -0.48, rz), m["cast_iron"], verts=14)
        b.add_sphere(f"TopArmFinial_{gi}", 0.018, g2b(rx, -0.445, rz), m["brass"], segs=12, rings=8)
        b.add_sphere(f"GlobeBottomCap_{gi}", 0.014, g2b(rx, -0.715, rz), m["brass"], segs=10, rings=6)
        b.add_cyl(f"UpperRingStudOuter_{gi}", 0.012, 0.032, g2b(ca * 0.36, -0.44, sa * 0.36), m["brass"], verts=10)
        b.add_sphere(f"StemDropBead_{gi}", 0.014, g2b(ca * 0.24, -0.46, sa * 0.24), m["chrome_bezel"], segs=10, rings=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_soviet_chandelier.glb"), "Chandelier", cube_size=0.45)


# ==============================================================================
# 7. lobby_walnut_archway_frame.glb
#    Clean Retro-Soviet Walnut & Brass Partition Archway (3.56W x 3.32H x 0.56D)
# ==============================================================================
def build_walnut_archway_frame():
    b = CADBuilder("LobbyWalnutArchwayFrame")
    m = lobby_mats(b)

    # Clear portal opening spans X = -1.52..+1.52 (3.04m wide), Y = 0..2.86m (total height 3.32m < 3.40m VEST_HEIGHT)
    for sx in (-1.0, 1.0):
        jx = sx * 1.65
        b.add_box(f"JambPlinth_{int(sx)}", (0.28, 0.18, 0.56), g2b(jx, 0.09, 0.0), m["cast_iron"], bevel=0.003)
        b.add_box(f"JambKickBrass_{int(sx)}", (0.29, 0.05, 0.57), g2b(jx, 0.20, 0.0), m["brass"], bevel=0.002)
        b.add_box(f"JambWalnutPier_{int(sx)}", (0.26, 2.66, 0.52), g2b(jx, 1.55, 0.0), m["wood_walnut"], bevel=0.004)
        b.add_box(f"JambInnerLiner_{int(sx)}", (0.04, 2.86, 0.48), g2b(jx - sx * 0.125, 1.43, 0.0), m["wood_walnut"], bevel=0.002)
        b.add_box(f"JambCapitalCollar_{int(sx)}", (0.29, 0.075, 0.56), g2b(jx, 2.86, 0.0), m["brass"], bevel=0.003)
        for sz in (-0.265, 0.265):
            for fx in (-0.06, 0.0, 0.06):
                b.add_box(f"JambFlute_{int(sx)}_{int(sz*100)}_{int(fx*100)}", (0.024, 2.40, 0.016), g2b(jx + fx, 1.52, sz), m["brass"] if abs(fx) < 0.01 else m["wood_walnut"], bevel=0.001)
            for bi in range(4):
                by = 0.42 + bi * 0.72
                b.add_hex_bolt(f"JambBolt_{int(sx)}_{int(sz*100)}_{bi}", 0.008, 0.012, g2b(jx - sx * 0.10, by, sz * 1.01), m["brass"])
        for sb in range(4):
            b.add_box(f"SoffitBand_{int(sx)}_{sb}", (0.025, 0.06, 0.50), g2b(jx - sx * 0.135, 0.35 + sb * 0.72, 0.0), m["brass"], bevel=0.001)

    # Stepped Walnut & Brass Architrave Lintel (Y = 2.86..3.32m) + 14 Dentil Blocks + Twin Medallions
    b.add_box("ArchLintelSoffit", (3.54, 0.07, 0.54), g2b(0.0, 2.895, 0.0), m["brass"], bevel=0.003)
    b.add_box("ArchLintelWalnut", (3.52, 0.30, 0.52), g2b(0.0, 3.08, 0.0), m["wood_walnut"], bevel=0.004)
    b.add_box("ArchCorniceCap", (3.56, 0.09, 0.56), g2b(0.0, 3.275, 0.0), m["brass"], bevel=0.003)
    for sz in (-0.27, 0.27):
        for di in range(14):
            dx = -1.56 + di * 0.24
            b.add_box(f"DentilBlock_{int(sz*100)}_{di}", (0.065, 0.042, 0.032), g2b(dx, 2.96, sz), m["brass"], bevel=0.001)
        b.add_cyl(f"CenterMedallionRing_{int(sz*100)}", 0.11, 0.022, g2b(0.0, 3.11, sz), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
        b.add_cyl(f"CenterMedallionCore_{int(sz*100)}", 0.078, 0.028, g2b(0.0, 3.11, sz + (0.004 if sz > 0 else -0.004)), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
        for rx_c in (-1.62, -0.82, 0.82, 1.62):
            b.add_hex_bolt(f"CorniceBolt_{int(sz*100)}_{int(rx_c*100)}", 0.009, 0.014, g2b(rx_c, 3.275, sz * 1.04), m["cast_iron"])

    # Low 1.6cm Brushed-Brass & Terrazzo Ribbed Threshold Sill spanning X=-1.52..+1.52 (cosmetic, walks cleanly over)
    b.add_box("ThresholdBaseSill", (3.04, 0.014, 0.50), g2b(0.0, 0.007, 0.0), m["terrazzo_stone"], bevel=0.002)
    for rz in (-0.18, 0.0, 0.18):
        b.add_box(f"ThresholdBrassRib_{int(rz*100)}", (3.02, 0.018, 0.034), g2b(0.0, 0.009, rz), m["brass"], bevel=0.001)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_walnut_archway_frame.glb"), "WalnutArchway", cube_size=0.50)


# ==============================================================================
# 8. lobby_architectural_column.glb
#    Fluted Lobby Column w/ Walnut Wainscot, Brass Belt & Dual Opal Wall Sconces
#    (0.68W x 4.10H x 0.68D, ground Y=0.0, ceiling Y=4.10m)
# ==============================================================================
def build_architectural_column():
    b = CADBuilder("LobbyArchitecturalColumn")
    m = lobby_mats(b)

    # Terrazzo Plinth + Brass Mop Collar + 8 Anchor Bolts
    b.add_box("ColPlinthTerrazzo", (0.68, 0.16, 0.68), g2b(0.0, 0.08, 0.0), m["terrazzo_stone"], bevel=0.004)
    b.add_box("ColMopCollarBrass", (0.69, 0.045, 0.69), g2b(0.0, 0.18, 0.0), m["brass"], bevel=0.002)
    for bx in (-0.28, 0.28):
        for bz in (-0.28, 0.28):
            b.add_hex_bolt(f"ColFootBolt_{int(bx*100)}_{int(bz*100)}", 0.009, 0.014, g2b(bx, 0.165, bz), m["cast_iron"], rot=(0.0, 0.0, 0.0))

    # Walnut Wainscot Lower Wrap (Y=0.20..1.46m) + Recessed Moldings & Corner Rosettes + Brass Belt
    b.add_box("ColWalnutCore", (0.60, 1.26, 0.60), g2b(0.0, 0.83, 0.0), m["wood_walnut"], bevel=0.004)
    for f_idx, (fx, fz, ry_d) in enumerate(((0.0, 0.305, 0.0), (0.0, -0.305, 180.0), (0.305, 0.0, 90.0), (-0.305, 0.0, -90.0))):
        rot_v = rot_g2b(0.0, ry_d, 0.0)
        off_x = math.sin(math.radians(ry_d))
        off_z = math.cos(math.radians(ry_d))
        b.add_box(f"WainscotRailT_{f_idx}", (0.48, 0.045, 0.022), g2b(fx + off_x * 0.005, 1.32, fz + off_z * 0.005), m["brass"], rot=rot_v, bevel=0.002)
        b.add_box(f"WainscotRailB_{f_idx}", (0.48, 0.045, 0.022), g2b(fx + off_x * 0.005, 0.34, fz + off_z * 0.005), m["brass"], rot=rot_v, bevel=0.002)
        b.add_box(f"WainscotCenterRib_{f_idx}", (0.055, 0.90, 0.020), g2b(fx + off_x * 0.005, 0.83, fz + off_z * 0.005), m["wood_walnut"], rot=rot_v, bevel=0.002)
        for rx_s in (-0.21, 0.21):
            for ry_s in (0.34, 1.32):
                b.add_hex_bolt(f"WainscotStud_{f_idx}_{int(rx_s*100)}_{int(ry_s*100)}", 0.007, 0.012, g2b(fx + off_z * rx_s, ry_s, fz - off_x * rx_s), m["brass"], rot=rot_v)
    b.add_box("ColBrassBeltMain", (0.64, 0.06, 0.64), g2b(0.0, 1.49, 0.0), m["brass"], bevel=0.003)
    b.add_box("ColBrassBeltLip", (0.66, 0.025, 0.66), g2b(0.0, 1.535, 0.0), m["brass"], bevel=0.002)

    # Fluted Cream/Terrazzo Shaft (Y=1.54..3.84m) + 4 Corner Brass Vertical Beads + Capital Crown
    b.add_box("ColUpperShaft", (0.56, 2.30, 0.56), g2b(0.0, 2.69, 0.0), m["enamel_cream"], bevel=0.004)
    for cx_b in (-0.275, 0.275):
        for cz_b in (-0.275, 0.275):
            b.add_cyl(f"ColCornerBead_{int(cx_b*100)}_{int(cz_b*100)}", 0.020, 2.30, g2b(cx_b, 2.69, cz_b), m["brass"], verts=14)
    for f_idx, (fx, fz, ry_d) in enumerate(((0.0, 0.285, 0.0), (0.0, -0.285, 180.0), (0.285, 0.0, 90.0), (-0.285, 0.0, -90.0))):
        rot_v = rot_g2b(0.0, ry_d, 0.0)
        for fi in (-0.14, 0.0, 0.14):
            off_x = math.cos(math.radians(ry_d)) * fi
            off_z = -math.sin(math.radians(ry_d)) * fi
            b.add_box(f"ShaftFlute_{f_idx}_{int(fi*100)}", (0.036, 2.12, 0.018), g2b(fx + off_x, 2.68, fz + off_z), m["terrazzo_stone"], rot=rot_v, bevel=0.002)

    # Opposing Twin Brass & Opal-Glass Institutional Wall Sconces (±Z faces at Y=2.55m)
    for sz in (-1.0, 1.0):
        b.add_cyl(f"SconcePlate_{int(sz)}", 0.075, 0.022, g2b(0.0, 2.55, sz * 0.295), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
        b.add_swept_tube(f"SconceArm_{int(sz)}", [g2b(0.0, 2.55, sz * 0.305), g2b(0.0, 2.58, sz * 0.39), g2b(0.0, 2.66, sz * 0.43)], 0.011, m["brass"], sides=10)
        b.add_cyl(f"SconceCup_{int(sz)}", 0.036, 0.032, g2b(0.0, 2.68, sz * 0.43), m["brass"], verts=16)
        b.add_sphere(f"SconceOpalGlobe_{int(sz)}", 0.078, g2b(0.0, 2.755, sz * 0.43), m["lamp_bulb"], segs=20, rings=12)
        b.add_sphere(f"SconceTopFinial_{int(sz)}", 0.016, g2b(0.0, 2.842, sz * 0.43), m["brass"], segs=12, rings=8)

    # Stepped Coffered Capital Crown (Y=3.84..4.10m)
    b.add_box("ColNeckBrass", (0.62, 0.045, 0.62), g2b(0.0, 3.86, 0.0), m["brass"], bevel=0.002)
    b.add_box("ColCapMid", (0.64, 0.14, 0.64), g2b(0.0, 3.95, 0.0), m["terrazzo_stone"], bevel=0.004)
    b.add_box("ColCapTop", (0.68, 0.08, 0.68), g2b(0.0, 4.06, 0.0), m["brass"], bevel=0.003)
    for di in range(4):
        dx = -0.21 + di * 0.14
        for sz in (-0.33, 0.33):
            b.add_box(f"ColCapDentilZ_{di}_{int(sz*100)}", (0.045, 0.04, 0.025), g2b(dx, 3.99, sz), m["brass"], bevel=0.001)
            b.add_box(f"ColCapDentilX_{di}_{int(sz*100)}", (0.025, 0.04, 0.045), g2b(sz, 3.99, dx), m["brass"], bevel=0.001)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_architectural_column.glb"), "ArchColumn", cube_size=0.45)


# ==============================================================================
# 9. lobby_checkpoint_railing.glb
#    1984 Soviet Brushed-Stainless & Brass Glass Security Barrier (1.24W x 0.98H x 0.22D)
# ==============================================================================
def build_checkpoint_railing():
    b = CADBuilder("LobbyCheckpointRailing")
    m = lobby_mats(b)

    # 3 Anchored Stanchion Posts along local X (-0.56, 0.0, +0.56) -> rotate Y=90 to run along world Z!
    for pi, px in enumerate((-0.56, 0.0, 0.56)):
        b.add_cyl(f"PostBasePlate_{pi}", 0.082, 0.024, g2b(px, 0.012, 0.0), m["cast_iron"], verts=20)
        b.add_cyl(f"PostBaseBoot_{pi}", 0.048, 0.055, g2b(px, 0.05, 0.0), m["brass"], verts=18)
        b.add_cyl(f"PostShaft_{pi}", 0.028, 0.88, g2b(px, 0.50, 0.0), m["chrome_bezel"], verts=18)
        for ry in (0.16, 0.54, 0.88):
            b.add_cyl(f"PostCollar_{pi}_{int(ry*100)}", 0.035, 0.028, g2b(px, ry, 0.0), m["brass"], verts=18)
        b.add_sphere(f"PostFinialCap_{pi}", 0.038, g2b(px, 0.96, 0.0), m["brass"], segs=18, rings=10)
        for fi_p in (-0.024, 0.024):
            b.add_box(f"PostFluteRibX_{pi}_{int(fi_p*1000)}", (0.008, 0.72, 0.014), g2b(px + fi_p, 0.50, 0.0), m["brass"], bevel=0.001)
            b.add_box(f"PostFluteRibZ_{pi}_{int(fi_p*1000)}", (0.014, 0.72, 0.008), g2b(px, 0.50, fi_p), m["brass"], bevel=0.001)
        for ba in range(4):
            ang = 2.0 * math.pi * ba / 4.0 + math.pi * 0.25
            b.add_hex_bolt(f"PostAnchorBolt_{pi}_{ba}", 0.007, 0.014, g2b(px + math.cos(ang) * 0.062, 0.028, math.sin(ang) * 0.062), m["brass"], rot=(0.0, 0.0, 0.0))

    # Horizontal Rails + Ferrules + 2 Framed Frosted-Glass Divider Bays w/ Brass Clamp Brackets & Diamond Emblems
    b.add_cyl("TopHandrailBrass", 0.024, 1.24, g2b(0.0, 0.91, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for hx in (-0.615, 0.615):
        b.add_sphere(f"RailEndCap_{int(hx*1000)}", 0.026, g2b(hx, 0.91, 0.0), m["brass"], segs=14, rings=8)
    b.add_cyl("MidCrossbarSteel", 0.016, 1.14, g2b(0.0, 0.54, 0.0), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("LowerKickBarBrass", 0.014, 1.14, g2b(0.0, 0.16, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    for fx_r in (-0.51, -0.05, 0.05, 0.51):
        b.add_cyl(f"TopRailFerrule_{int(fx_r*100)}", 0.030, 0.032, g2b(fx_r, 0.91, 0.0), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
        b.add_cyl(f"LowerRailFerrule_{int(fx_r*100)}", 0.020, 0.028, g2b(fx_r, 0.16, 0.0), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    for bi, bx in enumerate((-0.28, 0.28)):
        b.add_box(f"GlassPanel_{bi}", (0.48, 0.62, 0.014), g2b(bx, 0.53, 0.0), m["glass_window"], bevel=0.001)
        b.add_box(f"GlassFrameT_{bi}", (0.50, 0.022, 0.026), g2b(bx, 0.84, 0.0), m["brass"], bevel=0.001)
        b.add_box(f"GlassFrameB_{bi}", (0.50, 0.022, 0.026), g2b(bx, 0.22, 0.0), m["brass"], bevel=0.001)
        b.add_box(f"GlassFrameL_{bi}", (0.020, 0.62, 0.026), g2b(bx - 0.24, 0.53, 0.0), m["brass"], bevel=0.001)
        b.add_box(f"GlassFrameR_{bi}", (0.020, 0.62, 0.026), g2b(bx + 0.24, 0.53, 0.0), m["brass"], bevel=0.001)
        b.add_box(f"DiamondEmblem_{bi}", (0.075, 0.075, 0.022), g2b(bx, 0.54, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.002)
        b.add_box(f"DiamondCore_{bi}", (0.042, 0.042, 0.026), g2b(bx, 0.54, 0.0), m["alarm_red"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.001)
        for db in (-0.055, 0.055):
            b.add_hex_bolt(f"DiamondStudH_{bi}_{int(db*1000)}", 0.005, 0.030, g2b(bx + db, 0.54, 0.0), m["brass"])
            b.add_hex_bolt(f"DiamondStudV_{bi}_{int(db*1000)}", 0.005, 0.030, g2b(bx, 0.54 + db, 0.0), m["brass"])
        for sx in (-0.23, 0.23):
            for sy in (0.28, 0.78):
                b.add_box(f"GlassClamp_{bi}_{int(sx*100)}_{int(sy*100)}", (0.038, 0.042, 0.036), g2b(bx + sx, sy, 0.0), m["chrome_bezel"], bevel=0.002)
                b.add_hex_bolt(f"ClampBoltF_{bi}_{int(sx*100)}_{int(sy*100)}", 0.005, 0.042, g2b(bx + sx, sy, 0.0), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_checkpoint_railing.glb"), "CheckpointRailing", cube_size=0.40)


# ==============================================================================
# 10. lobby_minatom_info_stand.glb
#     Freestanding Visitor Notice Board, Brochure Lectern & Standing Ash Urn
#     (1.18W x 1.92H x 0.48D, front +Z)
# ==============================================================================
def build_minatom_info_stand():
    b = CADBuilder("LobbyMinatomInfoStand")
    m = lobby_mats(b)

    # Stand Twin Pedestal Bases + Fluted Walnut Uprights (centered around X = -0.10)
    for sx in (-0.42, 0.22):
        b.add_box(f"StandFootTerrazzo_{int(sx*100)}", (0.16, 0.06, 0.44), g2b(sx, 0.03, 0.0), m["terrazzo_stone"], bevel=0.004)
        b.add_box(f"StandFootBrass_{int(sx*100)}", (0.14, 0.03, 0.36), g2b(sx, 0.075, 0.0), m["brass"], bevel=0.002)
        b.add_cyl(f"StandPostWalnut_{int(sx*100)}", 0.036, 1.72, g2b(sx, 0.94, 0.0), m["wood_walnut"], verts=20)
        for ry in (0.18, 0.94, 1.80):
            b.add_cyl(f"StandPostCollar_{int(sx*100)}_{int(ry*100)}", 0.044, 0.032, g2b(sx, ry, 0.0), m["brass"], verts=20)
        b.add_sphere(f"StandTopFinial_{int(sx*100)}", 0.040, g2b(sx, 1.85, 0.0), m["brass"], segs=16, rings=10)
        for sz in (-0.17, 0.17):
            b.add_hex_bolt(f"StandBaseBolt_{int(sx*100)}_{int(sz*100)}", 0.007, 0.012, g2b(sx, 0.068, sz), m["cast_iron"], rot=(0.0, 0.0, 0.0))
        for fa_i in range(4):
            fa = fa_i * math.pi * 0.5
            b.add_box(f"StandFluteBead_{int(sx*100)}_{fa_i}", (0.010, 1.62, 0.010), g2b(sx + math.cos(fa) * 0.036, 0.94, math.sin(fa) * 0.036), m["brass"], bevel=0.001)
        for gx_s in (-0.06, 0.06):
            b.add_box(f"FootGusset_{int(sx*100)}_{int(gx_s*100)}", (0.018, 0.09, 0.05), g2b(sx + gx_s, 0.13, 0.0), m["brass"], bevel=0.001)

    b.add_cyl("StandCrossStretcher", 0.018, 0.64, g2b(-0.10, 0.26, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("StandUpperCrossBar", 0.014, 0.64, g2b(-0.10, 0.88, -0.02), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    # Sloped Brochure Lectern Shelf (Y=0.94m) w/ Brass Dividers & Layered MINATOM Pamphlets
    b.add_box("LecternWalnutBoard", (0.76, 0.032, 0.28), g2b(-0.10, 0.94, 0.10), m["wood_walnut"], rot=rot_g2b(24.0, 0.0, 0.0), bevel=0.003)
    b.add_box("LecternBrassLip", (0.76, 0.034, 0.022), g2b(-0.10, 0.895, 0.215), m["brass"], rot=rot_g2b(24.0, 0.0, 0.0), bevel=0.002)
    for d_i, dx_p in enumerate((-0.40, -0.20, 0.0, 0.20)):
        b.add_box(f"LecternDividerBar_{d_i}", (0.016, 0.024, 0.24), g2b(dx_p, 0.96, 0.10), m["brass"], rot=rot_g2b(24.0, 0.0, 0.0), bevel=0.001)
    for pi, px in enumerate((-0.30, -0.10, 0.10)):
        b.add_box(f"PamphletBaseSheet_{pi}", (0.16, 0.008, 0.22), g2b(px, 0.955, 0.105), m["aged_paper"], rot=rot_g2b(24.0, (pi - 1) * 2.0, 0.0), bevel=0.001)
        b.add_box(f"PamphletSheet_{pi}", (0.15, 0.008, 0.21), g2b(px, 0.964, 0.102), m["aged_paper"], rot=rot_g2b(24.0, (pi - 1) * 5.0, 0.0), bevel=0.001)
        b.add_box(f"PamphletRedStripe_{pi}", (0.14, 0.009, 0.025), g2b(px, 0.992, 0.048), m["alarm_red"], rot=rot_g2b(24.0, (pi - 1) * 5.0, 0.0), bevel=0.001)

    # Upper Framed Notice Showcase (Y=1.22..1.74m, center (-0.10, 1.48, 0.04)) w/ Dark Plaque Pad & Crest & Hooded Lamp
    b.add_box("NoticeFrameBack", (0.86, 0.54, 0.045), g2b(-0.10, 1.48, 0.015), m["wood_walnut"], bevel=0.004)
    b.add_box("NoticePlaquePad", (0.82, 0.44, 0.020), g2b(-0.10, 1.48, 0.048), m["plaque_pad"], bevel=0.002)
    b.add_box("NoticeTrimT", (0.88, 0.042, 0.055), g2b(-0.10, 1.73, 0.025), m["brass"], bevel=0.002)
    b.add_box("NoticeTrimB", (0.88, 0.042, 0.055), g2b(-0.10, 1.23, 0.025), m["brass"], bevel=0.002)
    for sx in (-0.52, 0.32):
        b.add_box(f"NoticeTrimSide_{int(sx*100)}", (0.042, 0.54, 0.055), g2b(sx, 1.48, 0.025), m["brass"], bevel=0.002)
        for sy_r in (1.23, 1.73):
            b.add_box(f"NoticeCornerBrace_{int(sx*100)}_{int(sy_r*100)}", (0.068, 0.068, 0.014), g2b(sx, sy_r, 0.054), m["brass"], bevel=0.002)
    b.add_cyl("NoticeCrestRing", 0.062, 0.018, g2b(-0.10, 1.80, 0.025), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    b.add_cyl("NoticeCrestRedDisc", 0.044, 0.022, g2b(-0.10, 1.80, 0.028), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    for bi in range(4):
        bx = -0.44 + bi * 0.226
        b.add_hex_bolt(f"NoticeBoltT_{bi}", 0.006, 0.012, g2b(bx, 1.73, 0.056), m["brass"])
        b.add_hex_bolt(f"NoticeBoltB_{bi}", 0.006, 0.012, g2b(bx, 1.23, 0.056), m["brass"])
    b.add_swept_tube("DisplayLampArm", [g2b(-0.10, 1.75, 0.03), g2b(-0.10, 1.83, 0.14), g2b(-0.10, 1.79, 0.22)], 0.010, m["brass"], sides=10)
    b.add_cyl("DisplayLampHood", 0.032, 0.36, g2b(-0.10, 1.77, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_cyl("DisplayLampBulb", 0.020, 0.30, g2b(-0.10, 1.755, 0.22), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)

    # Accompanying Grounded Terrazzo & Brass Standing Ash/Umbrella Urn (X = +0.50, Z = 0.05) w/ Fluted Brass Ribs
    ux, uz = 0.50, 0.05
    b.add_cyl("UrnFootRing", 0.15, 0.036, g2b(ux, 0.018, uz), m["cast_iron"], verts=24)
    b.add_cyl("UrnBodyCylinder", 0.135, 0.58, g2b(ux, 0.32, uz), m["terrazzo_stone"], verts=24, bevel=0.003)
    for uy in (0.14, 0.36, 0.58):
        b.add_cyl(f"UrnBrassBand_{int(uy*100)}", 0.142, 0.028, g2b(ux, uy, uz), m["brass"], verts=24)
    b.add_torus("UrnTopRim", 0.135, 0.016, g2b(ux, 0.625, uz), m["brass"], major_segs=24, minor_segs=8)
    b.add_cyl("UrnSandBowl", 0.118, 0.028, g2b(ux, 0.60, uz), m["bakelite"], verts=20)
    b.add_box("UrnPerforatedBridge", (0.20, 0.012, 0.036), g2b(ux, 0.616, uz), m["chrome_bezel"], bevel=0.002)
    for ua in range(8):
        ang_u = 2.0 * math.pi * ua / 8.0
        b.add_box(f"UrnFluteRib_{ua}", (0.014, 0.40, 0.014), g2b(ux + math.cos(ang_u) * 0.138, 0.36, uz + math.sin(ang_u) * 0.138), m["brass"], rot=rot_g2b(0.0, -math.degrees(ang_u), 0.0), bevel=0.001)
        b.add_hex_bolt(f"UrnBandBolt_{ua}", 0.005, 0.010, g2b(ux + math.cos(ang_u) * 0.144, 0.58, uz + math.sin(ang_u) * 0.144), m["brass"], rot=(0.0, -ang_u + math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_minatom_info_stand.glb"), "InfoStand", cube_size=0.45)


# ==============================================================================
# 11. lobby_propaganda_poster_frame.glb
#     1984 Soviet Walnut & Brass Gallery Poster Showcase w/ Star Crest & Lamp
#     (1.12W x 1.62H x 0.22D, centered X=0, Y=0, wall back flush at Z=0.0)
# ==============================================================================
def build_propaganda_poster_frame():
    b = CADBuilder("LobbyPropagandaPosterFrame")
    m = lobby_mats(b)

    # Flush wall cleat & recessed matte backing board (QuadMesh poster sits cleanly at Z=+0.048)
    b.add_box("PosterBackPanel", (1.06, 1.46, 0.024), g2b(0.0, 0.0, 0.014), m["bakelite"], bevel=0.002)
    for wy in (-0.56, 0.56):
        b.add_box(f"WallCleatBar_{int(wy*100)}", (0.98, 0.055, 0.012), g2b(0.0, wy, 0.006), m["cast_iron"], bevel=0.001)

    # Split Walnut Outer Molding Frame leaving clean 0.94W x 1.32H aperture
    b.add_box("OuterFrameTop", (1.12, 0.12, 0.075), g2b(0.0, 0.72, 0.040), m["wood_walnut"], bevel=0.004)
    b.add_box("OuterFrameBot", (1.12, 0.12, 0.075), g2b(0.0, -0.72, 0.040), m["wood_walnut"], bevel=0.004)
    b.add_box("OuterFrameLeft", (0.10, 1.34, 0.072), g2b(-0.51, 0.0, 0.038), m["wood_walnut"], bevel=0.004)
    b.add_box("OuterFrameRight", (0.10, 1.34, 0.072), g2b(0.51, 0.0, 0.038), m["wood_walnut"], bevel=0.004)

    # Inner Beveled Brass Liner Strips + Clear Protective Glass Pane (Z=+0.068)
    b.add_box("BrassLinerTop", (0.96, 0.024, 0.048), g2b(0.0, 0.665, 0.056), m["brass"], bevel=0.002)
    b.add_box("BrassLinerBot", (0.96, 0.024, 0.048), g2b(0.0, -0.665, 0.056), m["brass"], bevel=0.002)
    b.add_box("BrassLinerLeft", (0.024, 1.32, 0.048), g2b(-0.468, 0.0, 0.056), m["brass"], bevel=0.002)
    b.add_box("BrassLinerRight", (0.024, 1.32, 0.048), g2b(0.468, 0.0, 0.056), m["brass"], bevel=0.002)
    b.add_box("PosterGlassPane", (0.93, 1.31, 0.008), g2b(0.0, 0.0, 0.068), m["glass_window"], bevel=0.001)

    # Corner L-Brackets + 8 Top Dentil Blocks + Perimeter Brass Rivets & Side Flanges
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            cx, cy = sx * 0.495, sy * 0.705
            b.add_box(f"CornerPlateH_{int(sx)}_{int(sy)}", (0.12, 0.045, 0.016), g2b(cx - sx * 0.04, cy, 0.080), m["brass"], bevel=0.002)
            b.add_box(f"CornerPlateV_{int(sx)}_{int(sy)}", (0.045, 0.12, 0.016), g2b(cx, cy - sy * 0.04, 0.080), m["brass"], bevel=0.002)
            b.add_hex_bolt(f"CornerBolt_{int(sx)}_{int(sy)}", 0.008, 0.014, g2b(cx, cy, 0.090), m["cast_iron"])
    for di in range(8):
        dx = -0.42 + di * 0.12
        b.add_box(f"TopDentil_{di}", (0.042, 0.028, 0.022), g2b(dx, 0.775, 0.080), m["brass"], bevel=0.001)
        b.add_box(f"BotDentil_{di}", (0.042, 0.024, 0.020), g2b(dx, -0.755, 0.080), m["brass"], bevel=0.001)
    for si in range(6):
        sy = -0.50 + si * 0.20
        for sx in (-0.51, 0.51):
            b.add_hex_bolt(f"SideStud_{int(sx*100)}_{si}", 0.006, 0.012, g2b(sx, sy, 0.078), m["brass"])
    for sx in (-0.535, 0.535):
        for fx in (-0.014, 0.014):
            b.add_box(f"SideFluteTrim_{int(sx*1000)}_{int(fx*1000)}", (0.010, 1.18, 0.014), g2b(sx + fx * 0.2, 0.0, 0.078), m["brass"], bevel=0.001)
    for cy_s in (-0.42, 0.42):
        for sx in (-0.555, 0.555):
            b.add_box(f"SideClampEar_{int(sx*100)}_{int(cy_s*100)}", (0.032, 0.085, 0.040), g2b(sx, cy_s, 0.030), m["cast_iron"], bevel=0.002)
            b.add_hex_bolt(f"SideClampBolt_{int(sx*100)}_{int(cy_s*100)}", 0.006, 0.016, g2b(sx + (0.012 if sx > 0 else -0.012), cy_s, 0.030), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Bottom Brass Slogan Ledge & Nameplate Pad
    b.add_box("BottomLedgeBrass", (1.14, 0.038, 0.105), g2b(0.0, -0.785, 0.052), m["brass"], bevel=0.003)
    b.add_box("BottomPlaquePad", (0.66, 0.058, 0.018), g2b(0.0, -0.72, 0.080), m["plaque_pad"], bevel=0.001)
    for rx in (-0.30, 0.30):
        for ry in (-0.74, -0.70):
            b.add_hex_bolt(f"PlaqueRiv_{int(rx*100)}_{int(ry*100)}", 0.005, 0.010, g2b(rx, ry, 0.090), m["brass"])

    # Sculpted Soviet Crimson Star & Wing Pediment Crest atop Frame (Y=+0.82m)
    b.add_cyl("CrestRingDisc", 0.095, 0.022, g2b(0.0, 0.82, 0.055), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("CrestCrimsonCore", 0.072, 0.028, g2b(0.0, 0.82, 0.060), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    for ai in range(5):
        ang_s = 90.0 + ai * 72.0
        b.add_box(f"StarSpike_{ai}", (0.020, 0.062, 0.014), g2b(math.cos(math.radians(ang_s)) * 0.028, 0.82 + math.sin(math.radians(ang_s)) * 0.028, 0.076), m["brass"], rot=rot_g2b(0.0, 0.0, ang_s - 90.0), bevel=0.001)
    for lx_s in (-1.0, 1.0):
        for wi in range(3):
            b.add_box(f"WingBar_{int(lx_s)}_{wi}", (0.14 - wi * 0.025, 0.018, 0.018), g2b(lx_s * (0.17 - wi * 0.01), 0.805 + wi * 0.026, 0.052), m["brass"], bevel=0.001)

    # Twin-Arm Swept Brass Gallery Picture Lamp above Poster (illuminating face w/o shadow block)
    for ax in (-0.28, 0.28):
        b.add_cyl(f"LampRosette_{int(ax*100)}", 0.028, 0.020, g2b(ax, 0.74, 0.082), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        b.add_swept_tube(f"LampGooseneck_{int(ax*100)}", [g2b(ax, 0.74, 0.088), g2b(ax, 0.81, 0.16), g2b(ax, 0.77, 0.22)], 0.009, m["brass"], sides=10)
        b.add_cyl(f"LampHoodCap_{int(ax*100)}", 0.028, 0.014, g2b(ax * 1.06, 0.76, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    b.add_cyl("GalleryLampHood", 0.026, 0.60, g2b(0.0, 0.76, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_cyl("GalleryLampBulb", 0.016, 0.52, g2b(0.0, 0.748, 0.22), m["lamp_bulb"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_propaganda_poster_frame.glb"), "PosterFrame", cube_size=0.45)


# ==============================================================================
# 12. lobby_ceremonial_banner_stand.glb
#     Freestanding Crimson Velvet Soviet Ceremonial Flag Standard (0.94W x 3.12H x 0.58D)
# ==============================================================================
def build_ceremonial_banner_stand():
    b = CADBuilder("LobbyCeremonialBannerStand")
    m = lobby_mats(b)

    # Stepped Terrazzo, Cast-Iron & Walnut Ceremonial Pedestal (Y = 0.0..0.34m)
    b.add_box("BannerFootIron", (0.58, 0.06, 0.58), g2b(0.0, 0.03, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("BannerPlinthTerrazzo", (0.50, 0.13, 0.50), g2b(0.0, 0.125, 0.0), m["terrazzo_stone"], bevel=0.005)
    b.add_box("BannerCollarBrass", (0.42, 0.04, 0.42), g2b(0.0, 0.21, 0.0), m["brass"], bevel=0.003)
    b.add_box("BannerRiserWalnut", (0.34, 0.11, 0.34), g2b(0.0, 0.285, 0.0), m["wood_walnut"], bevel=0.004)
    b.add_cyl("BannerPoleSocket", 0.085, 0.065, g2b(0.0, 0.365, 0.0), m["brass"], verts=20)
    for bx in (-0.22, 0.22):
        for bz in (-0.22, 0.22):
            b.add_hex_bolt(f"PedestalAnchor_{int(bx*100)}_{int(bz*100)}", 0.010, 0.016, g2b(bx, 0.068, bz), m["brass"], rot=(0.0, 0.0, 0.0))
            b.add_box(f"PedestalCornerTrim_{int(bx*100)}_{int(bz*100)}", (0.055, 0.13, 0.055), g2b(bx * 0.96, 0.125, bz * 0.96), m["brass"], bevel=0.002)
    b.add_box("PedestalPlaquePad", (0.28, 0.085, 0.018), g2b(0.0, 0.285, 0.175), m["plaque_pad"], bevel=0.001)
    for pbx in (-0.125, 0.125):
        b.add_hex_bolt(f"PedestalPlaqueBolt_{int(pbx*1000)}", 0.005, 0.010, g2b(pbx, 0.285, 0.186), m["brass"])

    # Tall Fluted Brass Flagpole + Turned Collar Rings + Peace-Atom & Crimson Star Finial (Y=0.35..3.14m)
    b.add_cyl("BannerFlagpole", 0.026, 2.66, g2b(0.0, 1.68, 0.0), m["brass"], verts=20)
    for fi in range(4):
        fa = fi * math.pi * 0.5
        b.add_box(f"PoleFluteRib_{fi}", (0.008, 2.48, 0.008), g2b(math.cos(fa) * 0.025, 1.66, math.sin(fa) * 0.025), m["chrome_bezel"], bevel=0.001)
    for cy_r in (0.48, 0.92, 1.56, 2.52, 2.96):
        b.add_cyl(f"PoleCollar_{int(cy_r*100)}", 0.036, 0.032, g2b(0.0, cy_r, 0.0), m["brass"], verts=20)
    # Finial (Y=2.98..3.16m): Peace-Atom orbital rings + crimson sphere + spear tip
    b.add_cone("FinialNeckCone", 0.045, 0.024, 0.06, g2b(0.0, 2.99, 0.0), m["brass"], verts=20)
    b.add_sphere("FinialCrimsonNucleus", 0.044, g2b(0.0, 3.06, 0.0), m["alarm_red"], segs=20, rings=12)
    for ang_d in (0.0, 60.0, -60.0):
        b.add_torus(f"FinialAtomOrbit_{int(ang_d)}", 0.095, 0.008, g2b(0.0, 3.06, 0.0), m["brass"], rot=rot_g2b(90.0, 0.0, ang_d), major_segs=28, minor_segs=8)
    b.add_cone("FinialSpireTip", 0.020, 0.003, 0.11, g2b(0.0, 3.16, 0.0), m["brass"], verts=16)

    # Horizontal Crossbar + Hanging Braided Cords & Tassels (Z=+0.08m offset cleanly clear of pole!)
    b.add_box("CrossbarMountArm", (0.05, 0.05, 0.10), g2b(0.0, 2.52, 0.04), m["brass"], bevel=0.002)
    b.add_cyl("CrossbarPole", 0.016, 0.88, g2b(0.0, 2.52, 0.08), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for ex_c in (-0.455, 0.455):
        b.add_sphere(f"CrossbarFinial_{int(ex_c*1000)}", 0.026, g2b(ex_c, 2.52, 0.08), m["brass"], segs=16, rings=10)
        b.add_swept_tube(f"BraidedCord_{int(ex_c*1000)}", [g2b(ex_c * 0.86, 2.51, 0.08), g2b(ex_c * 0.90, 2.02, 0.09), g2b(ex_c * 0.92, 1.56, 0.085)], 0.008, m["brass"], sides=8)
        b.add_cone(f"CordTasselCone_{int(ex_c*1000)}", 0.012, 0.028, 0.065, g2b(ex_c * 0.92, 1.52, 0.085), m["brass"], verts=14)
        b.add_sphere(f"CordTasselKnot_{int(ex_c*1000)}", 0.016, g2b(ex_c * 0.92, 1.555, 0.085), m["brass"], segs=12, rings=8)

    # Draped Multi-Strip Rippled Crimson Ceremonial Banner + Gold Trim + 15 Bottom Tassels + Front Crest
    for pi in range(9):
        px = -0.34 + pi * 0.085
        wave_z = 0.082 + math.sin(pi * 0.85) * 0.018
        b.add_box(f"BannerPleat_{pi}", (0.092, 1.58, 0.016), g2b(px, 1.70, wave_z), m["alarm_red"] if pi % 2 == 0 else m["vinyl_burgundy"], bevel=0.002)
    b.add_box("BannerTopGoldTrim", (0.78, 0.036, 0.026), g2b(0.0, 2.48, 0.085), m["brass"], bevel=0.002)
    b.add_box("BannerBotGoldTrim", (0.78, 0.042, 0.026), g2b(0.0, 0.91, 0.085), m["brass"], bevel=0.002)
    for bi_t in range(10):
        bx_t = -0.34 + bi_t * 0.0755
        b.add_hex_bolt(f"BannerTopStud_{bi_t}", 0.006, 0.012, g2b(bx_t, 2.48, 0.100), m["brass"])
        b.add_hex_bolt(f"BannerBotStud_{bi_t}", 0.006, 0.012, g2b(bx_t, 0.91, 0.100), m["brass"])
    for sx in (-0.385, 0.385):
        b.add_box(f"BannerSidePiping_{int(sx*1000)}", (0.024, 1.60, 0.024), g2b(sx, 1.70, 0.085), m["brass"], bevel=0.002)
    for ti in range(15):
        tx = -0.35 + ti * 0.050
        tz = 0.085 + math.sin(ti * 0.55) * 0.012
        b.add_cyl(f"BannerFringe_{ti}", 0.009, 0.085, g2b(tx, 0.845, tz), m["brass"], verts=10)
    # Embossed Soviet Emblem Medallion centered on Banner front
    b.add_torus("BannerCrestOuterRing", 0.14, 0.012, g2b(0.0, 1.82, 0.108), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=8)
    b.add_cyl("BannerCrestDisc", 0.115, 0.014, g2b(0.0, 1.82, 0.104), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("BannerCrestRedCore", 0.088, 0.018, g2b(0.0, 1.82, 0.107), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22)
    for ai in range(5):
        ang_b = 90.0 + ai * 72.0
        b.add_box(f"BannerCrestStar_{ai}", (0.022, 0.068, 0.014), g2b(math.cos(math.radians(ang_b)) * 0.030, 1.82 + math.sin(math.radians(ang_b)) * 0.030, 0.116), m["brass"], rot=rot_g2b(0.0, 0.0, ang_b - 90.0), bevel=0.001)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_ceremonial_banner_stand.glb"), "BannerStand", cube_size=0.45)


# ==============================================================================
# 13. lobby_incident_counter_display.glb
#     MINATOM-84 "DAYS WITHOUT MELTDOWN" Mechanical Flip-Digit Board & KGB Lock
#     (1.34W x 0.86H x 0.18D, centered X=0, Y=0, wall back flush at Z=0.0)
# ==============================================================================
def build_incident_counter_display():
    b = CADBuilder("LobbyIncidentCounterDisplay")
    m = lobby_mats(b)

    # Flush Backplate + Split Walnut & Cast-Iron Cabinet leaving clean 1.12W x 0.56H aperture (QuadMesh at Z=+0.056)
    b.add_box("CounterBackplate", (1.28, 0.78, 0.024), g2b(0.0, 0.0, 0.014), m["bakelite"], bevel=0.002)
    b.add_box("CabFrameTop", (1.34, 0.13, 0.085), g2b(0.0, 0.345, 0.044), m["wood_walnut"], bevel=0.004)
    b.add_box("CabFrameBot", (1.34, 0.15, 0.095), g2b(0.0, -0.355, 0.048), m["wood_walnut"], bevel=0.004)
    b.add_box("CabFrameLeft", (0.11, 0.57, 0.082), g2b(-0.615, 0.0, 0.042), m["wood_walnut"], bevel=0.004)
    b.add_box("CabFrameRight", (0.11, 0.57, 0.082), g2b(0.615, 0.0, 0.042), m["wood_walnut"], bevel=0.004)

    # Brushed Brass Inner Window Bezel + Clear Protective Glass (Z=+0.072)
    b.add_box("WinBezelTop", (1.14, 0.024, 0.052), g2b(0.0, 0.282, 0.060), m["brass"], bevel=0.002)
    b.add_box("WinBezelBot", (1.14, 0.024, 0.052), g2b(0.0, -0.282, 0.060), m["brass"], bevel=0.002)
    b.add_box("WinBezelLeft", (0.024, 0.56, 0.052), g2b(-0.562, 0.0, 0.060), m["brass"], bevel=0.002)
    b.add_box("WinBezelRight", (0.024, 0.56, 0.052), g2b(0.562, 0.0, 0.060), m["brass"], bevel=0.002)
    b.add_box("CounterWindowGlass", (1.11, 0.54, 0.008), g2b(0.0, 0.0, 0.072), m["glass_window"], bevel=0.001)

    # Armored Steel Corner Gussets + Side Louvers + Perimeter Bolts
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            cx, cy = sx * 0.61, sy * 0.36
            b.add_box(f"CornerSteelH_{int(sx)}_{int(sy)}", (0.14, 0.048, 0.018), g2b(cx - sx * 0.04, cy, 0.090), m["cast_iron"], bevel=0.002)
            b.add_box(f"CornerSteelV_{int(sx)}_{int(sy)}", (0.048, 0.14, 0.018), g2b(cx, cy - sy * 0.04, 0.090), m["cast_iron"], bevel=0.002)
            b.add_hex_bolt(f"CornerSteelBolt_{int(sx)}_{int(sy)}", 0.008, 0.014, g2b(cx, cy, 0.100), m["brass"])
        for li in range(6):
            ly = -0.18 + li * 0.072
            b.add_box(f"SideLouverFin_{int(sx)}_{li}", (0.016, 0.022, 0.044), g2b(sx * 0.675, ly, 0.042), m["cast_iron"], bevel=0.001)

    # Top Industrial Header Molding, Conduit Risers & Twin Caged Beacon Lamps
    b.add_box("TopBrassCrown", (1.36, 0.036, 0.105), g2b(0.0, 0.422, 0.052), m["brass"], bevel=0.002)
    for rx_t in (-0.36, 0.36):
        b.add_cyl(f"TopConduitFlange_{int(rx_t*100)}", 0.028, 0.024, g2b(rx_t, 0.448, 0.045), m["cast_iron"], verts=16)
        b.add_cyl(f"TopConduitPipe_{int(rx_t*100)}", 0.014, 0.22, g2b(rx_t, 0.56, 0.045), m["chrome_bezel"], verts=14)
    for bx_t, bcol, btag in ((-0.54, m["led_green"], "Safe"), (0.54, m["led_amber"], "Warn")):
        b.add_cyl(f"BeaconPedestal_{btag}", 0.038, 0.036, g2b(bx_t, 0.455, 0.052), m["cast_iron"], verts=18)
        b.add_cyl(f"BeaconBulb_{btag}", 0.028, 0.068, g2b(bx_t, 0.505, 0.052), bcol, verts=16)
        b.add_sphere(f"BeaconDome_{btag}", 0.028, g2b(bx_t, 0.538, 0.052), bcol, segs=16, rings=10)
        b.add_torus(f"BeaconCageRing_{btag}", 0.036, 0.005, g2b(bx_t, 0.528, 0.052), m["brass"], major_segs=18, minor_segs=6)
        for ci_b in range(4):
            ca_b = ci_b * math.pi * 0.5
            b.add_cyl(f"BeaconStrut_{btag}_{ci_b}", 0.004, 0.088, g2b(bx_t + math.cos(ca_b) * 0.034, 0.508, 0.052 + math.sin(ca_b) * 0.034), m["brass"], verts=8)
    for ri_t in range(8):
        b.add_hex_bolt(f"HeaderStud_{ri_t}", 0.006, 0.012, g2b(-0.42 + ri_t * 0.12, 0.345, 0.092), m["brass"])
        b.add_hex_bolt(f"FooterStud_{ri_t}", 0.006, 0.012, g2b(-0.42 + ri_t * 0.12, -0.405, 0.096), m["brass"])
    for sx in (-0.615, 0.615):
        for sy_f in (-0.18, 0.0, 0.18):
            b.add_hex_bolt(f"SideFrameBolt_{int(sx*100)}_{int(sy_f*100)}", 0.006, 0.012, g2b(sx, sy_f, 0.086), m["brass"])
    for rx_c in (-0.48, 0.48):
        for ry_c in (-0.34, 0.34):
            b.add_box(f"WallMountEar_{int(rx_c*100)}_{int(ry_c*100)}", (0.055, 0.055, 0.016), g2b(rx_c, ry_c, 0.008), m["cast_iron"], bevel=0.001)

    # Lower Physical Key-Lock Reset Guard, Red KGB Padlock & Bottom Nameplate Pad
    b.add_box("BottomPlaquePad", (0.76, 0.072, 0.018), g2b(-0.10, -0.355, 0.094), m["plaque_pad"], bevel=0.001)
    for rbx in (-0.45, 0.25):
        b.add_hex_bolt(f"BotPlaqueBolt_{int(rbx*100)}", 0.006, 0.012, g2b(rbx, -0.355, 0.104), m["brass"])
    b.add_box("ResetGuardHousing", (0.14, 0.095, 0.042), g2b(0.42, -0.355, 0.104), m["cast_iron"], bevel=0.002)
    b.add_box("ResetFaceBrass", (0.09, 0.065, 0.016), g2b(0.42, -0.355, 0.126), m["brass"], bevel=0.001)
    b.add_cyl("ResetKeyCylinder", 0.014, 0.018, g2b(0.42, -0.350, 0.136), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_box("KGBPadlockBody", (0.032, 0.040, 0.018), g2b(0.42, -0.405, 0.136), m["alarm_red"], bevel=0.002)
    b.add_torus("KGBPadlockShackle", 0.012, 0.004, g2b(0.42, -0.376, 0.136), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=16, minor_segs=6)
    b.add_box("KGBLeadSealTab", (0.022, 0.022, 0.012), g2b(0.465, -0.395, 0.134), m["alarm_red"], bevel=0.001)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_incident_counter_display.glb"), "IncidentBoard", cube_size=0.45)


def main():
    builders = [
        build_security_booth,
        build_soviet_turnstile,
        build_main_entrance_portal,
        build_main_entrance_frame,
        build_main_entrance_door_leaf,
        build_waiting_bench_set,
        build_honor_board_display,
        build_soviet_chandelier,
        build_walnut_archway_frame,
        build_architectural_column,
        build_checkpoint_railing,
        build_minatom_info_stand,
        build_propaganda_poster_frame,
        build_ceremonial_banner_stand,
        build_incident_counter_display,
    ]
    results = []
    for fn in builders:
        results.append(fn())
    print(f"[FORGE-LOBBY] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
