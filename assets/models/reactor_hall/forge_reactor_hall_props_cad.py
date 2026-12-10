"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Reactor Hall Hero Props Kit (6 GLB Assemblies).

Exports SIX 85-135+ part 1984 Soviet hard-surface CAD .glb assemblies
under res://assets/models/reactor_hall/:
  1. tk6_transport_cask_flatcar.glb   (floor/rail-standing Y=0.0, wheelsets r=0.22 at Y=0.22, 48-seg finned ТК-6 cask)
  2. soviet_mobile_decon_cart.glb     (floor-standing Y=0.0, СФ-2 decon tank, ДП-5В radiometer, lead bricks, jugs)
  3. soviet_pool_dosimeter_pedestal.glb (floor-standing Y=0.0, front +Z, flanged column, conduit, dial cabinet)
  4. soviet_booth_mimic_board.glb     (wall-mounted back flush Z=0.0, front +Z, 3.40m W x 1.25m H dual mimic CRT bays)
  5. soviet_operator_swivel_chair.glb (floor-standing Y=0.0, facing +X East, 5-star caster base, foot-ring, S-spine)
  6. soviet_wrench_aframe_rack.glb    (floor-standing Y=0.0, front +Z, U-cradle yokes at Z=+0.08, tip cup Y=0.197)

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


def g2b(gx, gy, gz):
    """Map Godot local (X, Y, Z) to Blender local (X, -Z, Y)."""
    return (gx, -gz, gy)


class CADBuilder:
    def __init__(self, root_name):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats = {}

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

    def add_swept_tube(self, name, pts, radii, mat, sides=14, closed=False, parent=None, scale_xy=(1.0, 1.0)):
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

    def add_uv_quad_front(self, name, width, height, godot_center, mat):
        """Planar UV [0..1] quad in XY_godot facing +Z Godot (-Y Blender)."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        gx, gy, gz = godot_center
        hw, hh = width * 0.5, height * 0.5
        v00 = bm.verts.new(Vector(g2b(gx - hw, gy - hh, gz)))
        v10 = bm.verts.new(Vector(g2b(gx + hw, gy - hh, gz)))
        v11 = bm.verts.new(Vector(g2b(gx + hw, gy + hh, gz)))
        v01 = bm.verts.new(Vector(g2b(gx - hw, gy + hh, gz)))
        f = bm.faces.new((v00, v10, v11, v01))
        f.loops[0][uv_layer].uv = (0.0, 0.0)
        f.loops[1][uv_layer].uv = (1.0, 0.0)
        f.loops[2][uv_layer].uv = (1.0, 1.0)
        f.loops[3][uv_layer].uv = (0.0, 1.0)
        if f.normal.y > 0.0:
            f.normal_flip()
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0, preserve_uv=True)

    def add_uv_quad_top(self, name, width, height, godot_center, mat):
        """Planar UV [0..1] horizontal quad facing +Y Godot (+Z Blender)."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        gx, gy, gz = godot_center
        hw, hh = width * 0.5, height * 0.5
        v00 = bm.verts.new(Vector(g2b(gx - hw, gy, gz + hh)))
        v10 = bm.verts.new(Vector(g2b(gx + hw, gy, gz + hh)))
        v11 = bm.verts.new(Vector(g2b(gx + hw, gy, gz - hh)))
        v01 = bm.verts.new(Vector(g2b(gx - hw, gy, gz - hh)))
        f = bm.faces.new((v00, v10, v11, v01))
        f.loops[0][uv_layer].uv = (0.0, 0.0)
        f.loops[1][uv_layer].uv = (1.0, 0.0)
        f.loops[2][uv_layer].uv = (1.0, 1.0)
        f.loops[3][uv_layer].uv = (0.0, 1.0)
        if f.normal.z < 0.0:
            f.normal_flip()
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0, preserve_uv=True)

    def _collect_meshes(self):
        out = []
        for ch in self.root.children:
            if ch.type == "MESH":
                out.append(ch)
        return out

    def _join_objects(self, objs, target_name):
        if not objs:
            return None
        bpy.context.view_layer.update()
        inv_parent = self.root.matrix_world.inverted()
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
        joined.parent = self.root
        joined.matrix_parent_inverse = Matrix.Identity(4)
        joined.location = (0.0, 0.0, 0.0)
        return joined

    def finalize_and_export(self, out_path, prefix, cube_size=0.45):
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
        by_mat = {}
        for obj in self._collect_meshes():
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_mat.setdefault(mname, []).append(obj)
        for mname, mobjs in by_mat.items():
            self._join_objects(mobjs, f"{prefix}_{mname}")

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
    assert part_count >= 80, f"CAD part count {part_count} below 80 benchmark in {glb_path}"
    return {
        "file": os.path.basename(glb_path),
        "parts": part_count,
        "meshes": len(meshes),
        "verts": total_verts,
        "slots": mat_names,
    }


def add_spoked_handwheel(b, tag, radius, thickness, godot_center, rot_bl, mat_rim, mat_hub):
    """Build machined Soviet spoked valve handwheel."""
    loc = g2b(*godot_center)
    b.add_tube_ring(f"{tag}_Rim", radius, radius - thickness, thickness * 1.15, loc, mat_rim, rot=rot_bl, segs=28, bevel=0.0008)
    b.add_cyl(f"{tag}_Hub", radius * 0.24, thickness * 1.5, loc, mat_hub, rot=rot_bl, verts=18, bevel=0.0008)
    b.add_hex_bolt(f"{tag}_LockNut", radius * 0.13, thickness * 2.1, loc, mat_hub, rot=rot_bl)
    rot_m = Euler(rot_bl, "XYZ").to_matrix()
    for si in range(4):
        ang = math.pi * 0.25 + si * math.pi * 0.5
        mid_local = Vector((math.cos(ang) * radius * 0.52, math.sin(ang) * radius * 0.52, 0.0))
        spoke_rot = Euler((0.0, math.pi * 0.5, ang), "XYZ").to_matrix()
        final_rot = (rot_m @ spoke_rot).to_euler("XYZ")
        b.add_cyl(f"{tag}_Spoke_{si}", thickness * 0.34, radius * 0.72, Vector(loc) + rot_m @ mid_local, mat_rim, rot=final_rot, verts=10, bevel=0.0005)


# ==============================================================================
# ASSET 1: TK-6 SPENT FUEL TRANSPORT CASK & RAILWAY FLATCAR
# ==============================================================================
def build_tk6_transport_cask_flatcar():
    b = CADBuilder("TK6TransportCaskFlatcar")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.12, 0.14, 0.16, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.15, 0.17, 0.19, 1.0), 0.82, 0.56)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_YELLOW = b.make_mat("hazard_yellow", (0.66, 0.46, 0.09, 1.0), 0.18, 0.54)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.22, 0.44)
    M_RUBBER = b.make_mat("rubber", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)

    # 1. Flatcar Steel Underframe, Deck & Longitudinal Side Sills (Y = 0.26..0.54 above rails)
    b.add_box("FlatcarDeck", (2.54, 4.38, 0.10), g2b(0.0, 0.49, 0.0), M_DARK, bevel=0.004)
    for sx in (-1.0, 1.0):
        b.add_box(f"MainSolebar_{sx}", (0.12, 4.42, 0.28), g2b(sx * 1.18, 0.40, 0.0), M_IRON, bevel=0.003)
        b.add_box(f"InnerCenterSill_{sx}", (0.10, 4.36, 0.22), g2b(sx * 0.42, 0.36, 0.0), M_DARK, bevel=0.003)
        b.add_box(f"SideRubRail_{sx}", (0.06, 4.44, 0.06), g2b(sx * 1.25, 0.52, 0.0), M_CAST := M_IRON, bevel=0.002)
        for rz in (-1.90, -1.25, -0.60, 0.0, 0.60, 1.25, 1.90):
            b.add_box(f"StakePocket_{sx}_{rz:.2f}", (0.07, 0.09, 0.18), g2b(sx * 1.26, 0.44, rz), M_CAST, bevel=0.0018)
            b.add_hex_bolt(f"SkirtRivet_{sx}_{rz:.2f}", 0.011, 0.014, g2b(sx * 1.27, 0.44, rz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    # Crossbearers
    for cz in (-1.55, -0.82, 0.0, 0.82, 1.55):
        b.add_box(f"Crossbearer_{cz:.2f}", (2.32, 0.10, 0.20), g2b(0.0, 0.36, cz), M_DARK, bevel=0.0025)

    # 2. Front & Rear Headstocks, Spring Railway Buffers & SA-3 Coupler Pockets (Z = +-2.26)
    for ez in (-2.26, 2.26):
        sg = -1.0 if ez < 0.0 else 1.0
        b.add_box(f"EndHeadstock_{sg:.0f}", (2.56, 0.14, 0.28), g2b(0.0, 0.40, ez), M_IRON, bevel=0.004)
        b.add_box(f"EndHazardBar_{sg:.0f}", (2.48, 0.03, 0.07), g2b(0.0, 0.51, ez + sg * 0.065), M_YELLOW, bevel=0.002)
        b.add_box(f"CouplerPocket_{sg:.0f}", (0.28, 0.24, 0.20), g2b(0.0, 0.34, ez + sg * 0.16), M_DARK, bevel=0.003)
        b.add_box(f"CouplerJaw_{sg:.0f}", (0.18, 0.20, 0.14), g2b(0.0, 0.34, ez + sg * 0.28), M_CAST, bevel=0.002)
        for bx in (-0.72, 0.72):
            b.add_cyl(f"BufferBasePlate_{sg:.0f}_{bx:.2f}", 0.105, 0.035, g2b(bx, 0.40, ez + sg * 0.08), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.002)
            b.add_cyl(f"BufferHousing_{sg:.0f}_{bx:.2f}", 0.072, 0.14, g2b(bx, 0.40, ez + sg * 0.15), M_DARK, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0018)
            b.add_cyl(f"BufferPlunger_{sg:.0f}_{bx:.2f}", 0.048, 0.10, g2b(bx, 0.40, ez + sg * 0.24), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.0012)
            b.add_cyl(f"BufferDisk_{sg:.0f}_{bx:.2f}", 0.155, 0.036, g2b(bx, 0.40, ez + sg * 0.30), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0025)

    # 3. 2 Flanged Steel Wheelsets (Axle Y = 0.22, Tread r = 0.22 -> bottom exactly Y = 0.0), Journal Boxes & Wheel Chocks
    for wz in (-1.55, 1.55):
        wz_s = -1.0 if wz < 0.0 else 1.0
        b.add_cyl(f"Axle_{wz_s:.0f}", 0.062, 1.98, g2b(0.0, 0.22, wz), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=18)
        for wx in (-0.75, 0.75):
            wx_s = -1.0 if wx < 0.0 else 1.0
            # Wheel tread (r=0.220) + inner flange (r=0.240 shifted inboard) + hub
            b.add_cyl(f"WheelTread_{wx_s:.0f}_{wz_s:.0f}", 0.220, 0.115, g2b(wx, 0.22, wz), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=36, bevel=0.002)
            b.add_cyl(f"WheelFlange_{wx_s:.0f}_{wz_s:.0f}", 0.242, 0.024, g2b(wx - wx_s * 0.064, 0.22, wz), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=36, bevel=0.0015)
            b.add_cyl(f"WheelHub_{wx_s:.0f}_{wz_s:.0f}", 0.105, 0.145, g2b(wx, 0.22, wz), M_DARK, rot=(0.0, math.pi * 0.5, 0.0), verts=20)
            # Outer axle journal box + lid + helical spring coil
            jx = wx + wx_s * 0.27
            b.add_box(f"JournalBox_{wx_s:.0f}_{wz_s:.0f}", (0.16, 0.22, 0.20), g2b(jx, 0.23, wz), M_IRON, bevel=0.003)
            b.add_box(f"JournalLid_{wx_s:.0f}_{wz_s:.0f}", (0.024, 0.16, 0.14), g2b(jx + wx_s * 0.088, 0.23, wz), M_BRASS, bevel=0.002)
            for sp_o in (-0.12, 0.12):
                b.add_cyl(f"BogieSpring_{wx_s:.0f}_{wz_s:.0f}_{sp_o:.2f}", 0.042, 0.14, g2b(jx - wx_s * 0.06, 0.30, wz + sp_o), M_DARK, verts=14, bevel=0.001)
            # Hazard-yellow rail wheel chock sitting on Y = 0.0 rail crown
            cz_chock = wz + wz_s * 0.26
            b.add_box(f"ChockBase_{wx_s:.0f}_{wz_s:.0f}", (0.14, 0.16, 0.032), g2b(wx, 0.016, cz_chock), M_YELLOW, bevel=0.002)
            b.add_box(f"ChockWedge_{wx_s:.0f}_{wz_s:.0f}", (0.12, 0.12, 0.075), g2b(wx, 0.055, cz_chock - wz_s * 0.03), M_YELLOW, rot=(-wz_s * 0.42, 0.0, 0.0), bevel=0.002)

    # 4. Bolted Cask Cradle Saddle (Y = 0.54..0.74) with 8 Clamping Dogs
    b.add_box("CaskSaddlePlate", (2.18, 2.18, 0.06), g2b(0.0, 0.57, 0.0), M_IRON, bevel=0.003)
    b.add_cyl("CaskSaddlePedestal", 1.06, 0.16, g2b(0.0, 0.68, 0.0), M_OLIVE, verts=48, bevel=0.003)
    for ai in range(8):
        ang = ai * math.pi * 0.25 + math.pi * 0.125
        dx, dz = math.cos(ang) * 1.04, math.sin(ang) * 1.04
        b.add_box(f"CradleDog_{ai}", (0.16, 0.12, 0.14), g2b(dx, 0.67, dz), M_DARK, rot=(0.0, 0.0, -ang), bevel=0.002)
        b.add_hex_bolt(f"CradleDogBolt_{ai}", 0.016, 0.024, g2b(dx, 0.75, dz), M_BRASS, rot=(0.0, 0.0, 0.0))

    # 5. 48-seg Finned ТК-6 Lead Cask Vessel Body + 12 Cooling Fins + Stepped Dome Lid + 16 Lid Bolts
    profile_cask = [
        (0.98, 0.74),
        (1.00, 0.80),
        (0.96, 0.82),
        (0.96, 3.86),
        (1.04, 3.92),
        (1.04, 4.08),
        (0.98, 4.14),
        (0.96, 4.16),
        (0.84, 4.21),
        (0.45, 4.23),
    ]
    b.add_lathe_profile("CaskVesselShell", profile_cask, g2b(0.0, 0.0, 0.0), M_OLIVE, segs=48, cap_bottom=True, cap_top=True)
    b.add_cyl("CaskLidCenterCap", 0.48, 0.06, g2b(0.0, 4.22, 0.0), M_IRON, verts=36, bevel=0.0025)
    b.add_tube_ring("CaskLidFlangeRing", 1.05, 0.90, 0.12, g2b(0.0, 4.02, 0.0), M_IRON, segs=48, bevel=0.002)
    for fi in range(12):
        fy = 1.02 + fi * 0.24
        b.add_tube_ring(f"CaskCoolingFin_{fi}", 1.08, 0.95, 0.044, g2b(0.0, fy, 0.0), M_DARK, segs=48, bevel=0.0014)
    for bi in range(16):
        ang = 2.0 * math.pi * bi / 16.0
        bx, bz = math.cos(ang) * 0.94, math.sin(ang) * 0.94
        b.add_cyl(f"LidWasher_{bi}", 0.026, 0.008, g2b(bx, 4.165, bz), M_STEEL, verts=16)
        b.add_hex_bolt(f"LidBolt_{bi}", 0.018, 0.036, g2b(bx, 4.185, bz), M_BRASS, rot=(0.0, 0.0, 0.0))

    # Top lifting bail eyes (X = +-0.58, Y = 4.28)
    for sx in (-1.0, 1.0):
        b.add_box(f"LiftBailBase_{sx}", (0.14, 0.08, 0.08), g2b(sx * 0.56, 4.23, 0.0), M_IRON, bevel=0.002)
        b.add_tube_ring(f"LiftBailEye_{sx}", 0.075, 0.040, 0.034, g2b(sx * 0.56, 4.30, 0.0), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), segs=24, bevel=0.001)

    # 6. Heavy Brass Trunnion Forgings (Y = 3.15) + 4 Diagonal Turnbuckle Tie-Down Tension Rods
    b.add_cyl("CaskTrunnionAxle", 0.145, 2.54, g2b(0.0, 3.15, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=28, bevel=0.002)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"TrunnionShoulder_{sx}", 0.21, 0.14, g2b(sx * 0.98, 3.15, 0.0), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, bevel=0.002)
        b.add_tube_ring(f"TrunnionKeeper_{sx}", 0.175, 0.14, 0.06, g2b(sx * 1.24, 3.15, 0.0), M_DARK, rot=(0.0, math.pi * 0.5, 0.0), segs=24)
        for sz in (-1.0, 1.0):
            p_deck = g2b(sx * 1.12, 0.56, sz * 1.86)
            p_trun = g2b(sx * 1.16, 3.15, sz * 0.08)
            p_mid = (0.5 * (p_deck[0] + p_trun[0]), 0.5 * (p_deck[1] + p_trun[1]), 0.5 * (p_deck[2] + p_trun[2]))
            b.add_box(f"DeckPadeye_{sx}_{sz}", (0.10, 0.14, 0.10), p_deck, M_IRON, bevel=0.002)
            b.add_swept_tube(f"TieDownRod_{sx}_{sz}", [p_deck, p_trun], 0.020, M_DARK, sides=12)
            ang_x = math.atan2(p_trun[1] - p_deck[1], p_trun[2] - p_deck[2])
            b.add_cyl(f"Turnbuckle_{sx}_{sz}", 0.038, 0.26, p_mid, M_BRASS, rot=(ang_x, 0.0, 0.0), verts=6, bevel=0.001)

    # 7. East-Side Bolted Valve & Pressure Sampling Manifold Box + Spoked Crimson Handwheel + Drain Pipe
    b.add_box("ManifoldEnclosure", (0.26, 0.36, 0.40), g2b(1.06, 1.32, 0.72), M_DARK, bevel=0.003)
    b.add_box("ManifoldFrame", (0.04, 0.32, 0.36), g2b(1.19, 1.32, 0.72), M_IRON, bevel=0.002)
    b.add_cyl("ManifoldGaugeA", 0.045, 0.03, g2b(1.22, 1.44, 0.62), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_cyl("ManifoldGaugeB", 0.045, 0.03, g2b(1.22, 1.44, 0.82), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_cyl("SampleValveStem", 0.020, 0.14, g2b(1.22, 1.28, 0.72), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    add_spoked_handwheel(b, "SampleHandwheel", 0.092, 0.016, (1.28, 1.28, 0.72), (0.0, math.pi * 0.5, 0.0), M_RED, M_BRASS)
    b.add_swept_tube("ManifoldDrainPipe", [g2b(1.04, 1.14, 0.72), g2b(1.08, 0.88, 0.72), g2b(1.08, 0.58, 0.72)], 0.018, M_STEEL, sides=12)

    # 8. East-Side Welded Plaque Mounting Boss (front face X = +1.12, outside r=1.08 cooling fins for TK6_Plaque)
    b.add_box("EastPlaqueBacking", (0.05, 0.98, 0.38), g2b(1.095, 2.45, 0.0), M_IRON, bevel=0.0025)
    for px_z in (-0.42, 0.42):
        b.add_box(f"EastPlaqueStrut_{px_z:.2f}", (0.16, 0.04, 0.28), g2b(1.00, 2.45, px_z), M_DARK, bevel=0.002)
        for py_b in (2.30, 2.60):
            b.add_hex_bolt(f"EastPlaqueBolt_{px_z:.2f}_{py_b:.2f}", 0.009, 0.014, g2b(1.122, py_b, px_z), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    out_path = os.path.join(OUT_DIR, "tk6_transport_cask_flatcar.glb")
    return b.finalize_and_export(out_path, "TK6TransportCaskFlatcar", cube_size=0.55)


# ==============================================================================
# ASSET 2: MOBILE DECONTAMINATION & ДП-5В RADIOMETER CART
# ==============================================================================
def build_mobile_decon_cart():
    b = CADBuilder("SovietMobileDeconCart")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_SLATE = b.make_mat("armor_slate", (0.20, 0.23, 0.24, 1.0), 0.76, 0.52)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)
    M_RUBBER = b.make_mat("rubber", (0.035, 0.035, 0.04, 1.0), 0.02, 0.86)
    M_YELLOW = b.make_mat("hazard_yellow", (0.66, 0.46, 0.09, 1.0), 0.18, 0.54)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.22, 0.44)
    M_LEAD = b.make_mat("lead_brick", (0.28, 0.30, 0.33, 1.0), 0.85, 0.62)
    M_JUG = b.make_mat("reagent_jug", (0.62, 0.58, 0.46, 1.0), 0.04, 0.55)
    M_PAPER = b.make_mat("paper_white", (0.86, 0.83, 0.74, 1.0), 0.0, 0.85)
    M_DIAL = b.make_mat("meter_dial", (0.85, 0.84, 0.74, 1.0), 0.02, 0.68)

    # 1. Rolled-Lip Steel Cart Trays (Upper Y=0.84, Lower Y=0.24) + Corner Legs + Gussets
    for tag, ty in (("Top", 0.84), ("Bot", 0.24)):
        b.add_box(f"Cart{tag}Pan", (0.66, 1.04, 0.026), g2b(0.0, ty, 0.0), M_SLATE, bevel=0.002)
        b.add_box(f"Cart{tag}LipN", (0.68, 0.024, 0.055), g2b(0.0, ty + 0.024, -0.52), M_IRON, bevel=0.0018)
        b.add_box(f"Cart{tag}LipS", (0.68, 0.024, 0.055), g2b(0.0, ty + 0.024, 0.52), M_IRON, bevel=0.0018)
        b.add_box(f"Cart{tag}LipW", (0.024, 1.04, 0.055), g2b(-0.33, ty + 0.024, 0.0), M_IRON, bevel=0.0018)
        b.add_box(f"Cart{tag}LipE", (0.024, 1.04, 0.055), g2b(0.33, ty + 0.024, 0.0), M_IRON, bevel=0.0018)

    for lx in (-0.295, 0.295):
        for lz in (-0.475, 0.475):
            b.add_cyl(f"CartLeg_{lx:.2f}_{lz:.2f}", 0.017, 0.76, g2b(lx, 0.51, lz), M_IRON, verts=16)
            b.add_box(f"CasterPlate_{lx:.2f}_{lz:.2f}", (0.075, 0.075, 0.014), g2b(lx, 0.135, lz), M_DARK, bevel=0.0015)
            b.add_hex_bolt(f"CasterPlateBoltA_{lx:.2f}_{lz:.2f}", 0.006, 0.010, g2b(lx - 0.024, 0.145, lz - 0.024), M_BRASS, rot=(0.0, 0.0, 0.0))
            b.add_hex_bolt(f"CasterPlateBoltB_{lx:.2f}_{lz:.2f}", 0.006, 0.010, g2b(lx + 0.024, 0.145, lz + 0.024), M_BRASS, rot=(0.0, 0.0, 0.0))
            b.add_box(f"CasterFork_{lx:.2f}_{lz:.2f}", (0.052, 0.068, 0.072), g2b(lx, 0.095, lz), M_IRON, bevel=0.0015)
            b.add_cyl(f"CasterAxleNut_{lx:.2f}_{lz:.2f}", 0.009, 0.058, g2b(lx, 0.058, lz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=6)
            b.add_cyl(f"CasterTire_{lx:.2f}_{lz:.2f}", 0.058, 0.036, g2b(lx, 0.058, lz), M_RUBBER, rot=(0.0, math.pi * 0.5, 0.0), verts=20, bevel=0.002)
            b.add_cyl(f"CasterHub_{lx:.2f}_{lz:.2f}", 0.026, 0.044, g2b(lx, 0.058, lz), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
            b.add_hex_bolt(f"TrayCornerRivetT_{lx:.2f}_{lz:.2f}", 0.006, 0.010, g2b(lx * 1.12, 0.87, lz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
            b.add_hex_bolt(f"TrayCornerRivetB_{lx:.2f}_{lz:.2f}", 0.006, 0.010, g2b(lx * 1.12, 0.27, lz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    # Swept tubular push handle at +Z end + knurled Bakelite sleeve
    b.add_swept_tube("PushHandleRail", [g2b(-0.295, 0.87, 0.48), g2b(-0.295, 0.99, 0.59), g2b(0.295, 0.99, 0.59), g2b(0.295, 0.87, 0.48)], 0.016, M_DARK, sides=14)
    b.add_cyl("PushHandleGrip", 0.022, 0.44, g2b(0.0, 0.99, 0.59), M_BAK, rot=(0.0, math.pi * 0.5, 0.0), verts=16, bevel=0.0015)
    for sx in (-0.28, 0.28):
        b.add_cyl(f"PushHandleCollar_{sx:.2f}", 0.023, 0.024, g2b(sx, 0.91, 0.52), M_BRASS, rot=(-0.7, 0.0, 0.0), verts=14)

    # 2. Pressurized СФ-2 Decon Sprayer Tank (-0.04, 0.86..1.56, -0.22) + Brass T-Pump + Hose & Wand
    profile_sf2 = [
        (0.142, 0.855),
        (0.142, 0.900),
        (0.138, 0.910),
        (0.138, 1.375),
        (0.144, 1.385),
        (0.125, 1.415),
        (0.052, 1.425),
        (0.052, 1.445),
    ]
    b.add_lathe_profile("SF2_TankBody", profile_sf2, g2b(-0.04, 0.0, -0.22), M_OLIVE, segs=36, cap_bottom=True, cap_top=True)
    b.add_tube_ring("SF2_HazardBand", 0.143, 0.137, 0.036, g2b(-0.04, 1.04, -0.22), M_YELLOW, segs=36)
    b.add_cyl("SF2_PumpCollar", 0.048, 0.025, g2b(-0.04, 1.44, -0.22), M_BRASS, verts=20)
    for fi in range(6):
        fa = fi * math.pi / 3.0
        b.add_hex_bolt(f"SF2_CollarBolt_{fi}", 0.005, 0.009, g2b(-0.04 + math.cos(fa) * 0.040, 1.454, -0.22 + math.sin(fa) * 0.040), M_STEEL, rot=(0.0, 0.0, 0.0))
    b.add_cyl("SF2_SafetyRelief", 0.014, 0.038, g2b(-0.11, 1.425, -0.22), M_BRASS, verts=12)
    b.add_tube_ring("SF2_ReliefRing", 0.016, 0.011, 0.004, g2b(-0.11, 1.448, -0.22), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), segs=16)
    b.add_cyl("SF2_PumpShaft", 0.013, 0.14, g2b(-0.04, 1.50, -0.22), M_BRASS, verts=14)
    b.add_cyl("SF2_PumpTHandle", 0.015, 0.19, g2b(-0.04, 1.57, -0.22), M_BAK, rot=(0.0, math.pi * 0.5, 0.0), verts=14, bevel=0.0015)
    b.add_cyl("SF2_ManometerStem", 0.012, 0.05, g2b(0.08, 1.38, -0.15), M_BRASS, rot=(math.pi * 0.35, 0.0, 0.0), verts=12)
    b.add_cyl("SF2_ManometerBezel", 0.036, 0.024, g2b(0.10, 1.40, -0.12), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    b.add_swept_tube("SF2_SprayerHose", [g2b(0.09, 1.32, -0.22), g2b(0.20, 1.18, -0.20), g2b(0.22, 0.92, -0.12), g2b(0.18, 0.88, 0.04), g2b(0.24, 0.92, 0.16)], 0.010, M_RUBBER, sides=10)
    b.add_cyl("SF2_SprayWand", 0.009, 0.42, g2b(0.24, 0.92, 0.24), M_BRASS, rot=(math.radians(72.0), 0.0, 0.0), verts=12)
    b.add_cone("SF2_SprayNozzle", 0.014, 0.006, 0.04, g2b(0.24, 0.98, 0.43), M_BRASS, rot=(math.radians(72.0), 0.0, 0.0), verts=14)

    # 3. ДП-5В Radiometer Instrument Case (-0.08, 0.93, 0.24) w/ UV-preserved Dial Face + Geiger Probe
    b.add_box("DP5V_Case", (0.26, 0.22, 0.13), g2b(-0.08, 0.92, 0.24), M_OLIVE, bevel=0.004)
    b.add_box("DP5V_Lid", (0.245, 0.205, 0.016), g2b(-0.08, 0.988, 0.24), M_DARK, bevel=0.002)
    b.add_box("DP5V_DialBezel", (0.13, 0.11, 0.012), g2b(-0.09, 0.998, 0.215), M_IRON, bevel=0.0015)
    b.add_uv_quad_top("DP5V_DialFace", 0.112, 0.092, (-0.09, 1.005, 0.215), M_DIAL)
    b.add_cyl("DP5V_RangeKnob", 0.022, 0.022, g2b(0.01, 1.006, 0.295), M_BAK, verts=18, bevel=0.001)
    b.add_cyl("DP5V_ZeroPot", 0.012, 0.016, g2b(-0.16, 1.004, 0.295), M_BRASS, verts=12)
    b.add_cyl("DP5V_ProbeTube", 0.018, 0.24, g2b(0.11, 0.878, 0.32), M_STEEL, rot=(math.pi * 0.5, 0.0, math.radians(-18.0)), verts=16)
    b.add_cyl("DP5V_ProbeGrip", 0.021, 0.075, g2b(0.08, 0.878, 0.42), M_BAK, rot=(math.pi * 0.5, 0.0, math.radians(-18.0)), verts=14)
    b.add_swept_tube("DP5V_ProbeCord", [g2b(0.04, 0.93, 0.32), g2b(0.07, 0.88, 0.38), g2b(0.08, 0.878, 0.44)], 0.0055, M_RUBBER, sides=8)

    # 4. Shift Clipboard + Paper Logbook + Pen on Top Tray (0.16, 0.865, 0.04)
    b.add_box("ClipboardBoard", (0.22, 0.30, 0.012), g2b(0.16, 0.862, 0.02), M_BAK, rot=(0.0, 0.0, math.radians(14.0)), bevel=0.002)
    b.add_box("ClipboardPaper", (0.19, 0.26, 0.006), g2b(0.16, 0.870, 0.02), M_PAPER, rot=(0.0, 0.0, math.radians(14.0)), bevel=0.0005)
    b.add_box("ClipboardClip", (0.075, 0.032, 0.018), g2b(0.185, 0.878, -0.095), M_STEEL, rot=(0.0, 0.0, math.radians(14.0)), bevel=0.001)
    b.add_cyl("ClipboardPen", 0.005, 0.14, g2b(0.22, 0.878, 0.05), M_RED, rot=(math.pi * 0.5, 0.0, math.radians(-18.0)), verts=10)

    # 5. Lower Tray Cargo: 4 Interlocking Lead Shielding Bricks + 2 Decon Reagent Jerrycans
    for bix in (-0.14, 0.08):
        for biy in (0.0, 0.060):
            b.add_box(f"LeadBrick_{bix:.2f}_{biy:.3f}", (0.18, 0.10, 0.056), g2b(bix, 0.285 + biy, -0.22), M_LEAD, bevel=0.003)

    for jx in (-0.13, 0.13):
        b.add_box(f"ReagentJugBody_{jx:.2f}", (0.18, 0.15, 0.32), g2b(jx, 0.415, 0.20), M_JUG, bevel=0.014, segments=3)
        b.add_box(f"ReagentJugHandle_{jx:.2f}", (0.035, 0.09, 0.03), g2b(jx + 0.04, 0.585, 0.20), M_JUG, bevel=0.004)
        b.add_cyl(f"ReagentJugNeck_{jx:.2f}", 0.028, 0.034, g2b(jx - 0.035, 0.59, 0.20), M_JUG, verts=16)
        b.add_cyl(f"ReagentJugCap_{jx:.2f}", 0.032, 0.028, g2b(jx - 0.035, 0.612, 0.20), M_RED, verts=18, bevel=0.0012)
        for jrib in (0.33, 0.42, 0.50):
            b.add_box(f"JugRib_{jx:.2f}_{jrib:.2f}", (0.186, 0.156, 0.012), g2b(jx, jrib, 0.20), M_JUG, bevel=0.002)

    out_path = os.path.join(OUT_DIR, "soviet_mobile_decon_cart.glb")
    return b.finalize_and_export(out_path, "SovietMobileDeconCart", cube_size=0.35)


# ==============================================================================
# ASSET 3: SPENT FUEL POOL DOSIMETER PEDESTAL
# ==============================================================================
def build_pool_dosimeter_pedestal():
    b = CADBuilder("SovietPoolDosimeterPedestal")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_GALV = b.make_mat("galvanized", (0.48, 0.51, 0.52, 1.0), 0.78, 0.42)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)
    M_DIAL = b.make_mat("meter_dial", (0.85, 0.84, 0.74, 1.0), 0.02, 0.68)
    M_GLASS = b.make_mat("glass_window", (0.72, 0.84, 0.80, 0.24), 0.05, 0.08, alpha=0.24)
    M_J_GRN = b.make_mat("jewel_green", (0.12, 0.84, 0.34, 1.0), 0.06, 0.16, emission=(0.14, 0.92, 0.38, 1.0), emission_strength=1.2)
    M_J_AMB = b.make_mat("jewel_amber", (0.94, 0.56, 0.08, 1.0), 0.06, 0.16, emission=(1.0, 0.62, 0.10, 1.0), emission_strength=1.2)
    M_J_RED = b.make_mat("jewel_red", (0.88, 0.14, 0.12, 1.0), 0.06, 0.16, emission=(1.0, 0.16, 0.14, 1.0), emission_strength=1.2)

    # 1. Floor Flange + Gussets + 4 Anchor Bolts + Flanged Steel Column
    b.add_box("PedBaseFlange", (0.40, 0.40, 0.034), g2b(0.0, 0.017, 0.0), M_IRON, bevel=0.003)
    b.add_cyl("PedBaseCollar", 0.082, 0.045, g2b(0.0, 0.054, 0.0), M_IRON, verts=32, bevel=0.002)
    for bx in (-0.145, 0.145):
        for bz in (-0.145, 0.145):
            b.add_cyl(f"PedAnchorWasher_{bx:.2f}_{bz:.2f}", 0.022, 0.008, g2b(bx, 0.038, bz), M_STEEL, verts=16)
            b.add_hex_bolt(f"PedAnchorBolt_{bx:.2f}_{bz:.2f}", 0.014, 0.022, g2b(bx, 0.048, bz), M_BRASS, rot=(0.0, 0.0, 0.0))
    for gi in range(4):
        ang = gi * math.pi * 0.5
        gx, gz = math.cos(ang) * 0.10, math.sin(ang) * 0.10
        b.add_box(f"PedGusset_{gi}", (0.10, 0.018, 0.10), g2b(gx, 0.082, gz), M_DARK, rot=(0.0, 0.0, -ang), bevel=0.0015)

    b.add_cyl("PedColumn", 0.050, 1.05, g2b(0.0, 0.56, 0.0), M_DARK, verts=32)
    b.add_cyl("PedMidCollar", 0.068, 0.042, g2b(0.0, 0.22, 0.0), M_IRON, verts=28, bevel=0.0018)
    b.add_cyl("PedTopFlange", 0.078, 0.045, g2b(0.0, 1.075, 0.0), M_IRON, verts=32, bevel=0.002)
    for fi in range(6):
        ang = fi * math.pi / 3.0
        b.add_hex_bolt(f"PedTopBolt_{fi}", 0.007, 0.012, g2b(math.cos(ang) * 0.065, 1.10, math.sin(ang) * 0.065), M_BRASS, rot=(0.0, 0.0, 0.0))

    # Swept floor conduit + gland + clamps
    b.add_swept_tube("PedConduit", [g2b(0.11, 1.11, -0.04), g2b(0.15, 1.05, -0.07), g2b(0.15, 0.03, -0.07), g2b(0.15, 0.0, -0.07)], 0.014, M_GALV, sides=12)
    b.add_cyl("PedConduitFloorFlange", 0.032, 0.022, g2b(0.15, 0.011, -0.07), M_IRON, verts=16)
    for cy in (0.36, 0.82):
        b.add_box(f"PedConduitClamp_{cy:.2f}", (0.16, 0.032, 0.028), g2b(0.075, cy, -0.035), M_IRON, rot=(0.0, 0.0, -0.42), bevel=0.0015)

    # 2. Instrument Cabinet Head (0.86W x 0.46H x 0.24D at Y=1.32, Z=0.02 -> Front Z=+0.138)
    # Leave front area X=-0.18..+0.40, Y=1.09..1.26 clean at Z=+0.138 for PoolDosimeterSign Label3D!
    b.add_box("PedHeadBody", (0.86, 0.236, 0.46), g2b(0.0, 1.32, 0.02), M_OLIVE, bevel=0.005, segments=3)
    b.add_box("PedHoodOverhang", (0.90, 0.295, 0.042), g2b(0.0, 1.56, 0.042), M_DARK, bevel=0.003)
    b.add_box("PedDoorTrimT", (0.83, 0.012, 0.018), g2b(0.0, 1.535, 0.140), M_IRON, bevel=0.0015)
    b.add_box("PedDoorTrimB", (0.83, 0.012, 0.018), g2b(0.0, 1.105, 0.140), M_IRON, bevel=0.0015)
    for sx in (-0.432, 0.432):
        for ly in (1.20, 1.25, 1.30, 1.35, 1.40):
            b.add_box(f"HeadLouver_{sx:.2f}_{ly:.2f}", (0.012, 0.11, 0.018), g2b(sx, ly, 0.01), M_DARK, rot=(0.0, 0.28, 0.0), bevel=0.001)
    for hy in (1.20, 1.44):
        b.add_cyl(f"HeadHinge_{hy:.2f}", 0.012, 0.046, g2b(-0.432, hy, 0.136), M_IRON, verts=14)
    b.add_box("HeadCamLatch", (0.024, 0.026, 0.068), g2b(0.41, 1.34, 0.142), M_STEEL, bevel=0.0015)

    # 3. Left Phosphor Dial Window (X=-0.24, Y=1.37, Z=0.140) — hollow 4-bar bezel so DialFaceQuad is unoccluded!
    b.add_box("DialRecessBack", (0.19, 0.008, 0.17), g2b(-0.24, 1.37, 0.144), M_DARK, bevel=0.001)
    for tag, bw, bh, gx_o, gy_o in (
        ("T", 0.22, 0.026, 0.0, 0.087),
        ("B", 0.22, 0.026, 0.0, -0.087),
        ("L", 0.026, 0.148, -0.097, 0.0),
        ("R", 0.026, 0.148, 0.097, 0.0),
    ):
        b.add_box(f"DialBezelRim_{tag}", (bw, 0.018, bh), g2b(-0.24 + gx_o, 1.37 + gy_o, 0.150), M_STEEL, bevel=0.0018)
    b.add_uv_quad_front("DialFaceQuad", 0.168, 0.148, (-0.24, 1.37, 0.151), M_DIAL)
    b.add_box("DialGlassPane", (0.172, 0.004, 0.152), g2b(-0.24, 1.37, 0.157), M_GLASS, bevel=0.0)
    for dx_s in (-0.095, 0.095):
        for dy_s in (-0.082, 0.082):
            b.add_hex_bolt(f"DialBolt_{dx_s:.3f}_{dy_s:.3f}", 0.005, 0.008, g2b(-0.24 + dx_s, 1.37 + dy_s, 0.156), M_BRASS)

    for px_d in (-0.39, 0.39):
        for py_d in (1.13, 1.24, 1.38, 1.50):
            b.add_hex_bolt(f"CabinetPanelBolt_{px_d:.2f}_{py_d:.2f}", 0.006, 0.010, g2b(px_d, py_d, 0.140), M_BRASS)
    for px_s in (-0.30, -0.15, 0.0, 0.15, 0.30):
        b.add_hex_bolt(f"TrimBoltT_{px_s:.2f}", 0.0055, 0.008, g2b(px_s, 1.535, 0.150), M_STEEL)
        b.add_hex_bolt(f"TrimBoltB_{px_s:.2f}", 0.0055, 0.008, g2b(px_s, 1.105, 0.150), M_STEEL)

    # 4. Central Rotary Switch + Toggle Switches + 3 Brass-Collared Jewel Lamps (all Y >= 1.29, above sign)
    b.add_cyl("RotaryEscutcheon", 0.036, 0.010, g2b(0.02, 1.37, 0.142), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    b.add_cyl("RotaryKnob", 0.024, 0.030, g2b(0.02, 1.37, 0.156), M_BAK, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.0015)
    b.add_box("RotaryPointer", (0.008, 0.024, 0.044), g2b(0.02, 1.37, 0.168), M_BAK, rot=(0.0, -0.35, 0.0), bevel=0.001)

    for tx in (-0.06, 0.09):
        b.add_cyl(f"ToggleCollar_{tx:.2f}", 0.010, 0.014, g2b(tx, 1.29, 0.144), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        b.add_cyl(f"ToggleBat_{tx:.2f}", 0.0045, 0.028, g2b(tx, 1.296, 0.156), M_STEEL, rot=(math.radians(65.0), 0.0, 0.0), verts=10)

    for jx, jmat, jtag in ((0.16, M_J_GRN, "G"), (0.24, M_J_AMB, "A"), (0.32, M_J_RED, "R")):
        b.add_cyl(f"JewelCollar_{jtag}", 0.022, 0.016, g2b(jx, 1.41, 0.142), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_cyl(f"JewelLens_{jtag}", 0.016, 0.022, g2b(jx, 1.41, 0.152), jmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=18)

    out_path = os.path.join(OUT_DIR, "soviet_pool_dosimeter_pedestal.glb")
    return b.finalize_and_export(out_path, "SovietPoolDosimeterPedestal", cube_size=0.35)


# ==============================================================================
# ASSET 4: OPERATOR BOOTH CORE STATUS MIMIC BOARD (wall-mounted back Z = 0.0)
# ==============================================================================
def build_booth_mimic_board():
    b = CADBuilder("SovietBoothMimicBoard")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.10, 0.12, 0.14, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)
    M_J_GRN = b.make_mat("jewel_green", (0.12, 0.84, 0.34, 1.0), 0.06, 0.16, emission=(0.14, 0.92, 0.38, 1.0), emission_strength=0.9)
    M_J_AMB = b.make_mat("jewel_amber", (0.94, 0.56, 0.08, 1.0), 0.06, 0.16, emission=(1.0, 0.62, 0.10, 1.0), emission_strength=0.9)
    M_J_RED = b.make_mat("jewel_red", (0.88, 0.14, 0.12, 1.0), 0.06, 0.16, emission=(1.0, 0.16, 0.14, 1.0), emission_strength=0.9)
    M_CORE = b.make_mat("mimic_core_screen", (0.20, 0.85, 0.42, 1.0), 0.02, 0.60, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=0.45)
    M_TELEM = b.make_mat("mimic_telem_screen", (0.92, 0.64, 0.12, 1.0), 0.02, 0.60, emission=(1.0, 0.68, 0.10, 1.0), emission_strength=0.35)

    # Back flush at Godot Z = 0.0 (Blender Y = 0.0), centered XY (0, 0). 3.40m W x 1.25m H x ~0.18m D.
    b.add_box("MimicWallFlange", (3.48, 0.016, 1.32), g2b(0.0, 0.0, 0.0095), M_IRON, bevel=0.0012)
    for mx in (-1.68, -0.84, 0.0, 0.84, 1.68):
        for my in (-0.61, 0.61):
            b.add_hex_bolt(f"WallAnchorBolt_{mx:.2f}_{my:.2f}", 0.014, 0.018, g2b(mx, my, 0.020), M_BRASS)

    b.add_box("MimicChassis", (3.38, 0.125, 1.24), g2b(0.0, 0.0, 0.078), M_OLIVE, bevel=0.005, segments=3)
    b.add_box("MimicTopGlareHood", (3.42, 0.21, 0.036), g2b(0.0, 0.62, 0.105), M_DARK, rot=(math.radians(8.0), 0.0, 0.0), bevel=0.0025)
    b.add_box("MimicBotSill", (3.42, 0.17, 0.036), g2b(0.0, -0.62, 0.088), M_IRON, bevel=0.0025)
    for rx in (-1.50, -1.00, -0.50, 0.50, 1.00, 1.50):
        b.add_hex_bolt(f"ChassisRivetT_{rx:.2f}", 0.008, 0.010, g2b(rx, 0.585, 0.143), M_BRASS)
        b.add_hex_bolt(f"ChassisRivetB_{rx:.2f}", 0.008, 0.010, g2b(rx, -0.585, 0.143), M_BRASS)
    for jx in (-0.95, 0.95):
        for jb_s in (-0.09, 0.09):
            b.add_hex_bolt(f"JBoxBolt_{jx:.2f}_{jb_s:.2f}", 0.007, 0.010, g2b(jx + jb_s, 0.66, 0.136), M_BRASS)

    # Top conduit junction boxes & glands
    for jx in (-0.95, 0.95):
        b.add_box(f"TopJunctionBox_{jx:.2f}", (0.24, 0.12, 0.12), g2b(jx, 0.66, 0.075), M_IRON, bevel=0.002)
        b.add_cyl(f"TopConduitGland_{jx:.2f}", 0.026, 0.22, g2b(jx, 0.78, 0.075), M_STEEL, verts=16)

    # Side ventilation louvers
    for sx in (-1.70, 1.70):
        for ly in (-0.36, -0.24, -0.12, 0.0, 0.12, 0.24, 0.36):
            b.add_box(f"SideLouver_{sx:.2f}_{ly:.2f}", (0.016, 0.075, 0.018), g2b(sx, ly, 0.08), M_DARK, rot=(0.0, math.radians(-18.0), 0.0), bevel=0.001)

    # Dual recessed display frames & UV-preserved screens
    for tag, dx, smat in (("Core", -0.78, M_CORE), ("Telem", 0.78, M_TELEM)):
        b.add_box(f"{tag}FrameT", (1.48, 0.042, 0.055), g2b(dx, 0.505, 0.145), M_DARK, bevel=0.002)
        b.add_box(f"{tag}FrameB", (1.48, 0.042, 0.055), g2b(dx, -0.505, 0.145), M_DARK, bevel=0.002)
        b.add_box(f"{tag}FrameL", (0.055, 0.042, 1.06), g2b(dx - 0.725, 0.0, 0.145), M_DARK, bevel=0.002)
        b.add_box(f"{tag}FrameR", (0.055, 0.042, 1.06), g2b(dx + 0.725, 0.0, 0.145), M_DARK, bevel=0.002)
        for cx in (-0.72, 0.72):
            for cy in (-0.49, 0.49):
                b.add_hex_bolt(f"{tag}BezelBolt_{cx:.2f}_{cy:.2f}", 0.009, 0.012, g2b(dx + cx, cy, 0.170), M_STEEL)
        b.add_uv_quad_front(f"{tag}DisplayScreen", 1.40, 0.96, (dx, 0.0, 0.143), smat)

    # Central annunciator mullion (X = -0.05..+0.05) with 6 tiles + 3 Bakelite test buttons
    b.add_box("CenterMullionBar", (0.11, 0.036, 1.08), g2b(0.0, 0.0, 0.148), M_IRON, bevel=0.002)
    for ai, amat in enumerate((M_J_GRN, M_J_GRN, M_J_AMB, M_J_GRN, M_J_RED, M_J_AMB)):
        ay = 0.40 - ai * 0.11
        b.add_box(f"CenterAnnunHousing_{ai}", (0.072, 0.018, 0.052), g2b(0.0, ay, 0.168), M_DARK, bevel=0.001)
        b.add_box(f"CenterAnnunTile_{ai}", (0.056, 0.010, 0.036), g2b(0.0, ay, 0.176), amat, bevel=0.0006)
    for bi in range(3):
        by = -0.26 - bi * 0.10
        b.add_cyl(f"TestBtnCollar_{bi}", 0.018, 0.014, g2b(0.0, by, 0.168), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        b.add_cyl(f"TestBtnCap_{bi}", 0.013, 0.022, g2b(0.0, by, 0.176), M_BAK, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.001)

    out_path = os.path.join(OUT_DIR, "soviet_booth_mimic_board.glb")
    return b.finalize_and_export(out_path, "SovietBoothMimicBoard", cube_size=0.55)


# ==============================================================================
# ASSET 5: OPERATOR SWIVEL CHAIR (facing +X East toward RZM console)
# ==============================================================================
def build_operator_swivel_chair():
    b = CADBuilder("SovietOperatorSwivelChair")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.12, 0.14, 0.16, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.15, 0.17, 0.19, 1.0), 0.82, 0.56)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)
    M_RUBBER = b.make_mat("rubber", (0.05, 0.05, 0.055, 1.0), 0.02, 0.72)

    # 1. 5-Star Splayed Cast-Iron Base + Industrial Casters (Wheel bottom = Y = 0.0)
    b.add_cyl("ChairCenterHub", 0.058, 0.085, g2b(0.0, 0.115, 0.0), M_IRON, verts=28, bevel=0.002)
    b.add_tube_ring("FootRingLoop", 0.21, 0.194, 0.018, g2b(0.0, 0.21, 0.0), M_STEEL, segs=36, bevel=0.001)
    for si in range(5):
        ang = si * math.tau / 5.0
        ca, sa = math.cos(ang), math.sin(ang)
        # Splayed cast leg
        p0 = g2b(ca * 0.04, 0.125, sa * 0.04)
        p1 = g2b(ca * 0.27, 0.072, sa * 0.27)
        b.add_swept_tube(f"SpiderLeg_{si}", [p0, p1], (0.024, 0.018), M_DARK, sides=12)
        b.add_cyl(f"CasterSocket_{si}", 0.022, 0.036, p1, M_IRON, verts=16, bevel=0.001)
        # Caster stem + fork + twin rubber wheel bottom Y = 0.0
        cx, cz = ca * 0.27, sa * 0.27
        b.add_cyl(f"CasterStem_{si}", 0.009, 0.032, g2b(cx, 0.046, cz), M_STEEL, verts=12)
        b.add_box(f"CasterHood_{si}", (0.042, 0.042, 0.034), g2b(cx, 0.030, cz), M_DARK, rot=(0.0, 0.0, -ang), bevel=0.0012)
        b.add_cyl(f"CasterWheel_{si}", 0.025, 0.034, g2b(cx, 0.025, cz), M_RUBBER, rot=(math.pi * 0.5, 0.0, ang), verts=18, bevel=0.0012)
        b.add_cyl(f"CasterAxleCap_{si}", 0.010, 0.042, g2b(cx, 0.025, cz), M_BRASS, rot=(math.pi * 0.5, 0.0, ang), verts=12)
        b.add_hex_bolt(f"SpiderLegRibBolt_{si}", 0.006, 0.010, g2b(ca * 0.16, 0.105, sa * 0.16), M_BRASS, rot=(0.0, 0.0, 0.0))
        # Foot-ring radial spoke
        b.add_swept_tube(f"FootSpoke_{si}", [g2b(ca * 0.035, 0.21, sa * 0.035), g2b(ca * 0.20, 0.21, sa * 0.20)], 0.008, M_STEEL, sides=8)

    # 2. Height Spindle + Handwheel + Under-Seat Mechanism + Tension Spring
    b.add_cyl("BaseColumnSleeve", 0.036, 0.30, g2b(0.0, 0.27, 0.0), M_IRON, verts=24, bevel=0.0015)
    b.add_cyl("AcmeSpindle", 0.018, 0.14, g2b(0.0, 0.43, 0.0), M_STEEL, verts=20)
    b.add_cyl("HeightLockHandwheel", 0.048, 0.018, g2b(0.0, 0.39, 0.0), M_BAK, verts=20, bevel=0.0015)
    b.add_box("UnderSeatSpider", (0.24, 0.22, 0.034), g2b(-0.02, 0.47, 0.0), M_DARK, bevel=0.0025)
    b.add_cyl("TiltSpringHousing", 0.028, 0.085, g2b(0.04, 0.44, 0.0), M_IRON, verts=16)
    b.add_cyl("TiltTensionKnob", 0.022, 0.032, g2b(0.04, 0.395, 0.0), M_BAK, verts=16)
    b.add_box("SeatReleaseRod", (0.14, 0.012, 0.012), g2b(-0.04, 0.455, 0.12), M_STEEL, bevel=0.001)
    b.add_box("SeatReleasePaddle", (0.045, 0.065, 0.014), g2b(-0.04, 0.455, 0.19), M_BAK, bevel=0.002)

    # 3. Sculpted Stitched Vinyl Seat Cushion (r = 0.235, top Y = 0.535)
    profile_seat = [
        (0.222, 0.482),
        (0.238, 0.494),
        (0.240, 0.520),
        (0.230, 0.534),
        (0.180, 0.538),
        (0.080, 0.536),
    ]
    b.add_cyl("SeatUnderPan", 0.226, 0.016, g2b(0.0, 0.484, 0.0), M_DARK, verts=36, bevel=0.0015)
    for si in range(8):
        sa = si * math.pi * 0.25
        b.add_hex_bolt(f"SeatPanBolt_{si}", 0.006, 0.010, g2b(math.cos(sa) * 0.16, 0.474, math.sin(sa) * 0.16), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_box("FootRingCollar", (0.092, 0.092, 0.028), g2b(0.0, 0.21, 0.0), M_IRON, bevel=0.0015)
    for fi in range(5):
        fa = fi * math.tau / 5.0
        b.add_hex_bolt(f"FootRingClampBolt_{fi}", 0.006, 0.012, g2b(math.cos(fa) * 0.20, 0.21, math.sin(fa) * 0.20), M_BRASS, rot=(0.0, math.pi * 0.5, -fa))
    b.add_lathe_profile("SeatCushion", profile_seat, g2b(0.0, 0.0, 0.0), M_RUBBER, segs=36, cap_bottom=True, cap_top=True)
    b.add_tube_ring("SeatPipingSeam", 0.238, 0.228, 0.009, g2b(0.0, 0.526, 0.0), M_OLIVE, segs=36)
    for ri in range(6):
        b.add_cyl(f"SpineRib_{ri}", 0.007, 0.032, g2b(-0.244, 0.57 + ri * 0.045, 0.0), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # 4. S-Bend Spring-Steel Backrest Spine (behind -X) + Lumbar Adjustment + Curved Contoured Backrest
    spine_pts = [
        g2b(-0.04, 0.47, 0.0),
        g2b(-0.21, 0.47, 0.0),
        g2b(-0.26, 0.53, 0.0),
        g2b(-0.255, 0.72, 0.0),
        g2b(-0.23, 0.86, 0.0),
    ]
    b.add_swept_tube("BackrestSpineTube", spine_pts, 0.018, M_DARK, sides=12, scale_xy=(1.35, 0.75))
    b.add_box("BackrestMountBracket", (0.036, 0.14, 0.15), g2b(-0.232, 0.84, 0.0), M_IRON, bevel=0.002)
    b.add_cyl("BackrestHeightKnob", 0.020, 0.032, g2b(-0.27, 0.58, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=16)

    # Curved 3-segment contoured lumbar backrest facing +X East
    b.add_box("BackrestShellCenter", (0.022, 0.18, 0.25), g2b(-0.218, 0.84, 0.0), M_DARK, bevel=0.002)
    b.add_box("BackrestPadCenter", (0.046, 0.17, 0.24), g2b(-0.194, 0.84, 0.0), M_RUBBER, bevel=0.010, segments=3)
    for sz in (-1.0, 1.0):
        b.add_box(f"BackrestShellWing_{sz:.0f}", (0.020, 0.125, 0.235), g2b(-0.195, 0.84, sz * 0.135), M_DARK, rot=(0.0, 0.0, sz * math.radians(-22.0)), bevel=0.002)
        b.add_box(f"BackrestPadWing_{sz:.0f}", (0.044, 0.12, 0.228), g2b(-0.175, 0.84, sz * 0.13), M_RUBBER, rot=(0.0, 0.0, sz * math.radians(-22.0)), bevel=0.009, segments=2)
        b.add_hex_bolt(f"BackrestBracketBolt_{sz:.0f}", 0.007, 0.010, g2b(-0.246, 0.84 + sz * 0.05, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"BackrestShellRivetT_{sz:.0f}", 0.0055, 0.009, g2b(-0.226, 0.91, sz * 0.08), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"BackrestShellRivetB_{sz:.0f}", 0.0055, 0.009, g2b(-0.226, 0.77, sz * 0.08), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))

    out_path = os.path.join(OUT_DIR, "soviet_operator_swivel_chair.glb")
    return b.finalize_and_export(out_path, "SovietOperatorSwivelChair", cube_size=0.35)


# ==============================================================================
# ASSET 6: HEAVY BOLTED A-FRAME WRENCH RACK (U-cradles Z=+0.08, cup Y=0.197)
# ==============================================================================
def build_wrench_aframe_rack():
    b = CADBuilder("SovietWrenchAFrameRack")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_YELLOW = b.make_mat("hazard_yellow", (0.66, 0.46, 0.09, 1.0), 0.18, 0.54)
    M_RUBBER = b.make_mat("rubber", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)

    # Rack base sits flush on Y = 0.0 (offset +0.008m on pad when spawned)
    # 1. Twin Flanged Base Skids + Gussets + Anchor Bolts
    for rx in (-0.22, 0.22):
        b.add_box(f"BaseSkid_{rx:.2f}", (0.090, 0.56, 0.036), g2b(rx, 0.018, 0.0), M_IRON, bevel=0.0025)
        b.add_box(f"SkidShoeFront_{rx:.2f}", (0.115, 0.115, 0.018), g2b(rx, 0.009, 0.24), M_DARK, bevel=0.0018)
        b.add_box(f"SkidShoeRear_{rx:.2f}", (0.115, 0.115, 0.018), g2b(rx, 0.009, -0.24), M_DARK, bevel=0.0018)
        for rz_b in (-0.22, 0.22):
            b.add_cyl(f"AnchorWasher_{rx:.2f}_{rz_b:.2f}", 0.014, 0.005, g2b(rx, 0.039, rz_b), M_STEEL, verts=14)
            b.add_hex_bolt(f"AnchorBolt_{rx:.2f}_{rz_b:.2f}", 0.009, 0.016, g2b(rx, 0.046, rz_b), M_BRASS, rot=(0.0, 0.0, 0.0))
        # A-frame angled channel steel legs converging cleanly up to Y=1.48
        b.add_box(f"LegRear_{rx:.2f}", (0.052, 0.052, 1.46), g2b(rx * 0.86, 0.752, -0.105), M_OLIVE, rot=(math.radians(-6.8), 0.0, 0.0), bevel=0.0022)
        b.add_box(f"LegFront_{rx:.2f}", (0.052, 0.052, 1.46), g2b(rx * 0.86, 0.752, 0.075), M_OLIVE, rot=(math.radians(6.6), 0.0, 0.0), bevel=0.0022)
        b.add_box(f"BaseGusset_{rx:.2f}", (0.022, 0.24, 0.12), g2b(rx * 0.88, 0.095, -0.015), M_DARK, bevel=0.0015)
        for wy in (0.38, 0.64, 1.08):
            b.add_box(f"WebTie_{rx:.2f}_{wy:.2f}", (0.018, 0.16, 0.042), g2b(rx * 0.86, wy, -0.015), M_IRON, bevel=0.0015)
            b.add_hex_bolt(f"WebTieBoltF_{rx:.2f}_{wy:.2f}", 0.006, 0.010, g2b(rx * 0.86, wy, 0.075), M_BRASS)
            b.add_hex_bolt(f"WebTieBoltR_{rx:.2f}_{wy:.2f}", 0.006, 0.010, g2b(rx * 0.86, wy, -0.105), M_BRASS)
        for lx_s in (-1.0, 1.0):
            b.add_hex_bolt(f"CornerBraceBolt_{rx:.2f}_{lx_s:.0f}", 0.007, 0.012, g2b(rx * 0.86 + lx_s * 0.028, 1.46, -0.015), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    # 2. Riveted Header Beam + Crossbar + Lifting Shackle + Serial Boss
    b.add_box("HeaderBeam", (0.48, 0.080, 0.105), g2b(0.0, 1.49, -0.015), M_DARK, bevel=0.003)
    b.add_box("HeaderEndPlateL", (0.016, 0.105, 0.13), g2b(-0.245, 1.49, -0.015), M_IRON, bevel=0.002)
    b.add_box("HeaderEndPlateR", (0.016, 0.105, 0.13), g2b(0.245, 1.49, -0.015), M_IRON, bevel=0.002)
    b.add_box("HeaderSerialPlate", (0.18, 0.010, 0.055), g2b(0.0, 1.49, 0.029), M_STEEL, bevel=0.001)
    b.add_tube_ring("HeaderLiftLug", 0.036, 0.018, 0.022, g2b(0.0, 1.565, -0.015), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), segs=20)
    for hx in (-0.18, -0.10, 0.10, 0.18):
        b.add_hex_bolt(f"HeaderBolt_{hx:.2f}", 0.006, 0.010, g2b(hx, 1.49, 0.030), M_BRASS)
    for sx_p in (-0.075, 0.075):
        for sy_p in (-0.018, 0.018):
            b.add_hex_bolt(f"SerialRivet_{sx_p:.3f}_{sy_p:.3f}", 0.0035, 0.006, g2b(sx_p, 1.49 + sy_p, 0.035), M_BRASS)
    for lx_c in (-0.18, 0.0, 0.18):
        b.add_hex_bolt(f"LowerCrossBolt_{lx_c:.2f}", 0.006, 0.010, g2b(lx_c, 0.155, 0.068), M_BRASS)

    # 3. Lower Crossbar + Tip Drip Cup (at Godot (0.0, 0.197, 0.08) so world Y = 0.205 above pad!)
    b.add_box("LowerCrossBeam", (0.46, 0.090, 0.056), g2b(0.0, 0.155, 0.02), M_DARK, bevel=0.002)
    b.add_box("TipCupArm", (0.115, 0.145, 0.036), g2b(0.0, 0.175, 0.05), M_DARK, bevel=0.002)
    profile_cup = [
        (0.038, -0.024),
        (0.054, -0.024),
        (0.054, 0.022),
        (0.042, 0.022),
        (0.040, -0.012),
        (0.002, -0.012),
    ]
    b.add_lathe_profile("TipDripCup", profile_cup, g2b(0.0, 0.197, 0.08), M_IRON, segs=32, cap_bottom=True, cap_top=True)
    b.add_hex_bolt("TipCupDrainPlug", 0.009, 0.012, g2b(0.0, 0.165, 0.08), M_BRASS, rot=(0.0, 0.0, 0.0))

    # 4. Waist (Y=0.892) & Upper (Y=1.272) Open-Front U-Cradle Yokes holding T-Bar Wrench at Z=+0.08 (gap +-0.034 clear!)
    for ctag, cy in (("Waist", 0.892), ("Upper", 1.272)):
        b.add_box(f"CradleCross_{ctag}", (0.45, 0.064, 0.054), g2b(0.0, cy, 0.0), M_DARK, bevel=0.002)
        b.add_box(f"CradleYokeBack_{ctag}", (0.104, 0.044, 0.058), g2b(0.0, cy, 0.036), M_YELLOW, bevel=0.002)
        b.add_box(f"CradleBackLiner_{ctag}", (0.062, 0.012, 0.052), g2b(0.0, cy, 0.056), M_RUBBER, bevel=0.001)
        for sx in (-1.0, 1.0):
            ptag = "L" if sx < 0.0 else "R"
            b.add_box(f"CradleGusset_{ctag}_{ptag}", (0.024, 0.065, 0.042), g2b(sx * 0.18, cy - 0.035, 0.0), M_IRON, bevel=0.0015)
            b.add_box(f"CradleProng_{ctag}_{ptag}", (0.020, 0.100, 0.046), g2b(sx * 0.036, cy, 0.082), M_YELLOW, bevel=0.002)
            b.add_box(f"CradleProngLiner_{ctag}_{ptag}", (0.006, 0.086, 0.042), g2b(sx * 0.024, cy, 0.082), M_RUBBER, bevel=0.0008)
            b.add_cyl(f"CradleTipPin_{ctag}_{ptag}", 0.008, 0.048, g2b(sx * 0.036, cy, 0.128), M_STEEL, verts=12)
            b.add_hex_bolt(f"CradleMountBolt_{ctag}_{ptag}", 0.007, 0.012, g2b(sx * 0.18, cy, 0.036), M_BRASS)

    out_path = os.path.join(OUT_DIR, "soviet_wrench_aframe_rack.glb")
    return b.finalize_and_export(out_path, "SovietWrenchAFrameRack", cube_size=0.35)


def main():
    print("=== FORGING SECTOR 84 REACTOR HALL HERO PROPS KIT (BLENDER 5.3) ===")
    results = [
        build_tk6_transport_cask_flatcar(),
        build_mobile_decon_cart(),
        build_pool_dosimeter_pedestal(),
        build_booth_mimic_board(),
        build_operator_swivel_chair(),
        build_wrench_aframe_rack(),
    ]
    print(f"=== COMPLETE: {len(results)} GLB ASSEMBLIES VERIFIED ===")


if __name__ == "__main__":
    main()
