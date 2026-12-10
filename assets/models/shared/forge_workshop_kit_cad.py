"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Workshop & 6kV Fuse System Kit (7 GLB Assemblies).

Exports SEVEN 80-140+ part 1984 Soviet hard-surface CAD .glb assemblies
under res://assets/models/shared/:
  1. soviet_workbench_verstak.glb   (floor-standing, front +Z, 2.44m W x 0.86m D, benchtop Y=0.904m)
  2. soviet_tool_pegboard_shchit.glb (wall-mounted, back flush Z=0.0, front +Z, 2.26m W x 1.00m H)
  3. soviet_pk6_fuse_rack.glb       (floor-standing, front +Z, 2.22m W x 0.68m D x 2.06m H)
  4. soviet_pk6_fuse_standard.glb   (centered at (0,0,0), vertical along Godot Y, r=0.028m)
  5. soviet_pk6_fuse_k500.glb       (centered at (0,0,0), vertical along Godot Y, r=0.048m)
  6. soviet_burnt_fuse_scrap_bin.glb (floor-standing, front +Z, 0.48m W x 0.48m D x 0.68m H)
  7. soviet_fuse_disposal_chute.glb (wall+floor chute, back Z=0.0, base Y=0.0, articulated ChuteFlapPivot)

Coordinate Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  - Floor-standing assets: Blender Z = 0.0 -> Godot Y = 0.0 (all geometry Z >= 0.0), front = -Y (Godot +Z).
  - Wall-mounted assets:   Blender Y = 0.0 -> Godot Z = 0.0 (all geometry Y <= 0.0, front -Y -> Godot +Z).
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix, Quaternion

OUT_DIR = os.path.abspath(os.path.dirname(__file__))


class CADBuilder:
    def __init__(self, root_name):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats = {}
        self.sub_pivots = []

    def make_pivot(self, name, bl_loc, parent=None):
        piv = bpy.data.objects.new(name, None)
        self.col.objects.link(piv)
        piv.location = Vector(bl_loc)
        piv.parent = parent if parent else self.root
        self.sub_pivots.append(piv)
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

    def finalize_obj(self, obj, mat, bevel_width=0.0020, segments=2, preserve_uv=False):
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

    def add_box(self, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0020, segments=2):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=segments)

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=36, parent=None, bevel=0.0012):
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

    def add_cone(self, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=36, parent=None, bevel=0.0010):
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
        return self.add_cyl(name, radius, height, loc, mat, rot=rot, verts=6, parent=parent, bevel=0.0005)

    def add_lathe_profile(self, name, profile_rz, loc, mat, rot=(0.0, 0.0, 0.0), segs=36, cap_bottom=True, cap_top=True, closed_profile=False, parent=None):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for r, z in profile_rz:
            rr = max(r, 0.0003)
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                ring.append(bm.verts.new(Vector((math.cos(a) * rr, math.sin(a) * rr, z))))
            rings.append(ring)
        n_rings = len(rings)
        ring_iters = n_rings if closed_profile else n_rings - 1
        for ri in range(ring_iters):
            nri = (ri + 1) % n_rings
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((rings[ri][si], rings[ri][ns], rings[nri][ns], rings[nri][si]))
        if not closed_profile:
            if cap_bottom:
                bm.faces.new(list(reversed(rings[0])))
            if cap_top:
                bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_tube_ring(self, name, r_outer, r_inner, depth, loc, mat, rot=(0.0, 0.0, 0.0), segs=36, parent=None, bevel=0.0007):
        hz = depth * 0.5
        profile = [
            (r_inner, -hz),
            (r_outer, -hz),
            (r_outer, hz),
            (r_inner, hz),
        ]
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for r, z in profile:
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                ring.append(bm.verts.new(Vector((math.cos(a) * r, math.sin(a) * r, z))))
            rings.append(ring)
        n_prof = len(rings)
        for ri in range(n_prof):
            nri = (ri + 1) % n_prof
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((rings[ri][si], rings[ri][ns], rings[nri][ns], rings[nri][si]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_swept_tube(self, name, pts, radii, mat, sides=16, closed=False, parent=None, scale_xy=(1.0, 1.0)):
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
                offset = (n_vec * (math.cos(ang) * scale_xy[0]) + b_vec * (math.sin(ang) * scale_xy[1])) * rad
                ring.append(bm.verts.new(p_vec + offset))
            rings.append(ring)
        seg_cnt = n if closed else n - 1
        for i in range(seg_cnt):
            ni = (i + 1) % n
            for si in range(sides):
                ns = (si + 1) % sides
                bm.faces.new((rings[i][si], rings[ni][si], rings[ni][ns], rings[i][ns]))
        if not closed:
            bm.faces.new(list(reversed(rings[0])))
            bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def _collect_meshes_by_group(self, parent_obj):
        """Return dict mapping group_parent -> list of mesh objects. Preserves sub_pivots."""
        groups = {}
        for ch in parent_obj.children:
            if ch in self.sub_pivots:
                sub_list = []
                self._collect_recursive(ch, sub_list)
                groups[ch] = sub_list
            else:
                groups.setdefault(parent_obj, [])
                if ch.type == "MESH":
                    groups[parent_obj].append(ch)
                self._collect_recursive(ch, groups[parent_obj])
        return groups

    def _collect_recursive(self, node, out):
        for ch in node.children:
            if ch.type == "MESH":
                out.append(ch)
            self._collect_recursive(ch, out)

    def _join_objects(self, objs, target_name, target_parent):
        if not objs:
            return None
        bpy.context.view_layer.update()
        inv_parent = target_parent.matrix_world.inverted() if target_parent else Matrix.Identity(4)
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
        joined.parent = target_parent
        joined.matrix_parent_inverse = Matrix.Identity(4)
        joined.location = (0.0, 0.0, 0.0)
        return joined

    def finalize_and_export(self, out_path, prefix, cube_size=0.35):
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
        groups = self._collect_meshes_by_group(self.root)
        for group_parent, objs in groups.items():
            by_mat = {}
            for obj in objs:
                mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
                by_mat.setdefault(mname, []).append(obj)
            grp_tag = f"{prefix}_{group_parent.name}" if group_parent != self.root else prefix
            for mname, mobjs in by_mat.items():
                self._join_objects(mobjs, f"{grp_tag}_{mname}", group_parent)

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
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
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
    assert part_count >= 80, f"Expected 80+ parts, got {part_count}"
    return {
        "parts": part_count,
        "meshes": len(meshes),
        "verts": total_verts,
        "bb_min": bb_min,
        "bb_max": bb_max,
        "size": size,
        "slots": mat_names,
    }


def g2b(gx, gy, gz):
    """Convert Godot (X, Y, Z) -> Blender (X, -Z, Y) for export_yup=True."""
    return (gx, -gz, gy)


# ==============================================================================
# ASSET 1: SOVIET HEAVY WORKBENCH (ВЕРСТАК) + BENCH VISE + GOOSENECK LAMP
# ==============================================================================
def build_workbench_verstak():
    b = CADBuilder("SovietWorkbenchVerstak")

    M_OLIVE = b.make_mat("olive_enamel", (0.17, 0.24, 0.19, 1.0), 0.28, 0.48)
    M_SLATE = b.make_mat("armor_slate", (0.21, 0.24, 0.25, 1.0), 0.32, 0.50)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.56)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.82, 0.48)
    M_WOOD = b.make_mat("wood_bench", (0.34, 0.23, 0.13, 1.0), 0.02, 0.78)
    M_BRASS = b.make_mat("brass", (0.56, 0.42, 0.18, 1.0), 0.85, 0.38)
    M_COPPER = b.make_mat("copper", (0.72, 0.40, 0.22, 1.0), 0.92, 0.30)
    M_STAINLESS = b.make_mat("stainless", (0.54, 0.57, 0.60, 1.0), 0.90, 0.28)
    M_RED = b.make_mat("alarm_red", (0.48, 0.12, 0.10, 1.0), 0.22, 0.46)
    M_GALV = b.make_mat("galvanized", (0.52, 0.55, 0.57, 1.0), 0.82, 0.38)
    M_BLUEPRINT = b.make_mat("blueprint", (0.16, 0.30, 0.48, 1.0), 0.02, 0.84)
    M_BULB = b.make_mat("lamp_bulb", (1.0, 0.82, 0.52, 1.0), 0.0, 0.20, emission=(1.0, 0.76, 0.42, 1.0), emission_strength=1.4)

    # 1. Heavy 6-Leg Welded Angle-Iron Frame, Foot Plates & Anchor Bolts (Godot +Z is front)
    for lx in (-1.14, 0.0, 1.14):
        for gz in (-0.36, 0.36):
            # L-channel leg composed of two perpendicular angle flanges
            b.add_box(f"LegA_{lx}_{gz}", (0.065, 0.016, 0.84), g2b(lx, 0.42, gz + (0.024 if gz > 0 else -0.024)), M_OLIVE, bevel=0.0018)
            b.add_box(f"LegB_{lx}_{gz}", (0.016, 0.065, 0.84), g2b(lx + (0.024 if lx >= 0 else -0.024), 0.42, gz), M_OLIVE, bevel=0.0018)
            b.add_box(f"LegFoot_{lx}_{gz}", (0.115, 0.115, 0.020), g2b(lx, 0.010, gz), M_IRON, bevel=0.0020)
            b.add_hex_bolt(f"FootBoltA_{lx}_{gz}", 0.009, 0.016, g2b(lx - 0.036, 0.024, gz - 0.036), M_DARK, rot=(0.0, 0.0, 0.0))
            b.add_hex_bolt(f"FootBoltB_{lx}_{gz}", 0.009, 0.016, g2b(lx + 0.036, 0.024, gz + 0.036), M_DARK, rot=(0.0, 0.0, 0.0))

    # Side cross-stretchers & gussets
    for lx in (-1.14, 0.0, 1.14):
        b.add_box(f"SideStretcher_{lx}", (0.032, 0.72, 0.044), g2b(lx, 0.21, 0.0), M_DARK)
    for gz in (-0.36, 0.36):
        b.add_box(f"LongStretcherBot_{gz}", (2.30, 0.030, 0.042), g2b(0.0, 0.21, gz), M_DARK)

    # Flanged lower steel storage shelf deck + lipped front/rear aprons
    b.add_box("LowerDeck", (2.32, 0.72, 0.030), g2b(0.0, 0.228, 0.0), M_SLATE)
    b.add_box("LowerDeckLipF", (2.34, 0.022, 0.048), g2b(0.0, 0.242, 0.36), M_IRON)
    b.add_box("FrontApron", (2.34, 0.028, 0.14), g2b(0.0, 0.75, 0.37), M_OLIVE)
    b.add_box("RearApron", (2.34, 0.026, 0.18), g2b(0.0, 0.76, -0.38), M_OLIVE)

    # 2. 3-Drawer Under-Bench Steel Tool Cabinet (local +X so after 180° yaw it sits on left -X)
    b.add_box("DrawerHousing", (0.96, 0.68, 0.44), g2b(0.62, 0.62, -0.02), M_SLATE, bevel=0.0025)
    for di in range(3):
        gy = 0.48 + di * 0.14
        b.add_box(f"DrawerFace_{di}", (0.88, 0.026, 0.118), g2b(0.62, gy, 0.33), M_OLIVE, bevel=0.0022)
        b.add_box(f"DrawerBezel_{di}", (0.84, 0.008, 0.098), g2b(0.62, gy, 0.344), M_SLATE, bevel=0.0010)
        b.add_box(f"DrawerPull_{di}", (0.17, 0.034, 0.020), g2b(0.62, gy, 0.362), M_BRASS, bevel=0.0018)
        b.add_box(f"DrawerTagFrame_{di}", (0.09, 0.012, 0.036), g2b(0.88, gy, 0.352), M_DARK, bevel=0.0010)
        b.add_cyl(f"DrawerLock_{di}", 0.012, 0.018, g2b(0.36, gy, 0.354), M_STAINLESS, rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # 3. 6-Plank Butcher-Block Timber Benchtop + Bolted Angle-Iron Edge Frame
    plank_d = 0.85 / 6.0
    for pi in range(6):
        gz_p = -0.425 + (pi + 0.5) * plank_d
        b.add_box(f"BenchPlank_{pi}", (2.43, plank_d - 0.003, 0.064), g2b(0.0, 0.872, gz_p), M_WOOD, bevel=0.0025)
    b.add_box("BenchEdgeTrimF", (2.46, 0.024, 0.072), g2b(0.0, 0.872, 0.44), M_DARK)
    b.add_box("BenchEdgeTrimL", (0.024, 0.88, 0.072), g2b(-1.23, 0.872, 0.0), M_DARK)
    b.add_box("BenchEdgeTrimR", (0.024, 0.88, 0.072), g2b(1.23, 0.872, 0.0), M_DARK)
    b.add_box("BenchBackLip", (2.46, 0.028, 0.135), g2b(0.0, 0.94, -0.43), M_DARK)
    for bx in (-1.05, -0.52, 0.0, 0.52, 1.05):
        b.add_hex_bolt(f"EdgeBoltF_{bx}", 0.009, 0.014, g2b(bx, 0.872, 0.455), M_BRASS)
        b.add_hex_bolt(f"LipBoltB_{bx}", 0.008, 0.014, g2b(bx, 0.96, -0.412), M_BRASS)

    # 4. Cast-Iron Bench Vise (ТИСКИ) bolted to front-left (local X=-0.92, Z=+0.30 -> +0.92,-0.30 after 180°)
    vx, vy, vz = -0.92, 0.904, 0.30
    b.add_lathe_profile(
        "ViseSwivelBase",
        [(0.092, 0.0), (0.092, 0.016), (0.082, 0.022), (0.076, 0.036), (0.0, 0.036)],
        g2b(vx, vy, vz),
        M_IRON,
        segs=36,
    )
    for va in (-135.0, -45.0, 45.0, 135.0):
        ar = math.radians(va)
        b.add_box(f"ViseLug_{va}", (0.028, 0.028, 0.016), g2b(vx + math.cos(ar) * 0.088, vy + 0.008, vz + math.sin(ar) * 0.088), M_IRON)
        b.add_hex_bolt(f"ViseBolt_{va}", 0.008, 0.014, g2b(vx + math.cos(ar) * 0.088, vy + 0.020, vz + math.sin(ar) * 0.088), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_box("ViseBody", (0.115, 0.24, 0.115), g2b(vx, vy + 0.092, vz - 0.02), M_OLIVE, bevel=0.0040)
    b.add_box("ViseAnvilHorn", (0.095, 0.085, 0.040), g2b(vx, vy + 0.145, vz - 0.11), M_IRON, bevel=0.0030)
    b.add_box("ViseSlideBar", (0.068, 0.24, 0.056), g2b(vx, vy + 0.096, vz + 0.05), M_DARK, bevel=0.0020)
    b.add_box("ViseFixedJaw", (0.132, 0.054, 0.085), g2b(vx, vy + 0.165, vz - 0.06), M_IRON, bevel=0.0030)
    b.add_box("ViseSlidingJaw", (0.132, 0.054, 0.085), g2b(vx, vy + 0.165, vz + 0.04), M_IRON, bevel=0.0030)
    b.add_box("ViseJawPlateA", (0.128, 0.014, 0.038), g2b(vx, vy + 0.184, vz - 0.028), M_STAINLESS, bevel=0.0010)
    b.add_box("ViseJawPlateB", (0.128, 0.014, 0.038), g2b(vx, vy + 0.184, vz + 0.008), M_STAINLESS, bevel=0.0010)
    b.add_cyl("ViseLeadscrew", 0.016, 0.24, g2b(vx, vy + 0.094, vz + 0.10), M_STAINLESS, rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("ViseSpindleCollar", 0.026, 0.036, g2b(vx, vy + 0.094, vz + 0.195), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("ViseHandleBar", 0.009, 0.26, g2b(vx, vy + 0.094, vz + 0.198), M_BRASS, rot=(0.0, math.radians(62.0), 0.0), verts=18)
    for sgn in (-1.0, 1.0):
        b.add_sphere(f"ViseHandleCap_{sgn}", 0.015, g2b(vx + sgn * 0.114, vy + 0.094 + sgn * 0.061, vz + 0.198), M_BRASS, segs=16, rings=10)

    # 5. Articulated Gooseneck Tungsten Desk Lamp (local X=+0.96, Z=-0.28 -> -0.96, +0.28 after 180°)
    lx, ly, lz = 0.96, 0.904, -0.28
    b.add_lathe_profile("LampClampBase", [(0.072, 0.0), (0.072, 0.020), (0.056, 0.026), (0.048, 0.046), (0.0, 0.046)], g2b(lx, ly, lz), M_IRON, segs=32)
    b.add_cyl("LampStemCollar", 0.022, 0.052, g2b(lx, ly + 0.062, lz), M_BRASS, verts=20)
    arm_pts = [
        g2b(lx, ly + 0.08, lz),
        g2b(lx - 0.02, ly + 0.24, lz + 0.01),
        g2b(lx - 0.03, ly + 0.39, lz + 0.02),
        g2b(lx - 0.11, ly + 0.52, lz + 0.12),
        g2b(lx - 0.20, ly + 0.58, lz + 0.23),
    ]
    b.add_swept_tube("LampGooseneckArm", arm_pts, 0.013, M_DARK, sides=16)
    b.add_sphere("LampElbowKnob", 0.022, g2b(lx - 0.03, ly + 0.39, lz + 0.02), M_BRASS, segs=18, rings=12)
    b.add_cyl("LampWingnut", 0.028, 0.008, g2b(lx - 0.03, ly + 0.39, lz + 0.05), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    # Lathed flared Soviet enamel shade aimed down/forward
    shade_prof = [
        (0.024, 0.095),
        (0.032, 0.075),
        (0.056, 0.042),
        (0.118, -0.045),
        (0.126, -0.056),
        (0.112, -0.056),
        (0.050, 0.036),
        (0.022, 0.072),
    ]
    b.add_lathe_profile("LampReflectorShade", shade_prof, g2b(lx - 0.21, ly + 0.55, lz + 0.23), M_OLIVE, rot=(math.radians(-26.0), math.radians(-18.0), 0.0), segs=36, cap_bottom=False, cap_top=True)
    b.add_sphere("LampTungstenBulb", 0.040, g2b(lx - 0.20, ly + 0.515, lz + 0.24), M_BULB, segs=20, rings=14)

    # 6. Benchtop & Lower-Shelf Props: Blueprints, Copper Pump Oil Can, Galvanized Tray, 2 Hinged Toolboxes
    b.add_box("BlueprintFlat", (0.68, 0.48, 0.004), g2b(0.20, 0.907, 0.02), M_BLUEPRINT, rot=(0.0, 0.0, math.radians(-6.0)), bevel=0.0008)
    b.add_cyl("BlueprintRoll", 0.026, 0.48, g2b(0.56, 0.930, -0.02), M_BLUEPRINT, rot=(math.pi * 0.5, 0.0, math.radians(-12.0)), verts=24)
    b.add_cyl("BlueprintBandA", 0.0275, 0.018, g2b(0.54, 0.930, 0.10), M_RED, rot=(math.pi * 0.5, 0.0, math.radians(-12.0)), verts=24)
    for bwx in (-0.11, 0.51):
        b.add_cyl(f"BlueprintWeight_{bwx}", 0.020, 0.016, g2b(bwx, 0.916, -0.18), M_BRASS, verts=18)

    # Copper Pump Oil Can (Маслёнка)
    ox, oz = -0.42, 0.06
    b.add_lathe_profile("OilCanBody", [(0.0, 0.0), (0.056, 0.0), (0.058, 0.012), (0.052, 0.088), (0.024, 0.122), (0.018, 0.132), (0.0, 0.132)], g2b(ox, 0.904, oz), M_COPPER, segs=32)
    b.add_swept_tube("OilCanSpout", [g2b(ox, 1.032, oz), g2b(ox - 0.04, 1.08, oz + 0.03), g2b(ox - 0.11, 1.12, oz + 0.06)], [0.006, 0.005, 0.003], M_BRASS, sides=12)
    b.add_swept_tube("OilCanHandle", [g2b(ox + 0.045, 0.98, oz), g2b(ox + 0.088, 0.97, oz), g2b(ox + 0.088, 0.92, oz), g2b(ox + 0.048, 0.92, oz)], 0.005, M_BRASS, sides=10)

    # Lipped galvanized parts tray + hex nuts
    b.add_box("PartsTrayBase", (0.28, 0.20, 0.010), g2b(-0.38, 0.909, -0.22), M_GALV)
    b.add_box("PartsTrayRimN", (0.28, 0.012, 0.042), g2b(-0.38, 0.925, -0.314), M_GALV)
    b.add_box("PartsTrayRimS", (0.28, 0.012, 0.042), g2b(-0.38, 0.925, -0.126), M_GALV)
    b.add_box("PartsTrayRimW", (0.012, 0.18, 0.042), g2b(-0.514, 0.925, -0.22), M_GALV)
    b.add_box("PartsTrayRimE", (0.012, 0.18, 0.042), g2b(-0.246, 0.925, -0.22), M_GALV)
    for ni in range(4):
        b.add_hex_bolt(f"TrayNut_{ni}", 0.012, 0.010, g2b(-0.44 + ni * 0.036, 0.919, -0.22 + (ni % 2) * 0.03), M_BRASS, rot=(0.0, 0.0, 0.0))

    # 2 Riveted Steel Toolboxes on lower deck
    for tid, tx, tsz, tmat in [("A", -0.45, (0.56, 0.30, 0.22), M_OLIVE), ("B", 0.58, (0.48, 0.28, 0.18), M_RED)]:
        gy_b = 0.243 + tsz[2] * 0.5
        b.add_box(f"ToolboxBody_{tid}", (tsz[0], tsz[1], tsz[2] * 0.72), g2b(tx, gy_b - tsz[2] * 0.14, -0.02), tmat, bevel=0.0025)
        b.add_box(f"ToolboxLid_{tid}", (tsz[0] + 0.012, tsz[1] + 0.012, tsz[2] * 0.28), g2b(tx, gy_b + tsz[2] * 0.36, -0.02), tmat, bevel=0.0025)
        b.add_box(f"ToolboxClaspL_{tid}", (0.034, 0.014, 0.048), g2b(tx - tsz[0] * 0.28, gy_b + tsz[2] * 0.22, -0.02 + tsz[1] * 0.5 + 0.008), M_STAINLESS)
        b.add_box(f"ToolboxClaspR_{tid}", (0.034, 0.014, 0.048), g2b(tx + tsz[0] * 0.28, gy_b + tsz[2] * 0.22, -0.02 + tsz[1] * 0.5 + 0.008), M_STAINLESS)
        b.add_swept_tube(f"ToolboxHandle_{tid}", [g2b(tx - 0.09, gy_b + tsz[2] * 0.50, -0.02), g2b(tx - 0.09, gy_b + tsz[2] * 0.50 + 0.045, -0.02), g2b(tx + 0.09, gy_b + tsz[2] * 0.50 + 0.045, -0.02), g2b(tx + 0.09, gy_b + tsz[2] * 0.50, -0.02)], 0.006, M_DARK, sides=10)

    out_path = os.path.join(OUT_DIR, "soviet_workbench_verstak.glb")
    return b.finalize_and_export(out_path, "Workbench", cube_size=0.45)


# ==============================================================================
# ASSET 2: SOVIET PERFORATED TOOL PEGBOARD (ИНСТРУМЕНТАЛЬНЫЙ ЩИТ)
# ==============================================================================
def build_tool_pegboard_shchit():
    b = CADBuilder("SovietToolPegboardShchit")

    M_DARK = b.make_mat("dark_steel", (0.12, 0.14, 0.16, 1.0), 0.80, 0.50)
    M_PEG = b.make_mat("pegboard_backing", (0.18, 0.21, 0.20, 1.0), 0.55, 0.58)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.56)
    M_STAINLESS = b.make_mat("stainless", (0.56, 0.59, 0.62, 1.0), 0.90, 0.26)
    M_RED = b.make_mat("alarm_red", (0.48, 0.12, 0.10, 1.0), 0.24, 0.46)
    M_WOOD = b.make_mat("wood_bench", (0.36, 0.24, 0.14, 1.0), 0.02, 0.76)
    M_BAKELITE = b.make_mat("bakelite", (0.08, 0.08, 0.08, 1.0), 0.05, 0.34)
    M_BRASS = b.make_mat("brass", (0.56, 0.42, 0.18, 1.0), 0.85, 0.38)

    # Back flush at Godot Z = 0.0 (Blender Y = 0.0), protrudes into Godot +Z (Blender -Y)
    b.add_box("PegBackingPanel", (2.16, 0.016, 0.90), g2b(0.0, 0.0, 0.016), M_PEG)
    # Welded perimeter frame (2.26m x 1.00m)
    b.add_box("FrameTop", (2.26, 0.036, 0.052), g2b(0.0, 0.474, 0.018), M_DARK)
    b.add_box("FrameBot", (2.26, 0.036, 0.052), g2b(0.0, -0.474, 0.018), M_DARK)
    b.add_box("FrameL", (0.052, 0.036, 0.90), g2b(-1.104, 0.0, 0.018), M_DARK)
    b.add_box("FrameR", (0.052, 0.036, 0.90), g2b(1.104, 0.0, 0.018), M_DARK)
    for cx in (-1.08, 1.08):
        for cy in (-0.45, 0.45):
            b.add_box(f"CornerGusset_{cx}_{cy}", (0.095, 0.014, 0.095), g2b(cx, cy, 0.036), M_IRON)
            b.add_hex_bolt(f"WallAnchor_{cx}_{cy}", 0.010, 0.014, g2b(cx, cy, 0.046), M_BRASS)

    # 3 horizontal slotted tool rails + recessed pegboard dimple strips
    for ry in (-0.28, 0.02, 0.32):
        b.add_box(f"ToolRail_{ry}", (2.10, 0.014, 0.024), g2b(0.0, ry, 0.028), M_IRON)
    for px_i in range(17):
        px = -0.96 + px_i * 0.12
        b.add_cyl(f"PegStudT_{px_i}", 0.005, 0.024, g2b(px, 0.32, 0.036), M_STAINLESS, rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"PegStudM_{px_i}", 0.005, 0.024, g2b(px, 0.02, 0.036), M_STAINLESS, rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # Tool 1: Stillson Pipe Wrench (Газовый ключ) at X = -0.82
    pwx = -0.82
    b.add_box("PipeWrenchHandle", (0.044, 0.020, 0.52), g2b(pwx, -0.04, 0.050), M_RED, bevel=0.0030)
    b.add_box("PipeWrenchWeb", (0.020, 0.026, 0.38), g2b(pwx, -0.06, 0.050), M_IRON, bevel=0.0015)
    b.add_box("PipeWrenchCollar", (0.088, 0.036, 0.095), g2b(pwx + 0.012, 0.22, 0.050), M_IRON, bevel=0.0025)
    b.add_box("PipeWrenchFixedJaw", (0.092, 0.028, 0.054), g2b(pwx + 0.024, 0.29, 0.050), M_STAINLESS, bevel=0.0020)
    b.add_box("PipeWrenchHookJaw", (0.088, 0.028, 0.046), g2b(pwx + 0.032, 0.355, 0.050), M_STAINLESS, bevel=0.0020)
    b.add_cyl("PipeWrenchThumbwheel", 0.022, 0.032, g2b(pwx + 0.024, 0.21, 0.050), M_BRASS, verts=16)

    # Tool 2: 3 Graduated Open-End Spanners (real C-jaws + recessed shank ribs)
    for si in range(3):
        sx = -0.50 + si * 0.17
        slen = 0.42 - si * 0.055
        jw = 0.038 - si * 0.004
        b.add_box(f"SpannerShank_{si}", (0.026, 0.012, slen), g2b(sx, 0.04, 0.046), M_STAINLESS, bevel=0.0020)
        b.add_box(f"SpannerRib_{si}", (0.010, 0.016, slen * 0.78), g2b(sx, 0.04, 0.046), M_IRON, bevel=0.0010)
        for end_s in (-1.0, 1.0):
            hy = 0.04 + end_s * (slen * 0.5 + 0.010)
            b.add_box(f"SpannerNeck_{si}_{end_s}", (jw * 1.45, 0.014, jw * 0.85), g2b(sx, hy - end_s * jw * 0.25, 0.046), M_STAINLESS, bevel=0.0020)
            b.add_box(f"SpannerProngL_{si}_{end_s}", (jw * 0.48, 0.014, jw * 0.88), g2b(sx - jw * 0.52, hy + end_s * jw * 0.36, 0.046), M_STAINLESS, bevel=0.0018)
            b.add_box(f"SpannerProngR_{si}_{end_s}", (jw * 0.48, 0.014, jw * 0.88), g2b(sx + jw * 0.52, hy + end_s * jw * 0.36, 0.046), M_STAINLESS, bevel=0.0018)

    # Tool 3: Ball-Peen Machinist Hammer at X = 0.06
    hx = 0.06
    b.add_lathe_profile("HammerAshHandle", [(0.018, 0.0), (0.020, 0.08), (0.014, 0.22), (0.016, 0.38), (0.016, 0.42)], g2b(hx, -0.22, 0.052), M_WOOD, segs=20)
    b.add_box("HammerHeadBlock", (0.072, 0.044, 0.048), g2b(hx, 0.19, 0.052), M_IRON, bevel=0.0030)
    b.add_cyl("HammerStrikeFace", 0.022, 0.040, g2b(hx - 0.046, 0.19, 0.052), M_STAINLESS, rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    b.add_sphere("HammerBallPeen", 0.020, g2b(hx + 0.048, 0.19, 0.052), M_STAINLESS, segs=18, rings=12)

    # Tool 4: 2 Fluted Bakelite Screwdrivers
    for sdi in range(2):
        sdx = 0.28 + sdi * 0.13
        b.add_lathe_profile(f"ScrewdriverGrip_{sdi}", [(0.015, 0.0), (0.019, 0.03), (0.016, 0.08), (0.019, 0.12), (0.012, 0.135)], g2b(sdx, 0.14, 0.048), M_BAKELITE, segs=16)
        b.add_cyl(f"ScrewdriverFerrule_{sdi}", 0.013, 0.018, g2b(sdx, 0.135, 0.048), M_BRASS, verts=16)
        b.add_cyl(f"ScrewdriverShaft_{sdi}", 0.0045, 0.24 - sdi * 0.04, g2b(sdx, 0.015 + sdi * 0.02, 0.048), M_STAINLESS, verts=12)
        b.add_box(f"ScrewdriverTip_{sdi}", (0.012, 0.004, 0.018), g2b(sdx, -0.105 + sdi * 0.04, 0.048), M_STAINLESS)

    # Tool 5: Steel Hacksaw Frame (Ножовка) at X = 0.60
    hsx = 0.60
    b.add_swept_tube("HacksawFrameBow", [g2b(hsx - 0.05, 0.28, 0.048), g2b(hsx - 0.05, 0.34, 0.048), g2b(hsx + 0.08, 0.34, 0.048), g2b(hsx + 0.08, -0.18, 0.048), g2b(hsx - 0.05, -0.18, 0.048)], 0.008, M_RED, sides=12)
    b.add_box("HacksawBlade", (0.016, 0.003, 0.44), g2b(hsx - 0.045, 0.05, 0.048), M_STAINLESS, bevel=0.0004)
    b.add_cyl("HacksawGrip", 0.018, 0.13, g2b(hsx - 0.05, 0.24, 0.048), M_WOOD, verts=16)

    # Tool 6: Swept Gooseneck Wrecking Crowbar (Лом-гвоздодёр) at X = 0.86
    cbx = 0.86
    b.add_swept_tube("CrowbarBody", [g2b(cbx + 0.02, -0.30, 0.050), g2b(cbx + 0.02, 0.22, 0.050), g2b(cbx - 0.02, 0.32, 0.050), g2b(cbx - 0.08, 0.30, 0.050)], 0.013, M_RED, sides=12)
    b.add_box("CrowbarClawTip", (0.046, 0.014, 0.058), g2b(cbx - 0.095, 0.275, 0.050), M_STAINLESS, rot=(0.0, math.radians(-35.0), 0.0))
    b.add_box("CrowbarChiselTip", (0.032, 0.010, 0.046), g2b(cbx + 0.02, -0.32, 0.050), M_STAINLESS)

    out_path = os.path.join(OUT_DIR, "soviet_tool_pegboard_shchit.glb")
    return b.finalize_and_export(out_path, "ToolPegboard", cube_size=0.40)


# ==============================================================================
# ASSET 3: ПК-6 6KV PORCELAIN FUSE STORAGE RACK (EXACT RAYCAST TRAY COORDS)
# ==============================================================================
def build_pk6_fuse_rack():
    b = CADBuilder("SovietPK6FuseRack")

    M_OLIVE = b.make_mat("olive_enamel", (0.17, 0.24, 0.19, 1.0), 0.28, 0.48)
    M_SLATE = b.make_mat("armor_slate", (0.21, 0.24, 0.25, 1.0), 0.32, 0.50)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.82, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.56)
    M_YELLOW = b.make_mat("hazard_yellow", (0.62, 0.44, 0.09, 1.0), 0.18, 0.56)
    M_WOOD = b.make_mat("wood_bench", (0.34, 0.23, 0.13, 1.0), 0.02, 0.78)
    M_BRASS = b.make_mat("brass", (0.56, 0.42, 0.18, 1.0), 0.85, 0.38)
    M_STAINLESS = b.make_mat("stainless", (0.54, 0.57, 0.60, 1.0), 0.90, 0.28)

    # 4 Angle-Iron Corner Uprights + Bolted Feet + Side Cross-Braces
    for rx in (-1.06, 1.06):
        for gz in (-0.28, 0.28):
            b.add_box(f"PostA_{rx}_{gz}", (0.060, 0.016, 2.04), g2b(rx, 1.02, gz + (0.022 if gz > 0 else -0.022)), M_OLIVE)
            b.add_box(f"PostB_{rx}_{gz}", (0.016, 0.060, 2.04), g2b(rx + (0.022 if rx > 0 else -0.022), 1.02, gz), M_OLIVE)
            b.add_box(f"Foot_{rx}_{gz}", (0.11, 0.11, 0.020), g2b(rx, 0.010, gz), M_IRON)
            b.add_hex_bolt(f"FootBolt_{rx}_{gz}", 0.009, 0.014, g2b(rx, 0.024, gz + (0.036 if gz > 0 else -0.036)), M_BRASS, rot=(0.0, 0.0, 0.0))
        b.add_box(f"SideBraceLow_{rx}", (0.032, 0.54, 0.042), g2b(rx, 0.85, 0.0), M_DARK)
        b.add_box(f"SideBraceTop_{rx}", (0.032, 0.54, 0.042), g2b(rx, 1.88, 0.0), M_DARK)

    # Rear sheet-steel louvered panel + stiffener ribs
    b.add_box("RackRearPanel", (2.12, 0.022, 1.42), g2b(0.0, 1.24, -0.27), M_SLATE)
    for lvy in (0.65, 1.24, 1.72):
        b.add_box(f"RearStiffener_{lvy}", (2.10, 0.018, 0.038), g2b(0.0, lvy, -0.286), M_DARK)

    # Top cantilevered canopy + hazard trim + header beam (Y = 1.92)
    b.add_box("RackTopCanopy", (2.22, 0.68, 0.044), g2b(0.0, 2.06, 0.03), M_OLIVE)
    b.add_box("RackTopHazardTrim", (2.22, 0.026, 0.056), g2b(0.0, 2.04, 0.36), M_YELLOW)
    b.add_box("FuseRackHeaderBeam", (2.12, 0.045, 0.25), g2b(0.0, 1.92, 0.295), M_OLIVE)
    for bx in (-1.04, -0.52, 0.0, 0.52, 1.04):
        b.add_hex_bolt(f"CanopyBolt_{bx}", 0.009, 0.014, g2b(bx, 2.04, 0.376), M_BRASS)

    # Lower steel deck + 2 iron-strapped wooden spare crates
    b.add_box("LowerShelf", (2.12, 0.58, 0.036), g2b(0.0, 0.34, 0.0), M_DARK)
    for cid, cx, ch in [("A", -0.56, 0.28), ("B", 0.52, 0.24)]:
        gy_c = 0.358 + ch * 0.5
        b.add_box(f"CrateBox_{cid}", (0.76, 0.44, ch), g2b(cx, gy_c, 0.0), M_WOOD, bevel=0.0025)
        b.add_box(f"CrateLid_{cid}", (0.78, 0.46, 0.026), g2b(cx, gy_c + ch * 0.5, 0.0), M_WOOD, bevel=0.0020)
        for sx in (-0.28, 0.28):
            b.add_box(f"CrateStrap_{cid}_{sx}", (0.028, 0.47, ch + 0.028), g2b(cx + sx, gy_c, 0.0), M_IRON)

    # EXACT MATCH TO SparePartsWorkshop3D INTERACTIVE TRAY GEOMETRY:
    # Top tray at Godot Y=1.44, Z=0.02, tilted +24° around X: 4 standard slots at fx in [-0.72, -0.24, 0.24, 0.72]
    # Bot tray at Godot Y=1.00, Z=0.02, tilted +24° around X: 3 big slots at fx in [-0.60, 0.00, 0.60]
    tilt_rad = math.radians(24.0)
    tray_specs = [
        (1.44, False, [-0.72, -0.24, 0.24, 0.72]),
        (1.00, True, [-0.60, 0.00, 0.60]),
    ]
    for ty, is_big, x_list in tray_specs:
        piv = b.make_pivot(f"TrayPiv_{int(ty * 100)}", g2b(0.0, ty, 0.02))
        piv.rotation_euler = Euler((tilt_rad, 0.0, 0.0), "XYZ")
        b.add_box(f"TrayPlate_{ty}", (2.08, 0.46, 0.032), (0.0, 0.0, 0.0), M_DARK, parent=piv)
        b.add_box(f"TrayWoodCradle_{ty}", (2.02, 0.40, 0.024), (0.0, 0.0, 0.026), M_WOOD, parent=piv)
        b.add_box(f"TrayFrontLip_{ty}", (2.08, 0.024, 0.065), g2b(0.0, 0.045, 0.22), M_OLIVE, parent=piv)
        for rx in (-1.02, 1.02):
            b.add_box(f"TraySideGusset_{ty}_{rx}", (0.020, 0.44, 0.072), g2b(rx, 0.035, 0.0), M_IRON, parent=piv)
        clip_w = 0.088 if is_big else 0.060
        clip_h = 0.052 if is_big else 0.042
        for fi, fx in enumerate(x_list):
            for gz_c in (-0.15, 0.15):
                # Brass U-clip base + twin spring fingers cradling the cartridge ferrules
                b.add_box(f"ClipBase_{ty}_{fi}_{gz_c}", (clip_w, 0.030, 0.014), g2b(fx, 0.042, gz_c), M_BRASS, parent=piv, bevel=0.0010)
                for sx in (-1.0, 1.0):
                    b.add_box(f"ClipJaw_{ty}_{fi}_{gz_c}_{sx}", (0.010, 0.028, clip_h), g2b(fx + sx * (clip_w * 0.46), 0.068, gz_c), M_BRASS, parent=piv, bevel=0.0010)
                b.add_hex_bolt(f"ClipRivet_{ty}_{fi}_{gz_c}", 0.006, 0.008, g2b(fx, 0.050, gz_c), M_STAINLESS, rot=(0.0, 0.0, 0.0), parent=piv)

    out_path = os.path.join(OUT_DIR, "soviet_pk6_fuse_rack.glb")
    return b.finalize_and_export(out_path, "PK6FuseRack", cube_size=0.40)


# ==============================================================================
# ASSET 4 & 5: ПК-6 6KV PORCELAIN HV FUSES (STANDARD 40A & BIG K-500 250A)
# ==============================================================================
def build_pk6_fuse(is_big):
    name = "SovietPK6FuseK500" if is_big else "SovietPK6FuseStandard"
    b = CADBuilder(name)

    M_PORC = b.make_mat("porcelain_body", (0.93, 0.91, 0.87, 1.0), 0.04, 0.16)
    M_BRASS = b.make_mat("brass_ferrule", (0.61, 0.47, 0.20, 1.0), 0.86, 0.34)
    M_COPPER = b.make_mat("copper_blade", (0.72, 0.42, 0.23, 1.0), 0.92, 0.28)
    M_RED = b.make_mat("band_red", (0.56, 0.12, 0.09, 1.0), 0.15, 0.42)
    M_ACCENT = b.make_mat("band_accent", (0.72, 0.51, 0.10, 1.0) if is_big else (0.08, 0.08, 0.08, 1.0), 0.12, 0.44)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.54)

    r = 0.048 if is_big else 0.028
    barrel_len = 0.28 if is_big else 0.24
    cap_h = 0.056 if is_big else 0.042
    hb = barrel_len * 0.5
    segs = 40 if is_big else 36

    # Lathed sculpted porcelain body with chamfered shoulders & 5 (big) or 3 (std) cooling sheds
    rib_zs = [-0.088, -0.044, 0.0, 0.044, 0.088] if is_big else [-0.064, 0.0, 0.064]
    rib_ext = 0.0075 if is_big else 0.0055
    prof = [(0.0, -hb), (r * 0.94, -hb), (r, -hb + 0.006)]
    for rz in rib_zs:
        hw = 0.011 if is_big else 0.009
        prof.extend([
            (r, rz - hw),
            (r + rib_ext, rz - hw * 0.45),
            (r + rib_ext, rz + hw * 0.45),
            (r, rz + hw),
        ])
    prof.extend([(r, hb - 0.006), (r * 0.94, hb), (0.0, hb)])
    b.add_lathe_profile("PorcelainInsulator", prof, (0.0, 0.0, 0.0), M_PORC, segs=segs)

    # Raised voltage & amperage rating bands
    b.add_tube_ring("VoltageBandRed", r + 0.0022, r - 0.0005, 0.022 if is_big else 0.016, (0.0, 0.0, barrel_len * 0.39), M_RED, segs=segs)
    b.add_tube_ring("VoltageBandAccent", r + 0.0022, r - 0.0005, 0.022 if is_big else 0.013, (0.0, 0.0, -barrel_len * 0.39), M_ACCENT, segs=segs)

    # Machined brass end ferrules, knurled grip ribs, clamping collars, hex bolts & copper contact knife-blades
    bolt_count = 12 if is_big else 10
    for end_s in (-1.0, 1.0):
        fer_z = end_s * (hb + cap_h * 0.42)
        b.add_cyl(f"BrassFerrule_{end_s}", r + 0.0038, cap_h, (0.0, 0.0, fer_z), M_BRASS, verts=segs, bevel=0.0014)
        b.add_tube_ring(f"FerruleCollar_{end_s}", r + 0.0062, r + 0.0015, 0.010, (0.0, 0.0, end_s * (hb + 0.006)), M_BRASS, segs=segs)
        b.add_tube_ring(f"FerruleOuterLip_{end_s}", r + 0.0055, r + 0.0015, 0.008, (0.0, 0.0, end_s * (hb + cap_h * 0.78)), M_BRASS, segs=segs)
        b.add_cyl(f"EndShoulder_{end_s}", r * 0.72, 0.010, (0.0, 0.0, end_s * (hb + cap_h * 0.92)), M_IRON, verts=24)
        # Perimeter crimping pins / hex clamping bolts + vertical knurl splines around brass ferrule
        for bi in range(bolt_count):
            ang = 2.0 * math.pi * bi / bolt_count
            bx = math.cos(ang) * (r + 0.0035)
            by = math.sin(ang) * (r + 0.0035)
            b.add_hex_bolt(f"FerruleBolt_{end_s}_{bi}", 0.0042 if is_big else 0.0030, 0.008, (bx, by, fer_z), M_IRON, rot=(0.0, math.pi * 0.5, ang))
            b.add_box(f"FerruleKnurl_{end_s}_{bi}", (0.003, 0.003, cap_h * 0.55), (math.cos(ang + 0.15) * (r + 0.0042), math.sin(ang + 0.15) * (r + 0.0042), fer_z), M_BRASS, rot=(0.0, 0.0, ang + 0.15), bevel=0.0004)
        # Copper blade + mounting bolster + twin clamping rivets
        blade_z = end_s * (hb + cap_h + 0.014)
        bw = 0.042 if is_big else 0.026
        bt = 0.010 if is_big else 0.008
        b.add_box(f"CopperBlade_{end_s}", (bw, bt, 0.044), (0.0, 0.0, blade_z), M_COPPER, bevel=0.0012)
        b.add_box(f"BladeBolster_{end_s}", (bw + 0.010, bt + 0.012, 0.014), (0.0, 0.0, blade_z - end_s * 0.018), M_BRASS, bevel=0.0010)
        b.add_cyl(f"BladeBusWasher_{end_s}", 0.008 if is_big else 0.006, bt + 0.004, (0.0, 0.0, blade_z + end_s * 0.006), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        for rx_b in (-bw * 0.28, bw * 0.28):
            b.add_hex_bolt(f"BladeRivet_{end_s}_{rx_b}", 0.0032, bt + 0.004, (rx_b, 0.0, blade_z - end_s * 0.010), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0))

    # Extra mid-rib clamping rings, striker collar & ceramic index markers for 80+ part CAD density
    for end_s in (-1.0, 1.0):
        b.add_tube_ring(f"ShoulderSeal_{end_s}", r + 0.003, r * 0.92, 0.006, (0.0, 0.0, end_s * (hb - 0.004)), M_IRON, segs=segs)
    b.add_cyl("StrikerCollar", 0.016 if is_big else 0.011, 0.014, (0.0, 0.0, hb + cap_h * 0.96), M_BRASS, verts=20)
    b.add_cyl("StrikerTipCap", 0.009 if is_big else 0.0065, 0.008, (0.0, 0.0, hb + cap_h * 1.06), M_RED, verts=16)
    for mi in range(18):
        ang = 2.0 * math.pi * mi / 18.0
        b.add_box(f"BodyKeyLug_{mi}", (0.003, 0.005, 0.016), (math.cos(ang) * (r + 0.001), math.sin(ang) * (r + 0.001), 0.0), M_PORC, rot=(0.0, 0.0, ang), bevel=0.0004)

    fname = "soviet_pk6_fuse_k500.glb" if is_big else "soviet_pk6_fuse_standard.glb"
    out_path = os.path.join(OUT_DIR, fname)
    return b.finalize_and_export(out_path, name, cube_size=0.25)


# ==============================================================================
# ASSET 6: BURNT-FUSE STEEL SCRAP BIN (БРАК • ПК-6)
# ==============================================================================
def build_burnt_fuse_scrap_bin():
    b = CADBuilder("SovietBurntFuseScrapBin")

    M_SLATE = b.make_mat("armor_slate", (0.21, 0.24, 0.25, 1.0), 0.34, 0.50)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.56)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.82, 0.48)
    M_YELLOW = b.make_mat("hazard_yellow", (0.62, 0.44, 0.09, 1.0), 0.18, 0.56)
    M_BRASS = b.make_mat("brass", (0.56, 0.42, 0.18, 1.0), 0.85, 0.38)

    # Raised corner feet + bottom pan + perforated internal floor grate (open top at Y = 0.68)
    for cx in (-0.21, 0.21):
        for gz in (-0.21, 0.21):
            b.add_box(f"BinFoot_{cx}_{gz}", (0.065, 0.065, 0.044), g2b(cx, 0.022, gz), M_IRON)
            b.add_box(f"BinFootPad_{cx}_{gz}", (0.072, 0.072, 0.010), g2b(cx, 0.005, gz), M_DARK)
            b.add_box(f"CornerAngleA_{cx}_{gz}", (0.042, 0.014, 0.62), g2b(cx, 0.35, gz + (0.016 if gz > 0 else -0.016)), M_DARK)
            b.add_box(f"CornerAngleB_{cx}_{gz}", (0.014, 0.042, 0.62), g2b(cx + (0.016 if cx > 0 else -0.016), 0.35, gz), M_DARK)
            for rvy in (0.14, 0.28, 0.42, 0.56, 0.62):
                b.add_hex_bolt(f"CornerRivet_{cx}_{gz}_{rvy}", 0.006, 0.010, g2b(cx, rvy, gz + (0.024 if gz > 0 else -0.024)), M_BRASS)

    b.add_box("BinBottomPan", (0.45, 0.45, 0.030), g2b(0.0, 0.055, 0.0), M_IRON)
    b.add_cyl("BinDrainPlug", 0.022, 0.016, g2b(0.0, 0.036, 0.0), M_BRASS, verts=12)
    for gi in range(6):
        b.add_box(f"InternalGrateBarX_{gi}", (0.38, 0.016, 0.014), g2b(0.0, 0.095, -0.15 + gi * 0.06), M_DARK)
        b.add_box(f"InternalGrateBarZ_{gi}", (0.016, 0.38, 0.010), g2b(-0.15 + gi * 0.06, 0.088, 0.0), M_IRON)

    # 4 Welded steel sheet walls + exterior stiffening ribs + corner gussets + rolled rim
    b.add_box("WallN", (0.46, 0.024, 0.59), g2b(0.0, 0.365, -0.218), M_SLATE)
    b.add_box("WallS", (0.46, 0.024, 0.59), g2b(0.0, 0.365, 0.218), M_SLATE)
    b.add_box("WallW", (0.024, 0.41, 0.59), g2b(-0.218, 0.365, 0.0), M_SLATE)
    b.add_box("WallE", (0.024, 0.41, 0.59), g2b(0.218, 0.365, 0.0), M_SLATE)

    for riy in (0.20, 0.36, 0.52):
        b.add_box(f"RibN_{riy}", (0.42, 0.012, 0.022), g2b(0.0, riy, -0.232), M_IRON)
        b.add_box(f"RibS_{riy}", (0.42, 0.012, 0.022), g2b(0.0, riy, 0.232), M_IRON)
        b.add_box(f"RibW_{riy}", (0.012, 0.38, 0.022), g2b(-0.232, riy, 0.0), M_IRON)
        b.add_box(f"RibE_{riy}", (0.012, 0.38, 0.022), g2b(0.232, riy, 0.0), M_IRON)

    # Rolled top rim + front hazard collar + bolted rivets
    b.add_box("RimN", (0.49, 0.044, 0.036), g2b(0.0, 0.665, -0.22), M_IRON)
    b.add_box("RimS_Hazard", (0.49, 0.044, 0.048), g2b(0.0, 0.665, 0.22), M_YELLOW)
    b.add_box("RimW", (0.044, 0.42, 0.036), g2b(-0.22, 0.665, 0.0), M_IRON)
    b.add_box("RimE", (0.044, 0.42, 0.036), g2b(0.22, 0.665, 0.0), M_IRON)
    for rx in (-0.16, -0.08, 0.0, 0.08, 0.16):
        b.add_hex_bolt(f"RimBoltS_{rx}", 0.007, 0.010, g2b(rx, 0.665, 0.244), M_BRASS)
        b.add_hex_bolt(f"RimBoltN_{rx}", 0.007, 0.010, g2b(rx, 0.665, -0.244), M_BRASS)
    for rz in (-0.12, 0.0, 0.12):
        b.add_hex_bolt(f"RimBoltW_{rz}", 0.007, 0.010, g2b(-0.244, 0.665, rz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"RimBoltE_{rz}", 0.007, 0.010, g2b(0.244, 0.665, rz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    # Side tubular carry handles
    for sx in (-1.0, 1.0):
        px = sx * 0.235
        b.add_box(f"HandleBracketA_{sx}", (0.014, 0.032, 0.032), g2b(px, 0.54, -0.09), M_IRON)
        b.add_box(f"HandleBracketB_{sx}", (0.014, 0.032, 0.032), g2b(px, 0.54, 0.09), M_IRON)
        b.add_swept_tube(f"SideHandle_{sx}", [g2b(px, 0.54, -0.09), g2b(px + sx * 0.042, 0.54, -0.07), g2b(px + sx * 0.042, 0.54, 0.07), g2b(px, 0.54, 0.09)], 0.010, M_DARK, sides=12)

    out_path = os.path.join(OUT_DIR, "soviet_burnt_fuse_scrap_bin.glb")
    return b.finalize_and_export(out_path, "BurntFuseScrapBin", cube_size=0.35)


# ==============================================================================
# ASSET 7: WALL-MOUNTED FUSE DISPOSAL CHUTE (СБРОС БРАКА • ПК-6)
# ==============================================================================
def build_fuse_disposal_chute():
    b = CADBuilder("SovietFuseDisposalChute")

    M_OLIVE = b.make_mat("olive_enamel", (0.17, 0.24, 0.19, 1.0), 0.28, 0.48)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.82, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.80, 0.56)
    M_YELLOW = b.make_mat("hazard_yellow", (0.62, 0.44, 0.09, 1.0), 0.18, 0.56)
    M_THROAT = b.make_mat("throat_dark", (0.02, 0.02, 0.025, 1.0), 0.0, 0.96)
    M_BRASS = b.make_mat("brass", (0.56, 0.42, 0.18, 1.0), 0.85, 0.38)

    # 1. Floor Base Flange + Anchor Bolts + Vertical Chute Trunk + Cleanout Door
    b.add_box("TrunkBasePlate", (0.48, 0.28, 0.032), g2b(0.0, 0.016, 0.14), M_IRON)
    for fx in (-0.20, 0.20):
        for fz in (0.04, 0.24):
            b.add_hex_bolt(f"BaseBolt_{fx}_{fz}", 0.009, 0.014, g2b(fx, 0.036, fz), M_BRASS, rot=(0.0, 0.0, 0.0))

    b.add_box("TrunkShaft", (0.42, 0.22, 0.92), g2b(0.0, 0.46, 0.11), M_DARK)
    for ry in (0.16, 0.34, 0.56, 0.76, 0.90):
        b.add_box(f"TrunkBand_{ry}", (0.45, 0.24, 0.028), g2b(0.0, ry, 0.11), M_IRON)
        for bx in (-0.16, 0.0, 0.16):
            b.add_hex_bolt(f"TrunkRivet_{ry}_{bx}", 0.006, 0.009, g2b(bx, ry, 0.232), M_BRASS)
    # Bolted lower cleanout inspection hatch on front of trunk
    b.add_box("CleanoutDoor", (0.30, 0.022, 0.28), g2b(0.0, 0.42, 0.222), M_OLIVE)
    b.add_box("CleanoutFrame", (0.33, 0.014, 0.31), g2b(0.0, 0.42, 0.214), M_IRON)
    b.add_box("CleanoutLatch", (0.06, 0.026, 0.045), g2b(0.11, 0.42, 0.236), M_BRASS)
    for cx in (-0.12, 0.12):
        b.add_cyl(f"CleanoutHinge_{cx}", 0.010, 0.045, g2b(cx, 0.28, 0.232), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=12)
        b.add_hex_bolt(f"CleanoutBoltT_{cx}", 0.006, 0.010, g2b(cx, 0.54, 0.236), M_BRASS)

    # 2. Wall Backing Flange + 8 Anchor Bolts + Hopper Collar + Dark Throat Cavity
    b.add_box("WallBackingPlate", (0.60, 0.025, 0.72), g2b(0.0, 1.20, 0.0125), M_IRON)
    for wx in (-0.26, 0.26):
        for wy in (0.90, 1.08, 1.26, 1.44, 1.54):
            b.add_hex_bolt(f"WallBolt_{wx}_{wy}", 0.009, 0.014, g2b(wx, wy, 0.028), M_BRASS)
    for sx in (-0.20, 0.20):
        b.add_box(f"HopperGusset_{sx}", (0.024, 0.22, 0.14), g2b(sx, 0.91, 0.14), M_IRON)

    b.add_box("HopperSideW", (0.055, 0.28, 0.48), g2b(-0.222, 1.18, 0.14), M_OLIVE)
    b.add_box("HopperSideE", (0.055, 0.28, 0.48), g2b(0.222, 1.18, 0.14), M_OLIVE)
    b.add_box("HopperTopHood", (0.50, 0.29, 0.14), g2b(0.0, 1.38, 0.145), M_OLIVE)
    b.add_box("HopperTopVisor", (0.52, 0.045, 0.026), g2b(0.0, 1.43, 0.292), M_DARK)
    b.add_box("HopperBottomSill", (0.50, 0.28, 0.10), g2b(0.0, 0.98, 0.14), M_IRON)
    b.add_box("HopperHazardLip", (0.46, 0.042, 0.040), g2b(0.0, 1.03, 0.275), M_YELLOW)
    b.add_box("ChuteInteriorThroat", (0.38, 0.18, 0.30), g2b(0.0, 1.17, 0.11), M_THROAT, bevel=0.0)
    for hx in (-0.22, 0.22):
        for hy in (0.98, 1.10, 1.22, 1.34, 1.42):
            b.add_hex_bolt(f"HopperBolt_{hx}_{hy}", 0.006, 0.010, g2b(hx, hy, 0.282), M_BRASS)
    for hx in (-0.18, -0.06, 0.06, 0.18):
        b.add_hex_bolt(f"HoodBolt_{hx}", 0.006, 0.010, g2b(hx, 1.41, 0.302), M_BRASS)

    # Top hinge knuckles fixed to hood
    for kx in (-0.17, 0.0, 0.17):
        b.add_cyl(f"HingeKnuckle_{kx}", 0.018, 0.038, g2b(kx, 1.315, 0.275), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=16)

    # 3. Articulated Child Pivot: ChuteFlapPivot at Godot (0.0, 1.315, 0.275)
    flap_piv = b.make_pivot("ChuteFlapPivot", g2b(0.0, 1.315, 0.275))
    b.add_cyl("ChuteHingeRod", 0.013, 0.42, (0.0, 0.0, 0.0), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=flap_piv)
    b.add_box("ChuteFlapLeaf", (0.38, 0.022, 0.28), g2b(0.0, -0.14, 0.006), M_OLIVE, parent=flap_piv)
    b.add_box("ChuteFlapFrame", (0.36, 0.010, 0.26), g2b(0.0, -0.14, 0.016), M_DARK, parent=flap_piv, bevel=0.0012)
    b.add_box("ChuteFlapStripe", (0.36, 0.026, 0.032), g2b(0.0, -0.25, 0.008), M_YELLOW, parent=flap_piv)
    b.add_swept_tube("ChuteFlapHandle", [g2b(-0.085, -0.20, 0.018), g2b(-0.085, -0.20, 0.048), g2b(0.085, -0.20, 0.048), g2b(0.085, -0.20, 0.018)], 0.008, M_IRON, sides=12, parent=flap_piv)
    for rx in (-0.16, 0.0, 0.16):
        b.add_hex_bolt(f"FlapRivetT_{rx}", 0.0055, 0.008, g2b(rx, -0.03, 0.022), M_BRASS, parent=flap_piv)
        b.add_hex_bolt(f"FlapRivetB_{rx}", 0.0055, 0.008, g2b(rx, -0.25, 0.024), M_BRASS, parent=flap_piv)

    out_path = os.path.join(OUT_DIR, "soviet_fuse_disposal_chute.glb")
    return b.finalize_and_export(out_path, "FuseDisposalChute", cube_size=0.35)


def main():
    print("=== FORGING SECTOR 84 WORKSHOP & FUSE SYSTEM CAD KIT (BLENDER 5.3) ===")
    results = [
        build_workbench_verstak(),
        build_tool_pegboard_shchit(),
        build_pk6_fuse_rack(),
        build_pk6_fuse(False),
        build_pk6_fuse(True),
        build_burnt_fuse_scrap_bin(),
        build_fuse_disposal_chute(),
    ]
    print(f"=== COMPLETE: {len(results)} GLB ASSEMBLIES VERIFIED ===")


if __name__ == "__main__":
    main()
