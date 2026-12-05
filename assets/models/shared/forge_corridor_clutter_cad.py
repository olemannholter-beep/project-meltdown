"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Corridor Clutter & Wall Props (6 GLB Assemblies).

Exports SIX museum-grade 80-120+ part 1984 Soviet hard-surface CAD .glb assemblies
under res://assets/models/shared/:
  1. soviet_decon_bucket_mop.glb       (base at Godot Y = 0.0)
  2. soviet_decon_bench.glb            (base at Godot Y = 0.0, Z = +-0.66m, X = +-0.20m)
  3. soviet_first_aid_aptechka.glb     (wall-mounted: back FLUSH at Godot Z = 0.0, front +Z)
  4. soviet_breaker_cabinet_sho4.glb   (wall-mounted: back FLUSH at Godot Z = 0.0, front +Z)
  5. soviet_bulkhead_cage_lamp.glb     (wall-mounted: back FLUSH at Godot Z = 0.0, front +Z)
  6. soviet_lead_sample_crates.glb     (base at Godot Y = 0.0)

Coordinate Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  - Floor-standing assets: Blender Z = 0.0 -> Godot Y = 0.0 (all geometry Z >= 0.0).
  - Wall-mounted assets:   Blender Y = 0.0 -> Godot Z = 0.0 (all geometry Y <= 0.0, front -Y -> Godot +Z),
                           centered horizontally X = 0.0 and vertically Blender Z = 0.0 -> Godot Y = 0.0.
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

    def add_hex_bolt(self, name, radius, height, loc, mat, rot=(math.pi * 0.5, 0.0, 0.0), parent=None):
        return self.add_cyl(name, radius, height, loc, mat, rot=rot, verts=6, parent=parent, bevel=0.0006)

    def add_lathe_profile(self, name, profile_rz, loc, mat, rot=(0.0, 0.0, 0.0), segs=36, cap_bottom=True, cap_top=True, closed_profile=False, parent=None):
        """Lathe a list of (radius, z) pairs around local Z axis."""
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

    def add_fluted_collar(self, name, r_base, r_flute_amp, flute_count, depth, loc, mat, rot=(0.0, 0.0, 0.0), segs_per_flute=3, parent=None):
        segs = flute_count * segs_per_flute
        hz = depth * 0.5
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        z_levels = [-hz, -hz + 0.002, hz - 0.002, hz]
        r_scales = [0.95, 1.0, 0.99, 0.92]
        rings = []
        for zi, z in enumerate(z_levels):
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                flute = math.cos(a * flute_count)
                r = (r_base + r_flute_amp * flute * (1.0 if 1 <= zi <= 2 else 0.3)) * r_scales[zi]
                ring.append(bm.verts.new(Vector((math.cos(a) * r, math.sin(a) * r, z))))
            rings.append(ring)
        for ri in range(len(rings) - 1):
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
        bm.faces.new(list(reversed(rings[0])))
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

    def _collect_mesh_descendants(self, parent_obj):
        out = []
        for ch in parent_obj.children:
            if ch.type == "MESH":
                out.append(ch)
            out.extend(self._collect_mesh_descendants(ch))
        return out

    def _join_objects(self, objs, target_name):
        if not objs:
            return None
        bpy.context.view_layer.update()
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
        joined.name = target_name
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        joined.parent = self.root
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

        # Batch static meshes cleanly by material slot name (1 mesh per slot)
        bpy.context.view_layer.update()
        all_meshes = self._collect_mesh_descendants(self.root)
        by_mat = {}
        for obj in all_meshes:
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_mat.setdefault(mname, []).append(obj)
        for mname, objs in by_mat.items():
            self._join_objects(objs, f"{prefix}_{mname}")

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
    return {
        "parts": part_count,
        "meshes": len(meshes),
        "verts": total_verts,
        "bb_min": bb_min,
        "bb_max": bb_max,
        "size": size,
        "slots": mat_names,
    }


# ==============================================================================
# ASSET 1: SOVIET DECON BUCKET, T-BAR MOP (ШВАБРА), WET RAG & DECON TIN
# ==============================================================================
def build_decon_bucket_mop():
    b = CADBuilder("SovietDeconBucketMop")

    M_GALV = b.make_mat("galvanized_steel", (0.56, 0.59, 0.61, 1.0), 0.82, 0.40)
    M_WOOD = b.make_mat("wood_aged", (0.34, 0.24, 0.14, 1.0), 0.02, 0.78)
    M_CANVAS = b.make_mat("canvas_wet", (0.28, 0.25, 0.19, 1.0), 0.02, 0.68)
    M_WATER = b.make_mat("water_murky", (0.14, 0.19, 0.15, 0.88), 0.04, 0.12, alpha=0.88)
    M_IRON = b.make_mat("cast_iron", (0.12, 0.13, 0.135, 1.0), 0.78, 0.56)
    M_TIN = b.make_mat("enamel_tin", (0.18, 0.30, 0.26, 1.0), 0.28, 0.42)

    # ------------------------------------------------------------------
    # 1. TAPERED GALVANIZED SHEET-STEEL BUCKET (~0.30m H, bot R=0.12m, top R=0.165m)
    # ------------------------------------------------------------------
    # Hollow double-walled closed lathe profile (outer wall + rolled rim + inner wall + bottom chime)
    def bucket_r(z):
        t = max(0.0, min(1.0, z / 0.30))
        return 0.120 + (0.165 - 0.120) * t

    profile = [
        # Bottom recessed pan underside -> outer chime foot ring (Z=0.0)
        (0.002, 0.012),
        (0.114, 0.012),
        (0.118, 0.000),
        (0.123, 0.000),
        (0.123, 0.014),
    ]
    # Outer wall with 3 pressed circumferential stiffening beads
    z_steps = [
        (0.030, 0.0), (0.068, 0.0), (0.073, 0.0038), (0.078, 0.0042), (0.083, 0.0038), (0.088, 0.0),
        (0.146, 0.0), (0.151, 0.0038), (0.156, 0.0042), (0.161, 0.0038), (0.166, 0.0),
        (0.226, 0.0), (0.231, 0.0038), (0.236, 0.0042), (0.241, 0.0038), (0.246, 0.0),
        (0.290, 0.0),
    ]
    for zs, dr in z_steps:
        profile.append((bucket_r(zs) + dr, zs))
    # Rolled wire-beaded top rim
    profile.extend([
        (0.169, 0.296),
        (0.171, 0.300),
        (0.168, 0.304),
        (0.163, 0.303),
        (0.161, 0.298),
        # Inner wall down to inner bottom pan
        (0.157, 0.240),
        (0.144, 0.150),
        (0.130, 0.070),
        (0.117, 0.017),
        (0.002, 0.017),
    ])
    b.add_lathe_profile("Bucket_GalvShell", profile, (0.0, 0.0, 0.0), M_GALV, segs=40, cap_bottom=True, cap_top=True)

    # Welded vertical folded lock-seam strip along +Y side + 10 spot-weld rivets
    seam_pts = []
    for i in range(11):
        zf = 0.020 + i * 0.0265
        rf = bucket_r(zf) + 0.0025
        seam_pts.append((0.0, rf, zf))
        b.add_cyl(f"Bucket_SeamRivet_{i}", 0.0024, 0.003, (0.0, rf + 0.0018, zf), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)
    b.add_swept_tube("Bucket_VerticalLockSeam", seam_pts, 0.0032, M_GALV, sides=8, scale_xy=(1.5, 0.6))

    # 2 Riveted Side Bail-Ears (at X = +-0.162, Z = 0.278)
    for sx in (-1.0, 1.0):
        ear_x = sx * (bucket_r(0.275) + 0.002)
        b.add_box(f"Bucket_BailEarPlate_{sx:.0f}", (0.005, 0.036, 0.034), (ear_x, 0.0, 0.272), M_GALV, rot=(0.0, sx * math.radians(-8.5), 0.0), bevel=0.0012)
        b.add_tube_ring(f"Bucket_BailEarEye_{sx:.0f}", 0.011, 0.0055, 0.006, (ear_x + sx * 0.005, 0.0, 0.296), M_GALV, rot=(0.0, math.pi * 0.5, 0.0), segs=24, bevel=0.0005)
        for ry in (-0.011, 0.011):
            for rz in (0.264, 0.280):
                b.add_cyl(
                    f"Bucket_EarRivet_{sx:.0f}_{ry:.3f}_{rz:.3f}",
                    0.0028,
                    0.005,
                    (ear_x + sx * 0.0035, ry, rz),
                    M_IRON,
                    rot=(0.0, math.pi * 0.5, 0.0),
                    verts=14,
                    bevel=0.0004,
                )

    # Bent Steel Wire Bail Handle resting draped forward (-Y) over bucket rim + turned wooden grip
    bail_pts = []
    n_bail = 32
    tilt_ang = math.radians(68.0)  # draped forward toward -Y
    bail_r = 0.186
    for i in range(n_bail + 1):
        t = i / float(n_bail)
        ang = math.pi * t  # 0 at +X, pi at -X
        lx = math.cos(ang) * bail_r
        # Slight pinch near ears
        if t < 0.08 or t > 0.92:
            lx = math.copysign(0.168 + abs(lx - math.copysign(0.168, lx)) * 0.5, lx)
        arch = math.sin(ang) * 0.195
        ly = -math.sin(tilt_ang) * arch
        lz = 0.296 + math.cos(tilt_ang) * arch
        bail_pts.append((lx, ly, lz))
    b.add_swept_tube("Bucket_WireBail", bail_pts, 0.0034, M_IRON, sides=16)

    # Wire end-hook coils at each bail ear
    for sx in (-1.0, 1.0):
        b.add_tube_ring(f"Bucket_BailHookCoil_{sx:.0f}", 0.0075, 0.0040, 0.007, (sx * 0.172, 0.0, 0.296), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), segs=20, bevel=0.0004)

    # Turned wooden bail grip centered at apex of bail (X=0, Y=-0.181, Z=0.369)
    grip_y = -math.sin(tilt_ang) * 0.195
    grip_z = 0.296 + math.cos(tilt_ang) * 0.195
    grip_prof = [
        (0.0065, -0.046), (0.0095, -0.044), (0.0115, -0.036), (0.0138, -0.018),
        (0.0145, 0.0), (0.0138, 0.018), (0.0115, 0.036), (0.0095, 0.044), (0.0065, 0.046),
    ]
    b.add_lathe_profile("Bucket_WoodenBailGrip", grip_prof, (0.0, grip_y, grip_z), M_WOOD, rot=(0.0, math.pi * 0.5, 0.0), segs=32)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"Bucket_GripFerrule_{sx:.0f}", 0.0096, 0.006, (sx * 0.044, grip_y, grip_z), M_GALV, rot=(0.0, math.pi * 0.5, 0.0), verts=24, bevel=0.0004)

    # Inner Murky Water Surface Disk at Z = 0.21m with gentle ripple profile
    w_r = bucket_r(0.21) - 0.0045
    water_prof = [
        (0.002, 0.209),
        (0.025, 0.2115),
        (0.055, 0.2092),
        (0.090, 0.2110),
        (0.125, 0.2096),
        (w_r, 0.2125),
        (w_r, 0.204),
        (0.002, 0.204),
    ]
    b.add_lathe_profile("Bucket_MurkyWater", water_prof, (0.0, 0.0, 0.0), M_WATER, segs=40)

    # ------------------------------------------------------------------
    # 2. SOVIET WOODEN T-BAR MOP (ШВАБРА, ~1.42m long) ANGLED IN BUCKET
    # ------------------------------------------------------------------
    mop_pivot = bpy.data.objects.new("Mop_AssemblyPivot", None)
    b.col.objects.link(mop_pivot)
    mop_pivot.parent = b.root
    # Rest bottom near (-0.045, 0.025, 0.065), lean shaft up and toward (+0.115, 0.08, 0.30) resting on rim
    mop_pivot.location = Vector((-0.035, 0.015, 0.072))
    mop_pivot.rotation_euler = Euler((math.radians(-8.0), math.radians(17.5), math.radians(14.0)), "XYZ")

    # Main turned wooden handle (~1.36m long along local +Z)
    handle_prof = [
        (0.0145, 0.0),
        (0.0148, 0.14),
        (0.0142, 0.50),
        (0.0138, 1.05),
        (0.0146, 1.32),
        (0.0130, 1.355),
        (0.0060, 1.365),
    ]
    b.add_lathe_profile("Mop_WoodHandle", handle_prof, (0.0, 0.0, 0.0), M_WOOD, segs=32, parent=mop_pivot)
    # Top metal hanging ferrule + wire hang loop
    b.add_cyl("Mop_TopFerrule", 0.0152, 0.024, (0.0, 0.0, 1.335), M_GALV, verts=28, parent=mop_pivot, bevel=0.0008)
    b.add_tube_ring("Mop_HangLoop", 0.011, 0.0075, 0.004, (0.0, 0.0, 1.372), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), segs=24, parent=mop_pivot, bevel=0.0004)
    # Lower iron reinforcement sleeve + 2 clamp bolts
    b.add_cyl("Mop_LowerCollar", 0.0172, 0.046, (0.0, 0.0, 0.055), M_IRON, verts=28, parent=mop_pivot, bevel=0.0010)
    for bz in (0.044, 0.066):
        b.add_hex_bolt(f"Mop_CollarBolt_{bz:.3f}", 0.0045, 0.040, (0.0, 0.0, bz), M_GALV, rot=(math.pi * 0.5, 0.0, 0.0), parent=mop_pivot)

    # Beveled Wooden T-Bar Crosshead (0.28m wide, fits cleanly inside/across lower bucket)
    b.add_box("Mop_CrossheadBeam", (0.230, 0.036, 0.034), (0.0, 0.0, -0.012), M_WOOD, parent=mop_pivot, bevel=0.0040, segments=2)
    # Chamfered end-caps & scrubbing ribs on crosshead underside
    for sx in (-1.0, 1.0):
        b.add_box(f"Mop_CrossheadCap_{sx:.0f}", (0.010, 0.038, 0.036), (sx * 0.116, 0.0, -0.012), M_IRON, parent=mop_pivot, bevel=0.0012)
        # Angled steel brace strut from handle collar to crosshead
        b.add_box(
            f"Mop_BraceStrut_{sx:.0f}",
            (0.008, 0.014, 0.115),
            (sx * 0.044, 0.0, 0.044),
            M_IRON,
            rot=(0.0, sx * math.radians(36.0), 0.0),
            parent=mop_pivot,
            bevel=0.0008,
        )
        b.add_hex_bolt(f"Mop_BraceBoltTop_{sx:.0f}", 0.004, 0.018, (sx * 0.016, 0.0, 0.088), M_GALV, rot=(math.pi * 0.5, 0.0, 0.0), parent=mop_pivot)
        b.add_hex_bolt(f"Mop_BraceBoltBot_{sx:.0f}", 0.004, 0.018, (sx * 0.072, 0.0, 0.005), M_GALV, rot=(math.pi * 0.5, 0.0, 0.0), parent=mop_pivot)
    for ri in range(5):
        ry = -0.012 + ri * 0.006
        b.add_box(f"Mop_ScrubRib_{ri}", (0.212, 0.003, 0.004), (0.0, ry, -0.030), M_WOOD, parent=mop_pivot, bevel=0.0004)

    # ------------------------------------------------------------------
    # 3. SCULPTED DRAPED FOLDED WET BURLAP / CANVAS FLOOR RAG (ТРЯПКА)
    # ------------------------------------------------------------------
    # Draped heavily over the bucket rim on the -X / -Y quadrant, dipping into the water inside
    rag_mesh = bpy.data.meshes.new("Bucket_WetCanvasRag")
    bm = bmesh.new()
    nu, nv = 22, 18  # u along arch (inner water -> over rim -> outer drape), v along rim arc
    rgrid = []
    thickness = 0.0065
    for layer in (0, 1):
        lgrid = []
        for iv in range(nv + 1):
            vt = iv / float(nv)
            theta = math.radians(175.0 + vt * 82.0)  # -X to -Y side of rim
            row = []
            for iu in range(nu + 1):
                ut = iu / float(nu)
                # Fold waves
                fold = math.sin(vt * math.pi * 5.0 + ut * 2.2) * 0.0085 * math.sin(ut * math.pi)
                fold2 = math.cos(vt * math.pi * 9.0) * 0.0035 * (0.3 + 0.7 * ut)
                if ut < 0.38:
                    # Inside bucket rising from water (Z=0.195) to rim (Z=0.308)
                    lt = ut / 0.38
                    z = 0.195 + lt * 0.113
                    rad = bucket_r(min(z, 0.30)) - 0.018 + lt * 0.016 + fold * 0.6
                elif ut < 0.52:
                    # Arching over rolled rim
                    lt = (ut - 0.38) / 0.14
                    ang_arch = lt * math.pi
                    rad = 0.166 + math.sin(ang_arch) * 0.006 + (lt - 0.5) * 0.018
                    z = 0.305 + math.sin(ang_arch) * 0.010 + abs(fold) * 0.3
                else:
                    # Hanging down outside bucket to Z=0.095 with gravity pleats
                    lt = (ut - 0.52) / 0.48
                    z = 0.302 - lt * 0.205
                    # Slight flared irregular hemline
                    hem_drop = math.sin(vt * math.pi * 3.0) * 0.018 * lt
                    z -= hem_drop
                    rad = bucket_r(max(0.05, z)) + 0.012 + lt * 0.014 + fold + fold2
                off = layer * thickness
                px = math.cos(theta) * (rad + off)
                py = math.sin(theta) * (rad + off)
                pz = z + (off * 0.5 if 0.36 < ut < 0.54 else 0.0)
                row.append(bm.verts.new(Vector((px, py, pz))))
            lgrid.append(row)
        rgrid.append(lgrid)

    # Top & bottom sheets + stitched perimeter edges
    for iv in range(nv):
        for iu in range(nu):
            bm.faces.new((rgrid[1][iv][iu], rgrid[1][iv][iu + 1], rgrid[1][iv + 1][iu + 1], rgrid[1][iv + 1][iu]))
            bm.faces.new((rgrid[0][iv][iu], rgrid[0][iv + 1][iu], rgrid[0][iv + 1][iu + 1], rgrid[0][iv][iu + 1]))
    for iu in range(nu):
        bm.faces.new((rgrid[0][0][iu], rgrid[0][0][iu + 1], rgrid[1][0][iu + 1], rgrid[1][0][iu]))
        bm.faces.new((rgrid[0][nv][iu + 1], rgrid[0][nv][iu], rgrid[1][nv][iu], rgrid[1][nv][iu + 1]))
    for iv in range(nv):
        bm.faces.new((rgrid[0][iv + 1][0], rgrid[0][iv][0], rgrid[1][iv][0], rgrid[1][iv + 1][0]))
        bm.faces.new((rgrid[0][iv][nu], rgrid[0][iv + 1][nu], rgrid[1][iv + 1][nu], rgrid[1][iv][nu]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(rag_mesh)
    bm.free()
    rag_obj = bpy.data.objects.new("Bucket_WetCanvasRag", rag_mesh)
    b.col.objects.link(rag_obj)
    rag_obj.parent = b.root
    b.finalize_obj(rag_obj, M_CANVAS, bevel_width=0.0)

    # Second wet rag folded around the mop crosshead inside the bucket
    b.add_box("Mop_CrossheadRagWrap", (0.244, 0.052, 0.046), (0.0, 0.0, -0.015), M_CANVAS, parent=mop_pivot, bevel=0.008, segments=3)
    for fi in range(6):
        fx = -0.095 + fi * 0.038
        b.add_box(f"Mop_RagFoldPleat_{fi}", (0.022, 0.058, 0.012), (fx, 0.0, -0.034), M_CANVAS, rot=(0.0, 0.0, math.radians((fi - 2.5) * 6.0)), parent=mop_pivot, bevel=0.003)

    # ------------------------------------------------------------------
    # 4. EMBOSSED SOVIET DECON DETERGENT TIN + WOODEN SCRUB BRUSH BESIDE BASE
    # ------------------------------------------------------------------
    tin_x, tin_y = 0.235, -0.095
    tin_prof = [
        (0.054, 0.000), (0.056, 0.004), (0.054, 0.008),
        (0.054, 0.038), (0.0565, 0.042), (0.054, 0.046),
        (0.054, 0.088), (0.0565, 0.092), (0.054, 0.096),
        (0.054, 0.138), (0.0565, 0.142), (0.054, 0.146),
        (0.054, 0.164), (0.0565, 0.168), (0.053, 0.172),
        (0.046, 0.172), (0.046, 0.167), (0.002, 0.167),
    ]
    b.add_lathe_profile("DeconTin_Body", tin_prof, (tin_x, tin_y, 0.0), M_TIN, segs=36)
    # Recessed pry-lid + ribbed screw cap + pouring spout collar
    b.add_cyl("DeconTin_LidDisk", 0.0455, 0.005, (tin_x, tin_y, 0.170), M_GALV, verts=32, bevel=0.0008)
    b.add_fluted_collar("DeconTin_ScrewCap", 0.016, 0.0014, 18, 0.014, (tin_x + 0.016, tin_y - 0.010, 0.178), M_IRON)
    b.add_cyl("DeconTin_VentPlug", 0.006, 0.007, (tin_x - 0.022, tin_y + 0.012, 0.174), M_IRON, verts=16, bevel=0.0004)
    # Embossed galvanized label band + 4 rivets
    b.add_tube_ring("DeconTin_LabelBand", 0.0558, 0.0535, 0.052, (tin_x, tin_y, 0.092), M_GALV, segs=36, bevel=0.0005)
    for ai in range(4):
        ang = math.radians(-110.0 + ai * 28.0)
        b.add_cyl(
            f"DeconTin_BandRivet_{ai}",
            0.0020,
            0.003,
            (tin_x + math.cos(ang) * 0.056, tin_y + math.sin(ang) * 0.056, 0.092 + (0.016 if ai % 2 == 0 else -0.016)),
            M_IRON,
            rot=(0.0, math.pi * 0.5, ang),
            verts=10,
            bevel=0.0002,
        )
    # Small wooden scrub brush resting beside the tin (Z = 0.0)
    br_x, br_y = 0.165, -0.205
    br_rot = (0.0, 0.0, math.radians(-28.0))
    b.add_box("ScrubBrush_WoodBlock", (0.135, 0.052, 0.018), (br_x, br_y, 0.026), M_WOOD, rot=br_rot, bevel=0.0040, segments=2)
    b.add_box("ScrubBrush_GripRail", (0.095, 0.022, 0.012), (br_x, br_y, 0.040), M_WOOD, rot=br_rot, bevel=0.0030, segments=2)
    cos_b, sin_b = math.cos(br_rot[2]), math.sin(br_rot[2])
    for ix in range(5):
        for iy in range(2):
            lx = -0.048 + ix * 0.024
            ly = -0.013 + iy * 0.026
            wx = br_x + lx * cos_b - ly * sin_b
            wy = br_y + lx * sin_b + ly * cos_b
            b.add_cone(f"ScrubBrush_Tuft_{ix}_{iy}", 0.0095, 0.0075, 0.018, (wx, wy, 0.010), M_CANVAS, verts=12, bevel=0.0004)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_decon_bucket_mop.glb"), "DeconBucketMop", cube_size=0.35)


# ==============================================================================
# ASSET 2: SOVIET DECON BENCH + 2 PAIRS OF SCULPTED RUBBER OVERBOOTS (КАЛОШИ)
# ==============================================================================
def build_decon_bench():
    b = CADBuilder("SovietDeconBench")

    M_STEEL = b.make_mat("dark_steel", (0.14, 0.16, 0.165, 1.0), 0.80, 0.48)
    M_PINE = b.make_mat("wood_pine", (0.46, 0.34, 0.21, 1.0), 0.02, 0.74)
    M_GALV = b.make_mat("galvanized_steel", (0.56, 0.59, 0.61, 1.0), 0.82, 0.40)
    M_BOOT = b.make_mat("rubber_boot", (0.055, 0.060, 0.058, 1.0), 0.04, 0.52)
    M_IRON = b.make_mat("cast_iron", (0.11, 0.115, 0.12, 1.0), 0.82, 0.54)

    # Dimensions: Length along Blender Y = +-0.66m (Godot Z = +-0.66m),
    #             Depth along Blender X = +-0.20m (Godot X = +-0.20m),
    #             Base at Blender Z = 0.0 (Godot Y = 0.0).

    # ------------------------------------------------------------------
    # 1. HEAVY BOLTED SOVIET ANGLE-STEEL LEG FRAME (3 H-FRAMES)
    # ------------------------------------------------------------------
    frame_ys = (-0.56, 0.0, 0.56)
    leg_h = 0.422
    rack_z = 0.128
    for fi, fy in enumerate(frame_ys):
        # 2 vertical angle-steel legs per frame (L-profile = 2 flanges each)
        for sx in (-1.0, 1.0):
            lx = sx * 0.162
            b.add_box(f"Bench_LegWebX_{fi}_{sx:.0f}", (0.032, 0.006, leg_h), (lx - sx * 0.012, fy, leg_h * 0.5 + 0.008), M_STEEL, bevel=0.0010)
            b.add_box(f"Bench_LegWebY_{fi}_{sx:.0f}", (0.006, 0.032, leg_h), (lx, fy, leg_h * 0.5 + 0.008), M_STEEL, bevel=0.0010)
            # Bolted floor footpad + 2 hex anchor bolts + washers
            b.add_box(f"Bench_Footpad_{fi}_{sx:.0f}", (0.064, 0.064, 0.008), (lx - sx * 0.006, fy, 0.004), M_IRON, bevel=0.0014)
            for by in (-0.020, 0.020):
                b.add_hex_bolt(f"Bench_FootBolt_{fi}_{sx:.0f}_{by:.2f}", 0.0065, 0.009, (lx - sx * 0.006, fy + by, 0.0125), M_IRON, rot=(0.0, 0.0, 0.0))
        # Top seat crossbar & lower boot-rack crossbar
        b.add_box(f"Bench_TopCrossbar_{fi}", (0.352, 0.030, 0.026), (0.0, fy, leg_h - 0.005), M_STEEL, bevel=0.0016)
        b.add_box(f"Bench_LowCrossbar_{fi}", (0.336, 0.024, 0.022), (0.0, fy, rack_z), M_STEEL, bevel=0.0014)
        # Corner gusset plates (4 per frame = 12 gussets)
        for sx in (-1.0, 1.0):
            b.add_box(f"Bench_TopGusset_{fi}_{sx:.0f}", (0.048, 0.008, 0.048), (sx * 0.132, fy, leg_h - 0.034), M_STEEL, rot=(0.0, sx * math.radians(45.0), 0.0), bevel=0.0012)
            b.add_box(f"Bench_LowGusset_{fi}_{sx:.0f}", (0.036, 0.008, 0.036), (sx * 0.136, fy, rack_z - 0.024), M_STEEL, rot=(0.0, sx * math.radians(45.0), 0.0), bevel=0.0010)

    # Longitudinal upper stringers & lower boot-rack perimeter rails
    for sx in (-1.0, 1.0):
        b.add_box(f"Bench_UpperStringer_{sx:.0f}", (0.022, 1.18, 0.028), (sx * 0.148, 0.0, leg_h - 0.006), M_STEEL, bevel=0.0016)
        b.add_box(f"Bench_RackRail_{sx:.0f}", (0.018, 1.15, 0.022), (sx * 0.156, 0.0, rack_z + 0.006), M_STEEL, bevel=0.0014)

    # ------------------------------------------------------------------
    # 2. THREE CHAMFERED WEATHERED PINE SEAT PLANKS + 18 CARRIAGE BOLTS
    # ------------------------------------------------------------------
    plank_xs = (-0.132, 0.0, 0.132)
    plank_z = leg_h + 0.023  # top surface at Z = 0.460m
    for pi, px in enumerate(plank_xs):
        b.add_box(f"Bench_PinePlank_{pi}", (0.118, 1.320, 0.030), (px, 0.0, plank_z), M_PINE, bevel=0.0038, segments=2)
        # End-grain steel anti-split bands
        for sy in (-1.0, 1.0):
            b.add_box(f"Bench_PlankEndBand_{pi}_{sy:.0f}", (0.120, 0.008, 0.016), (px, sy * 0.654, plank_z), M_IRON, bevel=0.0008)
        # Recessed carriage bolt heads at each of the 3 crossframes
        for fi, fy in enumerate(frame_ys):
            for bx in (-0.032, 0.032):
                b.add_cyl(f"Bench_CarriageBolt_{pi}_{fi}_{bx:.2f}", 0.0072, 0.0045, (px + bx, fy, plank_z + 0.016), M_IRON, verts=16, bevel=0.0012)

    # ------------------------------------------------------------------
    # 3. SLATTED GALVANIZED STEEL LOWER BOOT-RACK TRAY
    # ------------------------------------------------------------------
    tray_z = rack_z + 0.016
    # Perimeter galvanized drip lip
    for sy in (-1.0, 1.0):
        b.add_box(f"Bench_TrayEndLip_{sy:.0f}", (0.314, 0.012, 0.020), (0.0, sy * 0.562, tray_z + 0.004), M_GALV, bevel=0.0012)
    for si in range(6):
        sx_pos = -0.125 + si * 0.050
        b.add_box(f"Bench_GalvSlat_{si}", (0.034, 1.124, 0.007), (sx_pos, 0.0, tray_z), M_GALV, bevel=0.0010)

    # ------------------------------------------------------------------
    # 4. TWO PAIRS (4 BOOTS) OF SCULPTED 1984 SOVIET RUBBER OVERBOOTS
    # ------------------------------------------------------------------
    def add_rubber_overboot(tag, cx, cy, base_z, yaw_deg, mirror_side=1.0):
        bp = bpy.data.objects.new(f"BootPivot_{tag}", None)
        b.col.objects.link(bp)
        bp.parent = b.root
        bp.location = Vector((cx, cy, base_z))
        bp.rotation_euler = Euler((0.0, 0.0, math.radians(yaw_deg)), "XYZ")

        # 1) Sculpted Contoured Rubber Sole + Heel Block (foot along +X: heel X=-0.12, toe X=+0.15)
        sole_mesh = bpy.data.meshes.new(f"Boot_{tag}_Sole")
        bm = bmesh.new()
        # Oval-kidney footprint with 28 perimeter points
        n_ring = 28
        bot_ring = []
        top_ring = []
        for i in range(n_ring):
            a = 2.0 * math.pi * i / n_ring
            ca, sa = math.cos(a), math.sin(a)
            # Lengthwise X: [-0.115, +0.148]
            fx = 0.016 + ca * 0.132
            # Widthwise Y: wider at forefoot (+X), narrower at arch/heel
            half_w = 0.044 + 0.011 * max(0.0, ca) - 0.006 * math.exp(-((ca + 0.15) * 3.0) ** 2)
            fy = sa * half_w + mirror_side * 0.004 * max(0.0, ca)
            # Slight upward toe-spring at front
            z_lift = 0.009 * max(0.0, (fx - 0.085) / 0.065) ** 2
            bot_ring.append(bm.verts.new(Vector((fx, fy, 0.004 + z_lift))))
            top_ring.append(bm.verts.new(Vector((fx * 0.98, fy * 0.96, 0.022 + z_lift))))
        for i in range(n_ring):
            ni = (i + 1) % n_ring
            bm.faces.new((bot_ring[i], bot_ring[ni], top_ring[ni], top_ring[i]))
        bm.faces.new(list(reversed(bot_ring)))
        bm.faces.new(top_ring)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(sole_mesh)
        bm.free()
        sole_obj = bpy.data.objects.new(f"Boot_{tag}_Sole", sole_mesh)
        b.col.objects.link(sole_obj)
        sole_obj.parent = bp
        b.finalize_obj(sole_obj, M_BOOT, bevel_width=0.0015, segments=2)

        # Ridged sole tread bars + heel lug
        b.add_box(f"Boot_{tag}_HeelLug", (0.066, 0.072, 0.012), (-0.076, 0.0, 0.006), M_BOOT, parent=bp, bevel=0.0020)
        for ti in range(4):
            tx = 0.010 + ti * 0.026
            b.add_box(f"Boot_{tag}_TreadLug_{ti}", (0.012, 0.078 - ti * 0.006, 0.006), (tx, 0.0, 0.003), M_BOOT, parent=bp, bevel=0.0012)

        # 2) Sculpted Vamp / Rounded Toe Cap + Contoured Calf Shaft (lofted 32-seg mesh)
        upper_mesh = bpy.data.meshes.new(f"Boot_{tag}_Upper")
        bm = bmesh.new()
        segs = 32
        # Cross-section rings from lower foot collar (Z=0.018) up to top calf cuff (Z=0.255)
        levels = [
            # (z, x_front, x_back, half_y, toe_pitch_drop)
            (0.018,  0.144, -0.112, 0.052, 0.000),
            (0.044,  0.138, -0.108, 0.050, 0.000),
            (0.072,  0.092, -0.102, 0.047, 0.000),
            (0.105,  0.036, -0.092, 0.045, 0.000),
            (0.145,  0.028, -0.088, 0.046, 0.000),
            (0.195,  0.032, -0.090, 0.050, 0.000),
            (0.242,  0.038, -0.094, 0.055, 0.000),
            (0.254,  0.041, -0.097, 0.058, 0.000),  # rolled top lip outer
            (0.250,  0.033, -0.089, 0.050, 0.000),  # inner cuff rim
            (0.180,  0.022, -0.080, 0.042, 0.000),  # inner dark shaft well
        ]
        rings = []
        for z, xf, xb, hy, _ in levels:
            cx_l = 0.5 * (xf + xb)
            rx_l = 0.5 * (xf - xb)
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                px = cx_l + math.cos(a) * rx_l
                py = math.sin(a) * hy
                ring.append(bm.verts.new(Vector((px, py, z))))
            rings.append(ring)
        for ri in range(len(rings) - 1):
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(upper_mesh)
        bm.free()
        up_obj = bpy.data.objects.new(f"Boot_{tag}_Upper", upper_mesh)
        b.col.objects.link(up_obj)
        up_obj.parent = bp
        b.finalize_obj(up_obj, M_BOOT, bevel_width=0.0)

        # 3) Reinforced Toe Cap Bumper + Ankle Cinch Straps & Metal Buckles
        b.add_box(f"Boot_{tag}_ToeBumper", (0.046, 0.068, 0.018), (0.122, 0.0, 0.032), M_BOOT, rot=(0.0, math.radians(18.0), 0.0), parent=bp, bevel=0.006, segments=2)
        for sz_i, strap_z in enumerate((0.128, 0.218)):
            b.add_tube_ring(f"Boot_{tag}_Strap_{sz_i}", 0.058, 0.051, 0.015, (-0.028, 0.0, strap_z), M_BOOT, segs=24, parent=bp, bevel=0.0010)
            b.add_box(f"Boot_{tag}_Buckle_{sz_i}", (0.018, 0.010, 0.020), (0.010, mirror_side * 0.054, strap_z), M_IRON, parent=bp, bevel=0.0012)

    boot_base_z = tray_z + 0.0035
    add_rubber_overboot("Pair1_L", -0.012, -0.415, boot_base_z,  6.0,  1.0)
    add_rubber_overboot("Pair1_R", -0.006, -0.255, boot_base_z, -4.0, -1.0)
    add_rubber_overboot("Pair2_L", -0.008,  0.220, boot_base_z,  3.5,  1.0)
    add_rubber_overboot("Pair2_R", -0.015,  0.385, boot_base_z, -9.0, -1.0)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_decon_bench.glb"), "DeconBench", cube_size=0.45)


# ==============================================================================
# ASSET 3: SOVIET FIRST AID CABINET (АПТЕЧКА) — WALL-MOUNTED (BACK AT Y=0.0)
# ==============================================================================
def build_first_aid_aptechka():
    b = CADBuilder("SovietFirstAidAptechka")

    M_CREAM = b.make_mat("enamel_cream", (0.83, 0.79, 0.69, 1.0), 0.06, 0.42)
    M_RED = b.make_mat("alarm_red", (0.76, 0.07, 0.06, 1.0), 0.08, 0.36)
    M_CHROME = b.make_mat("chrome", (0.76, 0.78, 0.80, 1.0), 0.92, 0.20)
    M_IRON = b.make_mat("cast_iron", (0.12, 0.13, 0.135, 1.0), 0.78, 0.54)
    M_GLASS = b.make_mat("glass_window", (0.74, 0.84, 0.80, 0.30), 0.05, 0.08, alpha=0.30)
    M_INTERIOR = b.make_mat("interior_dark", (0.06, 0.07, 0.065, 1.0), 0.15, 0.85)

    # Back FLUSH at Blender Y = 0.0 (Godot Z = 0.0), front projects toward -Y (Godot +Z).
    # Centered X = 0.0, Z = 0.0. Approx 0.36m W x 0.42m H x 0.16m D.

    # 1. Rear Wall Gasket, Bolted Perimeter Mounting Flange + 4 Mounting Ears & Hex Bolts
    b.add_box("Apt_WallGasket", (0.364, 0.004, 0.424), (0.0, -0.002, 0.0), M_IRON, bevel=0.0005)
    b.add_box("Apt_BackFlange", (0.372, 0.010, 0.432), (0.0, -0.009, 0.0), M_CREAM, bevel=0.0018)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            ex = sx * 0.194
            ez = sz * 0.178
            b.add_box(f"Apt_MountEar_{sx:.0f}_{sz:.0f}", (0.030, 0.010, 0.032), (ex, -0.007, ez), M_CREAM, bevel=0.0016)
            b.add_cyl(f"Apt_MountWasher_{sx:.0f}_{sz:.0f}", 0.0085, 0.003, (ex + sx * 0.002, -0.0135, ez), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0004)
            b.add_hex_bolt(f"Apt_MountBolt_{sx:.0f}_{sz:.0f}", 0.0062, 0.008, (ex + sx * 0.002, -0.0185, ez), M_IRON)

    # 2. Chamfered Sheet-Steel Cabinet Box (0.358W x 0.418H x 0.130D, Y=-0.012 to -0.142)
    b.add_box("Apt_CabinetBody", (0.358, 0.130, 0.418), (0.0, -0.077, 0.0), M_CREAM, bevel=0.0055, segments=3)
    # Top overhanging dust-cap flange & side stiffening ribs
    b.add_box("Apt_TopDustLip", (0.368, 0.148, 0.010), (0.0, -0.084, 0.210), M_CREAM, bevel=0.0020)
    for sx in (-1.0, 1.0):
        for rz in (-0.12, 0.0, 0.12):
            b.add_box(f"Apt_SideStiffRib_{sx:.0f}_{rz:.2f}", (0.006, 0.096, 0.010), (sx * 0.180, -0.076, rz), M_CREAM, bevel=0.0012)
    # Bottom ventilation louver slats (4)
    for vi in range(4):
        vx = -0.090 + vi * 0.060
        b.add_box(f"Apt_BotVentSlat_{vi}", (0.042, 0.016, 0.006), (vx, -0.076, -0.210), M_IRON, bevel=0.0008)

    # 3. Door Rubber Seal Gasket + 7-Knuckle Left Piano Hinge
    b.add_box("Apt_DoorGasket", (0.348, 0.006, 0.408), (0.0, -0.143, 0.0), M_IRON, bevel=0.0008)
    hinge_x = -0.178
    hinge_y = -0.148
    b.add_box("Apt_HingeLeafCabinet", (0.007, 0.016, 0.356), (hinge_x - 0.002, hinge_y + 0.008, 0.0), M_CHROME, bevel=0.0008)
    b.add_box("Apt_HingeLeafDoor", (0.014, 0.006, 0.356), (hinge_x + 0.008, hinge_y - 0.004, 0.0), M_CHROME, bevel=0.0008)
    b.add_cyl("Apt_HingePin", 0.0032, 0.364, (hinge_x - 0.004, hinge_y - 0.002, 0.0), M_IRON, verts=16, bevel=0.0004)
    for ki in range(7):
        kz = -0.150 + ki * 0.050
        b.add_cyl(f"Apt_HingeKnuckle_{ki}", 0.0062, 0.042, (hinge_x - 0.004, hinge_y - 0.002, kz), M_CHROME if ki % 2 == 0 else M_IRON, verts=20, bevel=0.0007)
    for si in range(6):
        sz = -0.145 + si * 0.058
        b.add_cyl(f"Apt_HingeScrew_{si}", 0.0032, 0.004, (hinge_x + 0.010, hinge_y - 0.008, sz), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)

    # 4. Recessed Stamped Front Door Panel (built around top inspection window aperture!)
    # Door spans X=[-0.176, +0.176], Z=[-0.206, +0.206], Y=-0.144 to -0.158
    # Top inspection slot aperture: X=[-0.092, +0.092], Z=[+0.094, +0.162]
    b.add_box("Apt_DoorLower", (0.352, 0.014, 0.300), (0.0, -0.151, -0.056), M_CREAM, bevel=0.0028, segments=2)
    b.add_box("Apt_DoorTopHeader", (0.352, 0.014, 0.044), (0.0, -0.151, 0.184), M_CREAM, bevel=0.0024, segments=2)
    b.add_box("Apt_DoorWinStileL", (0.084, 0.014, 0.068), (-0.134, -0.151, 0.128), M_CREAM, bevel=0.0020)
    b.add_box("Apt_DoorWinStileR", (0.084, 0.014, 0.068), (0.134, -0.151, 0.128), M_CREAM, bevel=0.0020)

    # Raised stamped perimeter door frame molding around lower panel (recessed center panel look)
    b.add_box("Apt_DoorMoldTop", (0.306, 0.006, 0.012), (0.0, -0.159, 0.072), M_CREAM, bevel=0.0014)
    b.add_box("Apt_DoorMoldBot", (0.306, 0.006, 0.012), (0.0, -0.159, -0.176), M_CREAM, bevel=0.0014)
    b.add_box("Apt_DoorMoldL", (0.012, 0.006, 0.242), (-0.147, -0.159, -0.052), M_CREAM, bevel=0.0014)
    b.add_box("Apt_DoorMoldR", (0.012, 0.006, 0.242), (0.147, -0.159, -0.052), M_CREAM, bevel=0.0014)

    # 5. Top Recessed Inspection Glass Slot + Interior Shelf / Bandage-Roll Silhouette
    win_z = 0.128
    # Dark interior well seated cleanly inside cabinet (Y=-0.118 to -0.146)
    b.add_box("Apt_WinWellBack", (0.188, 0.006, 0.074), (0.0, -0.112, win_z), M_INTERIOR, bevel=0.0005)
    b.add_box("Apt_WinWellTop", (0.188, 0.036, 0.005), (0.0, -0.130, win_z + 0.035), M_INTERIOR, bevel=0.0005)
    b.add_box("Apt_WinWellBot", (0.188, 0.036, 0.005), (0.0, -0.130, win_z - 0.035), M_INTERIOR, bevel=0.0005)
    b.add_box("Apt_WinWellL", (0.005, 0.036, 0.072), (-0.092, -0.130, win_z), M_INTERIOR, bevel=0.0005)
    b.add_box("Apt_WinWellR", (0.005, 0.036, 0.072), (0.092, -0.130, win_z), M_INTERIOR, bevel=0.0005)
    # Interior shelf + 2 bandage rolls + red medicine bottle silhouette
    b.add_box("Apt_IntShelf", (0.180, 0.028, 0.004), (0.0, -0.128, win_z - 0.028), M_CREAM, bevel=0.0006)
    b.add_cyl("Apt_BandageRoll1", 0.015, 0.044, (-0.054, -0.128, win_z - 0.004), M_CREAM, verts=28, bevel=0.0012)
    b.add_cyl("Apt_BandageRoll2", 0.014, 0.040, (-0.020, -0.128, win_z - 0.006), M_CREAM, verts=28, bevel=0.0012)
    b.add_cyl("Apt_MedBottleBody", 0.013, 0.036, (0.032, -0.128, win_z - 0.008), M_RED, verts=24, bevel=0.0014)
    b.add_cyl("Apt_MedBottleCap", 0.008, 0.010, (0.032, -0.128, win_z + 0.015), M_CHROME, verts=20, bevel=0.0006)
    b.add_box("Apt_MedBoxPacket", (0.028, 0.018, 0.042), (0.066, -0.128, win_z - 0.005), M_CREAM, bevel=0.0012)
    # Beveled glass pane + 4-piece stepped chrome bezel frame + 4 corner screws
    b.add_box("Apt_WinGlass", (0.184, 0.0035, 0.068), (0.0, -0.150, win_z), M_GLASS, bevel=0.0005)
    b.add_box("Apt_WinBezelTop", (0.208, 0.010, 0.012), (0.0, -0.157, win_z + 0.037), M_CHROME, bevel=0.0016)
    b.add_box("Apt_WinBezelBot", (0.208, 0.010, 0.012), (0.0, -0.157, win_z - 0.037), M_CHROME, bevel=0.0016)
    b.add_box("Apt_WinBezelL", (0.012, 0.010, 0.068), (-0.098, -0.157, win_z), M_CHROME, bevel=0.0016)
    b.add_box("Apt_WinBezelR", (0.012, 0.010, 0.068), (0.098, -0.157, win_z), M_CHROME, bevel=0.0016)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(f"Apt_WinScrew_{sx:.0f}_{sz:.0f}", 0.0035, 0.004, (sx * 0.097, -0.163, win_z + sz * 0.036), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0004)

    # 6. Beveled Flush-Mounted Crimson Medical Cross Emblem (thin 4.2mm chamfered 3D plate!)
    cross_z = -0.048
    # Subtle circular/square cream badge surround ring with 4 corner rivets
    b.add_tube_ring("Apt_CrossHaloRing", 0.086, 0.078, 0.0035, (0.0, -0.1595, cross_z), M_CREAM, rot=(math.pi * 0.5, 0.0, 0.0), segs=40, bevel=0.0006)
    # Thin precision-chamfered 3D crimson cross (0.128m span, 0.038m arm width, 0.0042m thick)
    b.add_box("Apt_RedCrossVert", (0.038, 0.0042, 0.128), (0.0, -0.1605, cross_z), M_RED, bevel=0.0012, segments=2)
    b.add_box("Apt_RedCrossHoriz", (0.128, 0.0042, 0.038), (0.0, -0.1605, cross_z), M_RED, bevel=0.0012, segments=2)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(f"Apt_CrossRivet_{sx:.0f}_{sz:.0f}", 0.0024, 0.003, (sx * 0.056, -0.160, cross_z + sz * 0.056), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)

    # 7. Right Chrome T-Handle Turn-Latch + Keyhole Escutcheon
    lx, lz = 0.146, -0.025
    b.add_box("Apt_LatchEscutcheon", (0.030, 0.006, 0.074), (lx, -0.161, lz), M_CHROME, bevel=0.0016)
    for sz in (-1.0, 1.0):
        b.add_cyl(f"Apt_LatchScrew_{sz:.0f}", 0.0030, 0.004, (lx, -0.165, lz + sz * 0.028), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0003)
    b.add_cyl("Apt_LatchBoss", 0.011, 0.014, (lx, -0.168, lz + 0.006), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0010)
    b.add_cyl("Apt_LatchStem", 0.006, 0.018, (lx, -0.178, lz + 0.006), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0006)
    # Ergonomic tapered T-handle cross-bar
    th_prof = [
        (0.0045, -0.028), (0.0062, -0.024), (0.0072, -0.008),
        (0.0082, 0.0), (0.0072, 0.008), (0.0062, 0.024), (0.0045, 0.028),
    ]
    b.add_lathe_profile("Apt_THandleBar", th_prof, (lx, -0.186, lz + 0.006), M_CHROME, segs=24)
    # Keyhole cylinder + vertical key slot below handle
    b.add_cyl("Apt_KeyholeCyl", 0.0075, 0.006, (lx, -0.166, lz - 0.014), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0006)
    b.add_box("Apt_KeyholeSlot", (0.0022, 0.003, 0.0085), (lx, -0.1695, lz - 0.014), M_IRON, bevel=0.0002)

    # 8. Bottom Riveted Plaque Backing Plate ("АПТЕЧКА")
    b.add_box("Apt_BottomPlaque", (0.132, 0.004, 0.024), (0.0, -0.160, -0.148), M_IRON, bevel=0.0008)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(f"Apt_PlaqueRivet_{sx:.0f}_{sz:.0f}", 0.0020, 0.003, (sx * 0.058, -0.1625, -0.148 + sz * 0.007), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.0002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_first_aid_aptechka.glb"), "FirstAidAptechka", cube_size=0.35)


# ==============================================================================
# ASSET 4: SOVIET BREAKER CABINET ЩО-4 / ЩР-84 — WALL-MOUNTED (BACK AT Y=0.0)
# ==============================================================================
def build_breaker_cabinet_sho4():
    b = CADBuilder("SovietBreakerCabinetSHO4")

    M_CAB = b.make_mat("enamel_cabinet", (0.20, 0.27, 0.24, 1.0), 0.24, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.11, 0.12, 0.125, 1.0), 0.80, 0.55)
    M_CHROME = b.make_mat("chrome_bezel", (0.76, 0.78, 0.80, 1.0), 0.92, 0.20)
    M_BAKELITE = b.make_mat("bakelite", (0.045, 0.045, 0.048, 1.0), 0.06, 0.28)
    M_BRASS = b.make_mat("brass", (0.66, 0.48, 0.16, 1.0), 0.88, 0.32)
    M_DIAL = b.make_mat("meter_dial", (0.88, 0.84, 0.72, 1.0), 0.02, 0.65)
    M_GLASS = b.make_mat("glass_window", (0.72, 0.84, 0.80, 0.28), 0.05, 0.08, alpha=0.28)
    M_J_GREEN = b.make_mat("jewel_green", (0.12, 0.82, 0.34, 1.0), 0.06, 0.16, emission=(0.14, 0.92, 0.38, 1.0), emission_strength=1.4)
    M_J_AMBER = b.make_mat("jewel_amber", (0.94, 0.56, 0.08, 1.0), 0.06, 0.16, emission=(1.0, 0.62, 0.10, 1.0), emission_strength=1.4)
    M_HAZ = b.make_mat("hazard_yellow", (0.92, 0.64, 0.04, 1.0), 0.08, 0.44)

    # Back FLUSH at Blender Y = 0.0 (Godot Z = 0.0), front -Y (Godot +Z).
    # Centered X = 0.0, Z = 0.0. ~0.54m W x 0.76m H x 0.22m D.

    # 1. Rear Gasket, Bolted Perimeter Mounting Flange + 6 Hex Bolts
    b.add_box("SHO4_WallGasket", (0.548, 0.005, 0.768), (0.0, -0.0025, 0.0), M_BAKELITE, bevel=0.0006)
    b.add_box("SHO4_BackFlange", (0.556, 0.012, 0.776), (0.0, -0.010, 0.0), M_IRON, bevel=0.0022)
    for sx in (-1.0, 1.0):
        for ez in (-0.315, 0.0, 0.315):
            ex = sx * 0.288
            b.add_box(f"SHO4_MountEar_{sx:.0f}_{ez:.2f}", (0.038, 0.012, 0.042), (ex, -0.009, ez), M_IRON, bevel=0.0018)
            b.add_cyl(f"SHO4_MountWasher_{sx:.0f}_{ez:.2f}", 0.010, 0.003, (ex + sx * 0.003, -0.0165, ez), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0004)
            b.add_hex_bolt(f"SHO4_MountBolt_{sx:.0f}_{ez:.2f}", 0.0075, 0.010, (ex + sx * 0.003, -0.022, ez), M_BRASS)

    # 2. Heavy Welded Cabinet Enclosure (0.536W x 0.756H x 0.188D, Y=-0.012 to -0.200)
    b.add_box("SHO4_CabinetBody", (0.536, 0.188, 0.756), (0.0, -0.106, 0.0), M_CAB, bevel=0.0065, segments=3)
    # Sloped top drip canopy lip & bottom grounding terminal boss
    b.add_box("SHO4_TopDripHood", (0.550, 0.214, 0.014), (0.0, -0.116, 0.382), M_CAB, bevel=0.0024)
    b.add_box("SHO4_GroundBoss", (0.036, 0.024, 0.024), (-0.210, -0.100, -0.384), M_BRASS, bevel=0.0016)
    b.add_hex_bolt("SHO4_GroundBolt", 0.008, 0.014, (-0.210, -0.100, -0.398), M_BRASS, rot=(0.0, 0.0, 0.0))

    # 3. 9-Knuckle Left Piano Hinge + Perimeter Rubber Door Gasket
    b.add_box("SHO4_DoorGasket", (0.526, 0.007, 0.746), (0.0, -0.201, 0.0), M_BAKELITE, bevel=0.0008)
    hx, hy = -0.268, -0.206
    b.add_box("SHO4_HingeLeafCab", (0.009, 0.020, 0.660), (hx - 0.002, hy + 0.010, 0.0), M_IRON, bevel=0.0010)
    b.add_box("SHO4_HingeLeafDoor", (0.016, 0.007, 0.660), (hx + 0.008, hy - 0.005, 0.0), M_IRON, bevel=0.0010)
    b.add_cyl("SHO4_HingePin", 0.0038, 0.672, (hx - 0.005, hy - 0.002, 0.0), M_CHROME, verts=16, bevel=0.0004)
    for ki in range(9):
        kz = -0.280 + ki * 0.070
        b.add_cyl(f"SHO4_HingeKnuckle_{ki}", 0.0075, 0.058, (hx - 0.005, hy - 0.002, kz), M_IRON if ki % 2 == 0 else M_CHROME, verts=20, bevel=0.0008)

    # 4. Recessed Stamped Front Door Panel (Y=-0.202 to -0.220)
    b.add_box("SHO4_FrontDoor", (0.530, 0.018, 0.750), (0.0, -0.211, 0.0), M_CAB, bevel=0.0035, segments=2)
    # Raised perimeter stamped door frames (upper instrument bay & lower breaker bay)
    for tag, z_top, z_bot in [("Upper", 0.340, 0.012), ("Lower", -0.020, -0.340)]:
        h_bay = z_top - z_bot
        zc = 0.5 * (z_top + z_bot)
        b.add_box(f"SHO4_DoorRimT_{tag}", (0.470, 0.007, 0.014), (0.0, -0.221, z_top), M_CAB, bevel=0.0016)
        b.add_box(f"SHO4_DoorRimB_{tag}", (0.470, 0.007, 0.014), (0.0, -0.221, z_bot), M_CAB, bevel=0.0016)
        b.add_box(f"SHO4_DoorRimL_{tag}", (0.014, 0.007, h_bay), (-0.228, -0.221, zc), M_CAB, bevel=0.0016)
        b.add_box(f"SHO4_DoorRimR_{tag}", (0.014, 0.007, h_bay), (0.228, -0.221, zc), M_CAB, bevel=0.0016)

    # 5. Right Soviet Triangular Key Latch + Padlock Hasp
    lx, lz = 0.236, 0.020
    b.add_box("SHO4_LatchPlate", (0.034, 0.010, 0.088), (lx, -0.224, lz), M_IRON, bevel=0.0018)
    b.add_cyl("SHO4_TriKeyBoss", 0.013, 0.012, (lx, -0.231, lz + 0.012), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0010)
    # Recessed triangular Soviet cabinet keyway
    b.add_cyl("SHO4_TriKeyway", 0.0062, 0.006, (lx, -0.237, lz + 0.012), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=3, bevel=0.0004)
    b.add_tube_ring("SHO4_PadlockStaple", 0.012, 0.007, 0.007, (lx + 0.028, -0.200, lz - 0.020), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), segs=20, bevel=0.0005)
    for sz in (-1.0, 1.0):
        b.add_cyl(f"SHO4_LatchBolt_{sz:.0f}", 0.0038, 0.005, (lx, -0.230, lz + sz * 0.034), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0004)

    # 6. Bakelite Rotary Disconnect Lever with Steel Guard Plate (Lower Right Bay)
    dx, dz = 0.125, -0.175
    b.add_box("SHO4_DiscGuardPlate", (0.128, 0.009, 0.148), (dx, -0.224, dz), M_IRON, bevel=0.0020)
    b.add_box("SHO4_DiscGuardArcT", (0.104, 0.022, 0.010), (dx, -0.232, dz + 0.064), M_HAZ, bevel=0.0014)
    b.add_box("SHO4_DiscGuardArcB", (0.104, 0.022, 0.010), (dx, -0.232, dz - 0.064), M_HAZ, bevel=0.0014)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_hex_bolt(f"SHO4_DiscPlateBolt_{sx:.0f}_{sz:.0f}", 0.0048, 0.007, (dx + sx * 0.052, -0.230, dz + sz * 0.060), M_BRASS)
    b.add_cyl("SHO4_DiscHubBase", 0.030, 0.018, (dx, -0.236, dz), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=32, bevel=0.0014)
    b.add_cyl("SHO4_DiscShaft", 0.014, 0.026, (dx, -0.252, dz), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0010)
    # Angled lever arm + sculpted bakelite grip bar
    lever_ang = math.radians(-32.0)
    b.add_box(
        "SHO4_DiscLeverArm",
        (0.018, 0.014, 0.088),
        (dx + math.sin(lever_ang) * 0.034, -0.264, dz + math.cos(lever_ang) * 0.034),
        M_BAKELITE,
        rot=(0.0, lever_ang, 0.0),
        bevel=0.0024,
    )
    b.add_cyl(
        "SHO4_DiscGripKnob",
        0.016,
        0.034,
        (dx + math.sin(lever_ang) * 0.072, -0.276, dz + math.cos(lever_ang) * 0.072),
        M_BAKELITE,
        rot=(math.pi * 0.5, 0.0, 0.0),
        verts=32,
        bevel=0.0030,
    )

    # 7. Dual Recessed Beveled Analog Meter Bezels (meter_dial planar UV [0..1] facing Godot +Z / Blender -Y!)
    meter_z = 0.215
    for mi, mx in enumerate((-0.115, 0.115)):
        # Dark cast-iron recessed meter well
        b.add_box(f"SHO4_MeterWellBack_{mi}", (0.136, 0.006, 0.118), (mx, -0.208, meter_z), M_IRON, bevel=0.0006)
        # Planar UV [0..1] Dial Face facing -Y Blender (Godot +Z)
        dmesh = bpy.data.meshes.new(f"SHO4_MeterDialFace_{mi}")
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        dw, dh = 0.124, 0.104
        y_face = -0.2135
        v00 = bm.verts.new(Vector((mx - dw * 0.5, y_face, meter_z - dh * 0.5)))
        v10 = bm.verts.new(Vector((mx + dw * 0.5, y_face, meter_z - dh * 0.5)))
        v11 = bm.verts.new(Vector((mx + dw * 0.5, y_face, meter_z + dh * 0.5)))
        v01 = bm.verts.new(Vector((mx - dw * 0.5, y_face, meter_z + dh * 0.5)))
        f = bm.faces.new((v00, v10, v11, v01))
        f.loops[0][uv_layer].uv = (0.0, 0.0)
        f.loops[1][uv_layer].uv = (1.0, 0.0)
        f.loops[2][uv_layer].uv = (1.0, 1.0)
        f.loops[3][uv_layer].uv = (0.0, 1.0)
        if f.normal.y > 0.0:
            f.normal_flip()
        bm.to_mesh(dmesh)
        bm.free()
        dobj = bpy.data.objects.new(f"SHO4_MeterDialFace_{mi}", dmesh)
        b.col.objects.link(dobj)
        dobj.parent = b.root
        b.finalize_obj(dobj, M_DIAL, bevel_width=0.0, preserve_uv=True)

        # 3D Indicator Needle, Pivot Hub & Stop Pins
        piv_z = meter_z - 0.036
        b.add_cyl(f"SHO4_NeedleHub_{mi}", 0.009, 0.006, (mx, -0.217, piv_z), M_BAKELITE, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0006)
        b.add_cyl(f"SHO4_NeedleCap_{mi}", 0.0045, 0.004, (mx, -0.220, piv_z), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.0004)
        n_ang = math.radians(18.0 if mi == 0 else -14.0)
        b.add_cone(
            f"SHO4_Needle_{mi}",
            0.0018,
            0.0005,
            0.068,
            (mx + math.sin(n_ang) * 0.033, -0.2185, piv_z + math.cos(n_ang) * 0.033),
            M_BAKELITE,
            rot=(0.0, n_ang, 0.0),
            verts=12,
            bevel=0.0002,
        )
        # Recessed Glass Pane + 4-Piece Stepped Chrome Bezel + 4 Screws
        b.add_box(f"SHO4_MeterGlass_{mi}", (0.128, 0.0035, 0.108), (mx, -0.223, meter_z), M_GLASS, bevel=0.0005)
        b.add_box(f"SHO4_MeterBezT_{mi}", (0.152, 0.014, 0.014), (mx, -0.227, meter_z + 0.058), M_CHROME, bevel=0.0020)
        b.add_box(f"SHO4_MeterBezB_{mi}", (0.152, 0.014, 0.014), (mx, -0.227, meter_z - 0.058), M_CHROME, bevel=0.0020)
        b.add_box(f"SHO4_MeterBezL_{mi}", (0.014, 0.014, 0.106), (mx - 0.069, -0.227, meter_z), M_CHROME, bevel=0.0020)
        b.add_box(f"SHO4_MeterBezR_{mi}", (0.014, 0.014, 0.106), (mx + 0.069, -0.227, meter_z), M_CHROME, bevel=0.0020)
        for sx in (-1.0, 1.0):
            for sz in (-1.0, 1.0):
                b.add_cyl(f"SHO4_MeterScrew_{mi}_{sx:.0f}_{sz:.0f}", 0.0038, 0.004, (mx + sx * 0.067, -0.235, meter_z + sz * 0.056), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0004)

    # 8. Two Stepped Knurled Chrome Fresnel Indicator Jewels (Green & Amber) + Center Test Button
    jewel_z = 0.082
    for jname, jx, jmat in [("Green", -0.090, M_J_GREEN), ("Amber", 0.090, M_J_AMBER)]:
        b.add_hex_bolt(f"SHO4_JewelNut_{jname}", 0.020, 0.007, (jx, -0.223, jewel_z), M_CHROME)
        b.add_fluted_collar(f"SHO4_JewelCollar_{jname}", 0.0175, 0.0012, 24, 0.014, (jx, -0.232, jewel_z), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0))
        # Domed stepped Fresnel lens (segs=36)
        j_prof = [
            (0.0145, 0.0), (0.0145, 0.004), (0.0132, 0.009),
            (0.0108, 0.0135), (0.0072, 0.0165), (0.0025, 0.0178),
        ]
        b.add_lathe_profile(f"SHO4_JewelLens_{jname}", j_prof, (jx, -0.236, jewel_z), jmat, rot=(math.pi * 0.5, 0.0, 0.0), segs=36)
    # Center bakelite test push-button
    b.add_cyl("SHO4_TestBtnGuard", 0.016, 0.012, (0.0, -0.226, jewel_z), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0010)
    b.add_cyl("SHO4_TestBtnCap", 0.011, 0.014, (0.0, -0.233, jewel_z), M_BAKELITE, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0015)

    # 9. Side 5-Slat Cooling Louver Banks (Both Left & Right Sides)
    for sx in (-1.0, 1.0):
        lx_s = sx * 0.269
        b.add_box(f"SHO4_LouverFrame_{sx:.0f}", (0.009, 0.118, 0.174), (lx_s, -0.106, 0.145), M_IRON, bevel=0.0014)
        for li in range(5):
            lz_s = 0.085 + li * 0.030
            b.add_box(
                f"SHO4_LouverSlat_{sx:.0f}_{li}",
                (0.012, 0.104, 0.014),
                (lx_s + sx * 0.004, -0.106, lz_s),
                M_CAB,
                rot=(0.0, sx * math.radians(26.0), 0.0),
                bevel=0.0012,
            )

    # 10. Riveted Embossed High-Voltage Warning Badge (Lower Left Bay)
    hx_b, hz_b = -0.105, -0.175
    b.add_box("SHO4_HVBadgeBack", (0.124, 0.005, 0.124), (hx_b, -0.223, hz_b), M_HAZ, rot=(0.0, math.radians(45.0), 0.0), bevel=0.0016)
    b.add_box("SHO4_HVBadgeBorder", (0.108, 0.005, 0.108), (hx_b, -0.2245, hz_b), M_IRON, rot=(0.0, math.radians(45.0), 0.0), bevel=0.0010)
    b.add_box("SHO4_HVBadgeInner", (0.098, 0.005, 0.098), (hx_b, -0.226, hz_b), M_HAZ, rot=(0.0, math.radians(45.0), 0.0), bevel=0.0010)
    # 3D Lightning Bolt Silhouette inside warning badge
    b.add_box("SHO4_HVBoltTop", (0.014, 0.004, 0.046), (hx_b + 0.008, -0.2285, hz_b + 0.022), M_IRON, rot=(0.0, math.radians(-22.0), 0.0), bevel=0.0005)
    b.add_box("SHO4_HVBoltMid", (0.028, 0.004, 0.010), (hx_b, -0.2285, hz_b), M_IRON, rot=(0.0, math.radians(12.0), 0.0), bevel=0.0004)
    b.add_box("SHO4_HVBoltBot", (0.013, 0.004, 0.044), (hx_b - 0.008, -0.2285, hz_b - 0.022), M_IRON, rot=(0.0, math.radians(-22.0), 0.0), bevel=0.0005)
    for rx_o, rz_o in ((0.0, 0.072), (0.0, -0.072), (-0.072, 0.0), (0.072, 0.0)):
        b.add_cyl(f"SHO4_HVRivet_{rx_o:.2f}_{rz_o:.2f}", 0.0030, 0.004, (hx_b + rx_o, -0.227, hz_b + rz_o), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)

    # 11. Dual Laterally Offset Top Brass Conduit Glands at X = +-0.20m + Bottom Drain Plugs
    for gx in (-0.20, 0.20):
        tag = "L" if gx < 0 else "R"
        b.add_cyl(f"SHO4_TopGlandBase_{tag}", 0.024, 0.014, (gx, -0.095, 0.392), M_BRASS, verts=32, bevel=0.0012)
        b.add_hex_bolt(f"SHO4_TopGlandHex_{tag}", 0.021, 0.016, (gx, -0.095, 0.406), M_BRASS, rot=(0.0, 0.0, 0.0))
        b.add_cyl(f"SHO4_TopGlandCap_{tag}", 0.016, 0.018, (gx, -0.095, 0.422), M_BRASS, verts=32, bevel=0.0012)
        b.add_cyl(f"SHO4_TopGlandGrommet_{tag}", 0.013, 0.008, (gx, -0.095, 0.433), M_BAKELITE, verts=28, bevel=0.0008)
        # Bottom conduit knockout plugs
        b.add_cyl(f"SHO4_BotPlug_{tag}", 0.018, 0.010, (gx, -0.095, -0.382), M_BRASS, verts=24, bevel=0.0010)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_breaker_cabinet_sho4.glb"), "BreakerCabinetSHO4", cube_size=0.45)


# ==============================================================================
# ASSET 5: SOVIET НББ VAPOR-TIGHT BULKHEAD CAGE LAMP — WALL-MOUNTED (BACK Y=0.0)
# ==============================================================================
def build_bulkhead_cage_lamp():
    b = CADBuilder("SovietBulkheadCageLamp")

    M_IRON = b.make_mat("cast_iron", (0.14, 0.155, 0.155, 1.0), 0.76, 0.52)
    M_CHROME = b.make_mat("chrome", (0.74, 0.76, 0.78, 1.0), 0.90, 0.24)
    M_BRASS = b.make_mat("brass", (0.66, 0.48, 0.16, 1.0), 0.88, 0.32)
    M_GLOBE = b.make_mat("glass_globe", (0.94, 0.88, 0.72, 0.85), 0.02, 0.18, alpha=0.85, emission=(0.98, 0.84, 0.56, 1.0), emission_strength=0.65)

    # Wall-mounted: Back FLUSH at Blender Y = 0.0 (Godot Z = 0.0), front -Y (Godot +Z).
    # Centered X = 0.0, Z = 0.0. ~0.16m W x 0.24m H x 0.13m D oval/stadium vapor-tight fixture.

    def oval_pt(ang, rx, rz):
        # Smooth superellipse / stadium oval (n=2.2 for authentic Soviet НББ housing)
        ca, sa = math.cos(ang), math.sin(ang)
        sx = math.copysign(abs(ca) ** 0.92, ca) * rx
        sz = math.copysign(abs(sa) ** 0.92, sa) * rz
        return sx, sz

    # 1. Cast-Aluminum Oval Flanged Mounting Base (Y = 0.0 to -0.036, 40-seg loft)
    base_mesh = bpy.data.meshes.new("Lamp_CastBase")
    bm = bmesh.new()
    segs = 40
    # Profile rings (y, rx, rz) from wall Y=0.0 forward to -0.036
    base_rings_spec = [
        ( 0.000, 0.076, 0.114),
        (-0.008, 0.078, 0.116),
        (-0.012, 0.072, 0.110),
        (-0.032, 0.069, 0.106),
        (-0.036, 0.073, 0.110),
        (-0.040, 0.068, 0.105),
        (-0.040, 0.056, 0.092),
        (-0.016, 0.052, 0.088),
    ]
    rings = []
    for yv, rx, rz in base_rings_spec:
        ring = []
        for si in range(segs):
            a = 2.0 * math.pi * si / segs
            px, pz = oval_pt(a, rx, rz)
            ring.append(bm.verts.new(Vector((px, yv, pz))))
        rings.append(ring)
    for ri in range(len(rings) - 1):
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(base_mesh)
    bm.free()
    base_obj = bpy.data.objects.new("Lamp_CastBase", base_mesh)
    b.col.objects.link(base_obj)
    base_obj.parent = b.root
    b.finalize_obj(base_obj, M_IRON, bevel_width=0.0)

    # 12 Cast External Stiffening / Cooling Ribs around base housing
    for ri in range(12):
        ang = 2.0 * math.pi * ri / 12.0 + math.pi / 12.0
        px, pz = oval_pt(ang, 0.072, 0.109)
        b.add_box(f"Lamp_CastRib_{ri}", (0.007, 0.024, 0.007), (px, -0.022, pz), M_IRON, rot=(0.0, ang, 0.0), bevel=0.0010)

    # 8 Perimeter Collar Retainer Screws around the oval gasket flange
    for ri in range(8):
        ang = 2.0 * math.pi * ri / 8.0
        px, pz = oval_pt(ang, 0.068, 0.105)
        b.add_hex_bolt(f"Lamp_FlangeScrew_{ri}", 0.0036, 0.005, (px, -0.0445, pz), M_CHROME)

    # Riveted Bottom Front Spec Nameplate Boss (НББ-64) + 2 Brass Rivets
    b.add_box("Lamp_Nameplate", (0.036, 0.004, 0.012), (0.0, -0.038, -0.108), M_IRON, rot=(math.radians(-18.0), 0.0, 0.0), bevel=0.0006)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"Lamp_NameplateRivet_{sx:.0f}", 0.0018, 0.003, (sx * 0.014, -0.0405, -0.108), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.0002)

    # 4 Cast Mounting Bolt Ears + Washers + Hex Bolts
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            ex = sx * 0.066
            ez = sz * 0.088
            b.add_cyl(f"Lamp_MountEar_{sx:.0f}_{sz:.0f}", 0.014, 0.012, (ex, -0.006, ez), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0012)
            b.add_cyl(f"Lamp_MountWasher_{sx:.0f}_{sz:.0f}", 0.009, 0.0025, (ex, -0.0135, ez), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0004)
            b.add_hex_bolt(f"Lamp_MountBolt_{sx:.0f}_{sz:.0f}", 0.0062, 0.008, (ex, -0.0185, ez), M_CHROME)

    # 2. Thick Rubber Gasket Ring & Clamping Collar Ring
    gasket_mesh = bpy.data.meshes.new("Lamp_GasketRing")
    bm = bmesh.new()
    g_spec = [(-0.036, 0.072, 0.109), (-0.044, 0.072, 0.109), (-0.044, 0.058, 0.095), (-0.036, 0.058, 0.095)]
    grings = []
    for yv, rx, rz in g_spec:
        grings.append([bm.verts.new(Vector((oval_pt(2.0 * math.pi * si / segs, rx, rz)[0], yv, oval_pt(2.0 * math.pi * si / segs, rx, rz)[1]))) for si in range(segs)])
    for ri in range(4):
        nri = (ri + 1) % 4
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((grings[ri][si], grings[ri][ns], grings[nri][ns], grings[nri][si]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(gasket_mesh)
    bm.free()
    g_obj = bpy.data.objects.new("Lamp_GasketRing", gasket_mesh)
    b.col.objects.link(g_obj)
    g_obj.parent = b.root
    b.finalize_obj(g_obj, M_IRON, bevel_width=0.0)

    # Inner Chrome Reflector Dish + Brass Bulb Socket + Terminal Screws
    b.add_cyl("Lamp_InnerReflector", 0.048, 0.005, (0.0, -0.020, 0.0), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=32, bevel=0.0006)
    b.add_cyl("Lamp_BulbSocket", 0.016, 0.022, (0.0, -0.030, 0.0), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0008)
    b.add_cyl("Lamp_BulbCollar", 0.012, 0.014, (0.0, -0.046, 0.0), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0006)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"Lamp_SocketTerm_{sx:.0f}", 0.0032, 0.006, (sx * 0.022, -0.026, 0.0), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0004)
    b.add_cyl("Lamp_FilamentStem", 0.0045, 0.028, (0.0, -0.062, 0.0), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.0004)

    # 3. Vertically Ribbed Translucent Fresnel Glass Dome (glass_globe, 48 segs with 24 crisp flutes)
    dome_mesh = bpy.data.meshes.new("Lamp_FresnelGlassDome")
    bm = bmesh.new()
    d_segs = 48
    n_flutes = 24
    n_lat = 10
    drings = []
    for li in range(n_lat):
        t = li / float(n_lat - 1)  # 0 at collar Y=-0.040, 1 near apex Y=-0.112
        phi = t * math.pi * 0.485
        scale = math.cos(phi)
        yv = -0.040 - math.sin(phi) * 0.072
        flute_amp = 0.0022 * math.sin(t * math.pi)
        ring = []
        for si in range(d_segs):
            a = 2.0 * math.pi * si / d_segs
            flute = math.cos(a * n_flutes) * flute_amp
            px, pz = oval_pt(a, 0.062 * scale + flute, 0.098 * scale + flute)
            ring.append(bm.verts.new(Vector((px, yv, pz))))
        drings.append(ring)
    for ri in range(n_lat - 1):
        for si in range(d_segs):
            ns = (si + 1) % d_segs
            bm.faces.new((drings[ri][si], drings[ri][ns], drings[ri + 1][ns], drings[ri + 1][si]))
    # Cap apex & base
    apex_v = bm.verts.new(Vector((0.0, -0.113, 0.0)))
    for si in range(d_segs):
        ns = (si + 1) % d_segs
        bm.faces.new((drings[-1][si], drings[-1][ns], apex_v))
    bm.faces.new(list(reversed(drings[0])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(dome_mesh)
    bm.free()
    dome_obj = bpy.data.objects.new("Lamp_FresnelGlassDome", dome_mesh)
    b.col.objects.link(dome_obj)
    dome_obj.parent = b.root
    b.finalize_obj(dome_obj, M_GLOBE, bevel_width=0.0)

    # 4. 6-Bar Curved Steel Protective Wire Guard Cage + Clamped Collar Ring with Wing-Screws
    # Outer guard collar hoop at Y = -0.044 & mid-dome oval guard hoop at Y = -0.082
    for hname, hy, hrx, hrz, hrad in [
        ("Lamp_CageBaseHoop", -0.045, 0.073, 0.110, 0.0036),
        ("Lamp_CageMidHoop",  -0.084, 0.060, 0.092, 0.0028),
    ]:
        hpts = []
        for si in range(36):
            a = 2.0 * math.pi * si / 36
            px, pz = oval_pt(a, hrx, hrz)
            hpts.append((px, hy, pz))
        b.add_swept_tube(hname, hpts, hrad, M_CHROME, sides=12, closed=True)

    # 4 Transverse arched guard bars (spanning -X to +X across dome)
    for bi, bz in enumerate((-0.072, -0.025, 0.025, 0.072)):
        pts = []
        z_frac = abs(bz) / 0.110
        x_span = 0.073 * math.sqrt(max(0.08, 1.0 - z_frac ** 2))
        y_arch = 0.080 * math.sqrt(max(0.15, 1.0 - (z_frac * 0.85) ** 2))
        for si in range(17):
            t = si / 16.0
            ang = math.pi * t
            px = math.cos(ang) * x_span
            py = -0.045 - math.sin(ang) * y_arch
            pts.append((px, py, bz))
        b.add_swept_tube(f"Lamp_CageCrossBar_{bi}", pts, 0.0028, M_CHROME, sides=12)

    # 2 Longitudinal arched guard bars (spanning -Z to +Z over dome at X = +-0.024)
    for li, bx in enumerate((-0.026, 0.026)):
        pts = []
        x_frac = abs(bx) / 0.073
        z_span = 0.110 * math.sqrt(max(0.10, 1.0 - x_frac ** 2))
        y_arch = 0.082 * math.sqrt(max(0.20, 1.0 - (x_frac * 0.75) ** 2))
        for si in range(21):
            t = si / 20.0
            ang = math.pi * t
            pz = math.cos(ang) * z_span
            py = -0.045 - math.sin(ang) * y_arch
            pts.append((bx, py, pz))
        b.add_swept_tube(f"Lamp_CageLongBar_{li}", pts, 0.0028, M_CHROME, sides=12)

    # 8 Welded Cross-Joint Collars where the 4 transverse bars intersect the 2 longitudinal bars
    for bi, bz in enumerate((-0.072, -0.025, 0.025, 0.072)):
        z_frac = abs(bz) / 0.110
        y_arch = 0.080 * math.sqrt(max(0.15, 1.0 - (z_frac * 0.85) ** 2))
        x_span = 0.073 * math.sqrt(max(0.08, 1.0 - z_frac ** 2))
        for li, bx in enumerate((-0.026, 0.026)):
            clamped = max(-0.95, min(0.95, bx / max(x_span, 1e-4)))
            py = -0.045 - math.sqrt(max(0.05, 1.0 - clamped ** 2)) * y_arch
            b.add_cyl(f"Lamp_CageWeldJoint_{bi}_{li}", 0.0044, 0.0055, (bx, py, bz), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0005)

    # 4 Clamping Boss Lugs + Slotted Retainer Clips + Lock Washers + Brass Wing-Screws
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            cx = sx * 0.072
            cz = sz * 0.060
            b.add_box(f"Lamp_ClampLug_{sx:.0f}_{sz:.0f}", (0.016, 0.016, 0.016), (cx, -0.038, cz), M_IRON, bevel=0.0014)
            b.add_box(f"Lamp_RetainerClip_{sx:.0f}_{sz:.0f}", (0.012, 0.005, 0.018), (cx - sx * 0.002, -0.047, cz), M_CHROME, bevel=0.0008)
            b.add_cyl(f"Lamp_WingWasher_{sx:.0f}_{sz:.0f}", 0.0068, 0.002, (cx + sx * 0.002, -0.050, cz), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.0003)
            b.add_cyl(f"Lamp_WingScrewStem_{sx:.0f}_{sz:.0f}", 0.0042, 0.018, (cx + sx * 0.002, -0.052, cz), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.0005)
            for w_side in (-1.0, 1.0):
                b.add_box(
                    f"Lamp_WingTab_{sx:.0f}_{sz:.0f}_{w_side:.0f}",
                    (0.010, 0.009, 0.0032),
                    (cx + sx * 0.002 + w_side * 0.007, -0.062, cz),
                    M_BRASS,
                    rot=(0.0, w_side * math.radians(15.0), 0.0),
                    bevel=0.0005,
                )

    # 5. Top Threaded Brass Conduit Entry Gland + Bottom Drain Plug
    b.add_cyl("Lamp_TopEntryBoss", 0.017, 0.014, (0.0, -0.022, 0.114), M_IRON, verts=28, bevel=0.0012)
    b.add_hex_bolt("Lamp_TopGlandHex", 0.015, 0.012, (0.0, -0.022, 0.126), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_cyl("Lamp_TopGlandNeck", 0.0115, 0.014, (0.0, -0.022, 0.138), M_BRASS, verts=28, bevel=0.0010)
    b.add_tube_ring("Lamp_TopGlandThread1", 0.0125, 0.0105, 0.003, (0.0, -0.022, 0.135), M_BRASS, segs=28, bevel=0.0003)
    b.add_tube_ring("Lamp_TopGlandThread2", 0.0125, 0.0105, 0.003, (0.0, -0.022, 0.141), M_BRASS, segs=28, bevel=0.0003)
    # Bottom brass drain/breather plug
    b.add_hex_bolt("Lamp_BotDrainPlug", 0.009, 0.010, (0.0, -0.022, -0.116), M_BRASS, rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_bulkhead_cage_lamp.glb"), "BulkheadCageLamp", cube_size=0.25)


# ==============================================================================
# ASSET 6: SOVIET WOODEN TRANSPORT CRATE + BOLTED LEAD/STEEL ISOTOPE CONTAINER
# ==============================================================================
def build_lead_sample_crates():
    b = CADBuilder("SovietLeadSampleCrates")

    M_WOOD = b.make_mat("wood_crate", (0.44, 0.34, 0.20, 1.0), 0.02, 0.80)
    M_STEEL = b.make_mat("dark_steel", (0.14, 0.16, 0.165, 1.0), 0.80, 0.48)
    M_GREY = b.make_mat("enamel_grey", (0.28, 0.31, 0.32, 1.0), 0.32, 0.46)
    M_HAZ = b.make_mat("hazard_yellow", (0.92, 0.64, 0.04, 1.0), 0.08, 0.44)
    M_IRON = b.make_mat("cast_iron", (0.11, 0.115, 0.12, 1.0), 0.82, 0.54)
    M_BRASS = b.make_mat("brass", (0.66, 0.48, 0.16, 1.0), 0.88, 0.32)

    # Base at Blender Z = 0.0 (Godot Y = 0.0).
    # Bottom wooden crate: 0.76m W (X) x 0.52m D (Y) x 0.44m H (Z)

    # ------------------------------------------------------------------
    # 1. BOTTOM WOODEN TRANSPORT CRATE (0.76m x 0.52m x 0.44m)
    # ------------------------------------------------------------------
    cw, cd, ch = 0.76, 0.52, 0.44
    skid_h = 0.036
    body_z0 = skid_h
    body_h = ch - skid_h  # 0.404

    # 2 Heavy Bottom Skid Runners (Z = 0.0 to 0.036)
    for sy in (-1.0, 1.0):
        b.add_box(f"Crate_SkidRunner_{sy:.0f}", (cw - 0.02, 0.072, skid_h), (0.0, sy * (cd * 0.5 - 0.068), skid_h * 0.5), M_WOOD, bevel=0.0030)

    # Inner dark backing box so slat gaps show shadowed depth without seeing through
    b.add_box("Crate_InnerCore", (cw - 0.046, cd - 0.046, body_h - 0.036), (0.0, 0.0, body_z0 + body_h * 0.5), M_IRON, bevel=0.0020)

    # Individual Chamfered Wooden Slats (4 per front/back, 4 per left/right, 5 on top)
    for sy in (-1.0, 1.0):
        for si in range(4):
            sz = body_z0 + 0.052 + si * 0.098
            b.add_box(f"Crate_LongSlat_{sy:.0f}_{si}", (cw - 0.016, 0.020, 0.088), (0.0, sy * (cd * 0.5 - 0.014), sz), M_WOOD, bevel=0.0026)
        # Vertical end battens on long faces
        for sx in (-1.0, 1.0):
            b.add_box(f"Crate_LongBatten_{sy:.0f}_{sx:.0f}", (0.058, 0.016, body_h), (sx * (cw * 0.5 - 0.032), sy * (cd * 0.5 - 0.006), body_z0 + body_h * 0.5), M_WOOD, bevel=0.0024)
        # Top/Bottom horizontal battens on long faces
        for btag, bz in (("Top", ch - 0.028), ("Bot", body_z0 + 0.028)):
            b.add_box(f"Crate_LongHBatten_{sy:.0f}_{btag}", (cw - 0.120, 0.016, 0.050), (0.0, sy * (cd * 0.5 - 0.006), bz), M_WOOD, bevel=0.0022)

    for sx in (-1.0, 1.0):
        for si in range(4):
            sz = body_z0 + 0.052 + si * 0.098
            b.add_box(f"Crate_EndSlat_{sx:.0f}_{si}", (0.020, cd - 0.032, 0.088), (sx * (cw * 0.5 - 0.014), 0.0, sz), M_WOOD, bevel=0.0026)
        for sy in (-1.0, 1.0):
            b.add_box(f"Crate_EndBatten_{sx:.0f}_{sy:.0f}", (0.016, 0.056, body_h), (sx * (cw * 0.5 - 0.006), sy * (cd * 0.5 - 0.034), body_z0 + body_h * 0.5), M_WOOD, bevel=0.0024)

    # 5 Top Deck Slats (top flush at Z = 0.440m)
    for ti in range(5):
        ty = -0.200 + ti * 0.100
        b.add_box(f"Crate_TopSlat_{ti}", (cw - 0.012, 0.092, 0.022), (0.0, ty, ch - 0.011), M_WOOD, bevel=0.0026)

    # 8 Stamped Steel Corner-Angle Protectors with Rivets
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            for sz_i, cz in enumerate((body_z0 + 0.036, ch - 0.036)):
                cx = sx * (cw * 0.5 + 0.001)
                cy = sy * (cd * 0.5 + 0.001)
                b.add_box(f"Crate_CornerL_{sx:.0f}_{sy:.0f}_{sz_i}", (0.056, 0.006, 0.056), (cx - sx * 0.028, cy, cz), M_STEEL, bevel=0.0010)
                b.add_box(f"Crate_CornerS_{sx:.0f}_{sy:.0f}_{sz_i}", (0.006, 0.056, 0.056), (cx, cy - sy * 0.028, cz), M_STEEL, bevel=0.0010)
                b.add_cyl(f"Crate_CornerRivet_{sx:.0f}_{sy:.0f}_{sz_i}", 0.0042, 0.005, (cx - sx * 0.036, cy + sy * 0.003, cz), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0004)

    # Twin Riveted Steel Strapping Bands wrapping all 4 sides at X = +-0.215
    for sx in (-1.0, 1.0):
        bx = sx * 0.215
        b.add_box(f"Crate_StrapTop_{sx:.0f}", (0.026, cd + 0.012, 0.005), (bx, 0.0, ch + 0.0015), M_STEEL, bevel=0.0006)
        b.add_box(f"Crate_StrapBot_{sx:.0f}", (0.026, cd + 0.012, 0.005), (bx, 0.0, body_z0 - 0.002), M_STEEL, bevel=0.0006)
        for sy in (-1.0, 1.0):
            b.add_box(f"Crate_StrapSide_{sx:.0f}_{sy:.0f}", (0.026, 0.005, body_h + 0.006), (bx, sy * (cd * 0.5 + 0.004), body_z0 + body_h * 0.5), M_STEEL, bevel=0.0006)
        # Crimped seal buckle on front (-Y)
        b.add_box(f"Crate_StrapSeal_{sx:.0f}", (0.032, 0.010, 0.038), (bx, -(cd * 0.5 + 0.006), body_z0 + body_h * 0.5), M_IRON, bevel=0.0012)

    # Forged Side Carry Handles (Left & Right Ends)
    for sx in (-1.0, 1.0):
        hx = sx * (cw * 0.5 + 0.006)
        hz = body_z0 + body_h * 0.56
        b.add_box(f"Crate_HandlePlate_{sx:.0f}", (0.007, 0.136, 0.044), (hx, 0.0, hz), M_IRON, bevel=0.0012)
        for sy in (-1.0, 1.0):
            b.add_cyl(f"Crate_HandleLoop_{sx:.0f}_{sy:.0f}", 0.008, 0.018, (hx + sx * 0.006, sy * 0.048, hz), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.0006)
        h_pts = [
            (hx + sx * 0.008, -0.048, hz),
            (hx + sx * 0.026, -0.046, hz - 0.042),
            (hx + sx * 0.028,  0.000, hz - 0.056),
            (hx + sx * 0.026,  0.046, hz - 0.042),
            (hx + sx * 0.008,  0.048, hz),
        ]
        b.add_swept_tube(f"Crate_HandleBail_{sx:.0f}", h_pts, 0.0058, M_IRON, sides=14)

    # Stenciled Inventory Tag Plate on Front Face (-Y)
    b.add_box("Crate_StencilPlate", (0.165, 0.005, 0.088), (0.0, -(cd * 0.5 + 0.004), body_z0 + body_h * 0.54), M_GREY, bevel=0.0010)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(f"Crate_TagRivet_{sx:.0f}_{sz:.0f}", 0.0030, 0.004, (sx * 0.072, -(cd * 0.5 + 0.007), body_z0 + body_h * 0.54 + sz * 0.034), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)

    # ------------------------------------------------------------------
    # 2. TOP ROTATED BOLTED STEEL / LEAD-SHIELDED ISOTOPE CONTAINER
    #    (~0.56m x 0.44m x 0.34m, seated flush on top of crate Z = 0.440m)
    # ------------------------------------------------------------------
    iso_pivot = bpy.data.objects.new("IsotopeCask_Pivot", None)
    b.col.objects.link(iso_pivot)
    iso_pivot.parent = b.root
    iso_pivot.location = Vector((0.022, -0.012, ch))
    iso_pivot.rotation_euler = Euler((0.0, 0.0, math.radians(11.5)), "XYZ")

    iw, idp, ih_body = 0.54, 0.42, 0.254
    # 4 Heavy Iron Corner Feet (Z = 0.0 to 0.016 local)
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            b.add_box(f"Iso_Foot_{sx:.0f}_{sy:.0f}", (0.074, 0.074, 0.016), (sx * (iw * 0.5 - 0.044), sy * (idp * 0.5 - 0.044), 0.008), M_IRON, parent=iso_pivot, bevel=0.0020)

    # Welded Heavy Lead-Shielded Steel Body (Z = 0.016 to 0.270)
    b.add_box("Iso_MainBody", (iw, idp, ih_body), (0.0, 0.0, 0.016 + ih_body * 0.5), M_GREY, parent=iso_pivot, bevel=0.0085, segments=3)

    # Radiation Hazard Yellow Collar Band wrapping upper body
    b.add_box("Iso_HazardCollarBand", (iw + 0.008, idp + 0.008, 0.048), (0.0, 0.0, 0.214), M_HAZ, parent=iso_pivot, bevel=0.0020)
    # Front Radiation Hazard Badge Plate + 3D Trefoil Discs + 4 Brass Rivets
    b.add_box("Iso_RadBadge", (0.106, 0.006, 0.106), (0.0, -(idp * 0.5 + 0.004), 0.125), M_HAZ, parent=iso_pivot, bevel=0.0015)
    b.add_cyl("Iso_RadCenterDot", 0.010, 0.004, (0.0, -(idp * 0.5 + 0.008), 0.125), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=iso_pivot, bevel=0.0004)
    for ti in range(3):
        ang = math.radians(30.0 + ti * 120.0)
        b.add_cyl(
            f"Iso_RadBlade_{ti}",
            0.015,
            0.004,
            (math.cos(ang) * 0.026, -(idp * 0.5 + 0.008), 0.125 + math.sin(ang) * 0.026),
            M_IRON,
            rot=(math.pi * 0.5, 0.0, 0.0),
            verts=16,
            parent=iso_pivot,
            bevel=0.0004,
        )

    # 6 Protective Vertical Steel Bumper Ribs (Front/Back/Sides)
    for sy in (-1.0, 1.0):
        for sx in (-0.21, 0.21):
            b.add_box(f"Iso_BumperRibFB_{sy:.0f}_{sx:.2f}", (0.022, 0.016, ih_body - 0.016), (sx, sy * (idp * 0.5 + 0.006), 0.016 + ih_body * 0.5), M_STEEL, parent=iso_pivot, bevel=0.0022)
    for sx in (-1.0, 1.0):
        b.add_box(f"Iso_BumperRibSide_{sx:.0f}", (0.016, 0.032, ih_body - 0.016), (sx * (iw * 0.5 + 0.006), 0.0, 0.016 + ih_body * 0.5), M_STEEL, parent=iso_pivot, bevel=0.0022)

    # Gasket Seam + Heavy Chamfered Bolted Lid (Z = 0.270 to 0.340)
    b.add_box("Iso_LidGasket", (iw + 0.010, idp + 0.010, 0.010), (0.0, 0.0, 0.273), M_IRON, parent=iso_pivot, bevel=0.0012)
    b.add_box("Iso_LidShell", (iw + 0.022, idp + 0.022, 0.062), (0.0, 0.0, 0.308), M_GREY, parent=iso_pivot, bevel=0.0075, segments=3)
    # 2 Protective Lid Skid Bars + 8 Brass Perimeter Lid Bolts
    for sy in (-1.0, 1.0):
        b.add_box(f"Iso_LidSkidBar_{sy:.0f}", (iw - 0.04, 0.026, 0.016), (0.0, sy * 0.145, 0.345), M_STEEL, parent=iso_pivot, bevel=0.0020)
        for bx in (-0.22, -0.075, 0.075, 0.22):
            b.add_hex_bolt(f"Iso_LidBolt_{sy:.0f}_{bx:.2f}", 0.0085, 0.010, (bx, sy * 0.188, 0.343), M_BRASS, rot=(0.0, 0.0, 0.0), parent=iso_pivot)

    # 4 Toggle-Clasp Latches (2 Front, 2 Back)
    for sy in (-1.0, 1.0):
        for sx in (-0.135, 0.135):
            ly = sy * (idp * 0.5 + 0.012)
            b.add_box(f"Iso_LatchBase_{sy:.0f}_{sx:.2f}", (0.032, 0.014, 0.042), (sx, ly, 0.244), M_IRON, parent=iso_pivot, bevel=0.0014)
            b.add_box(f"Iso_LatchHook_{sy:.0f}_{sx:.2f}", (0.026, 0.016, 0.022), (sx, ly + sy * 0.004, 0.298), M_IRON, parent=iso_pivot, bevel=0.0014)
            b.add_box(f"Iso_LatchLever_{sy:.0f}_{sx:.2f}", (0.018, 0.010, 0.052), (sx, ly + sy * 0.011, 0.264), M_STEEL, rot=(sy * math.radians(-8.0), 0.0, 0.0), parent=iso_pivot, bevel=0.0012)
            b.add_cyl(f"Iso_LatchPin_{sy:.0f}_{sx:.2f}", 0.0045, 0.038, (sx, ly + sy * 0.008, 0.296), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=14, parent=iso_pivot, bevel=0.0004)

    # Top Forged Carry Bail + Clevis Brackets + Brass Pressure Relief Valve
    for sx in (-1.0, 1.0):
        b.add_box(f"Iso_BailClevis_{sx:.0f}", (0.026, 0.036, 0.028), (sx * 0.115, 0.0, 0.352), M_IRON, parent=iso_pivot, bevel=0.0018)
        b.add_cyl(f"Iso_BailPin_{sx:.0f}", 0.006, 0.042, (sx * 0.115, 0.0, 0.358), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=iso_pivot, bevel=0.0005)
    bail_pts = [
        (-0.115, 0.0, 0.358),
        (-0.110, 0.0, 0.402),
        (-0.072, 0.0, 0.422),
        ( 0.000, 0.0, 0.426),
        ( 0.072, 0.0, 0.422),
        ( 0.110, 0.0, 0.402),
        ( 0.115, 0.0, 0.358),
    ]
    b.add_swept_tube("Iso_TopCarryBail", bail_pts, 0.0082, M_IRON, sides=16, parent=iso_pivot)
    b.add_fluted_collar("Iso_ReliefValve", 0.015, 0.0012, 16, 0.018, (0.185, -0.055, 0.348), M_BRASS, parent=iso_pivot)
    b.add_cyl("Iso_LeadSealLug", 0.009, 0.012, (-0.185, -0.055, 0.345), M_BRASS, verts=20, parent=iso_pivot, bevel=0.0006)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_lead_sample_crates.glb"), "LeadSampleCrates", cube_size=0.45)


def main():
    results = {}
    results["soviet_decon_bucket_mop.glb"] = build_decon_bucket_mop()
    results["soviet_decon_bench.glb"] = build_decon_bench()
    results["soviet_first_aid_aptechka.glb"] = build_first_aid_aptechka()
    results["soviet_breaker_cabinet_sho4.glb"] = build_breaker_cabinet_sho4()
    results["soviet_bulkhead_cage_lamp.glb"] = build_bulkhead_cage_lamp()
    results["soviet_lead_sample_crates.glb"] = build_lead_sample_crates()

    print("\n=== ALL 6 CORRIDOR CLUTTER & WALL PROP GLBs VERIFIED ===")
    for fname, r in results.items():
        s = r["size"]
        print(
            f"  {fname}: parts={r['parts']} verts={r['verts']} "
            f"AABB_size=({s[0]:.3f}W x {s[1]:.3f}H x {s[2]:.3f}D) slots={r['slots']}"
        )


if __name__ == "__main__":
    main()
