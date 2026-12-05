"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Corridor Hero Wall Props (2 GLB Assemblies).

Exports TWO 100+ part museum-grade 1984 Soviet hard-surface CAD .glb assemblies:
  1. res://assets/models/shared/soviet_tash1319_wall_phone.glb
     - Soviet TASH-1319 / TA-68 armored wall telephone, twin 40-seg brass bells,
       perforated 10-hole 3D rotary dial, sculpted bakelite handset on side cradle,
       helical coiled rubber cord, bolted gusseted steel writing shelf, open curved
       shift logbook (clean [0..1] UV), wooden pencil, and hollow Soviet enamel mug.
  2. res://assets/models/shared/soviet_dp6_dosimeter_cabinet.glb
     - Soviet DP-6 wall radiation dosimeter cabinet, bolted wall flange, 9-knuckle
       piano hinge, cam latch & padlock hasp, side louvers, offset brass conduit
       glands, recessed beveled glass window & 4-screw chrome bezel, curved analog
       microammeter dial (clean [0..1] UV) + 3D needle + limit pins, 3 stepped
       knurled chrome Fresnel indicator jewels (Red/Amber/Green), 36-seg fluted
       zero-adjust knob, armored toggle switch, calibration button, and corrugated
       braided armored sensor cable into a bolted wall junction box.

Coordinate Convention (CRITICAL for zero wall clipping in Godot):
  - Blender (X, Y, Z) with export_yup=True maps to Godot (X, Z, -Y).
  - Both assemblies are authored with:
      * Back mounting surface flush at Blender Y = 0.0  -> Godot Z = 0.0
      * Front projecting toward Blender -Y              -> Godot +Z
      * Centered horizontally on Blender X = 0.0        -> Godot X = 0.0
      * Main enclosure vertical center at Blender Z = 0 -> Godot Y = 0.0
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

OUT_DIR = os.path.abspath(os.path.dirname(__file__))
OUT_PHONE = os.path.join(OUT_DIR, "soviet_tash1319_wall_phone.glb")
OUT_DP6 = os.path.join(OUT_DIR, "soviet_dp6_dosimeter_cabinet.glb")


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

    def finalize_obj(self, obj, mat, bevel_width=0.0022, segments=2, preserve_uv=False):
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

    def add_box(self, name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0022, segments=2):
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

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=36, parent=None, bevel=0.0014):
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

    def add_cone(self, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=36, parent=None, bevel=0.0012):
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
        return self.add_cyl(name, radius, height, loc, mat, rot=rot, verts=6, parent=parent, bevel=0.0007)

    def add_lathe_profile(self, name, profile_rz, loc, mat, rot=(0.0, 0.0, 0.0), segs=36, cap_bottom=True, cap_top=True, parent=None):
        """Lathe a list of (radius, z) pairs around local Z axis."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for r, z in profile_rz:
            rr = max(r, 0.0004)
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                ring.append(bm.verts.new(Vector((math.cos(a) * rr, math.sin(a) * rr, z))))
            rings.append(ring)
        for ri in range(len(rings) - 1):
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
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

    def add_tube_ring(self, name, r_outer, r_inner, depth, loc, mat, rot=(0.0, 0.0, 0.0), segs=36, parent=None, bevel=0.0008):
        """Hollow machined ring / collar with thickness along local Z."""
        hz = depth * 0.5
        profile = [
            (r_inner, -hz),
            (r_outer, -hz),
            (r_outer, hz),
            (r_inner, hz),
            (r_inner, -hz),
        ]
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for r, z in profile[:-1]:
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

    def add_fluted_knob(self, name, r_base, r_flute_amp, flute_count, depth, loc, mat, rot=(0.0, 0.0, 0.0), segs_per_flute=4, parent=None):
        """Machined knurled/fluted rotary knob around local Z axis."""
        segs = flute_count * segs_per_flute
        hz = depth * 0.5
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        z_levels = [-hz, -hz + 0.0025, hz - 0.003, hz]
        r_scales = [0.94, 1.0, 0.99, 0.90]
        rings = []
        for zi, z in enumerate(z_levels):
            ring = []
            for si in range(segs):
                a = 2.0 * math.pi * si / segs
                flute = math.cos(a * flute_count)
                r = (r_base + r_flute_amp * flute * (1.0 if 1 <= zi <= 2 else 0.35)) * r_scales[zi]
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

    def add_swept_tube(self, name, pts, radii, mat, sides=16, closed=False, parent=None, scale_xy=(1.0, 1.0)):
        """Parallel-transport swept tube with constant or per-point radius."""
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
                # Parallel transport to eliminate twist kinks on helical coils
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

    # Compute exact Godot-space AABB from glTF node translations + POSITION accessor min/max
    # Build node world transforms (glTF uses Y-up right-handed = exact Godot space!)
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
            from mathutils import Quaternion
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
# ASSET A: SOVIET TASH-1319 / TA-68 ARMORED WALL TELEPHONE + WRITING SHELF
# ==============================================================================
def build_tash1319_wall_phone():
    b = CADBuilder("SovietTash1319WallPhone")

    # Clean distinct material slots matching @hallway remapping spec
    M_IRON = b.make_mat("cast_iron", (0.11, 0.12, 0.125, 1.0), 0.78, 0.56)
    M_BAKELITE = b.make_mat("bakelite", (0.045, 0.045, 0.048, 1.0), 0.08, 0.30)
    M_BRASS = b.make_mat("brass", (0.64, 0.46, 0.16, 1.0), 0.86, 0.34)
    M_CHROME = b.make_mat("chrome", (0.72, 0.74, 0.76, 1.0), 0.92, 0.22)
    M_RUBBER = b.make_mat("rubber_cord", (0.04, 0.042, 0.044, 1.0), 0.04, 0.78)
    M_CREAM = b.make_mat("enamel_cream", (0.82, 0.77, 0.65, 1.0), 0.05, 0.48)
    M_PAPER = b.make_mat("paper_logbook", (0.86, 0.81, 0.69, 1.0), 0.0, 0.88)
    M_MUG = b.make_mat("enamel_mug", (0.20, 0.32, 0.36, 1.0), 0.12, 0.36)
    M_PENCIL = b.make_mat("wood_pencil", (0.76, 0.52, 0.14, 1.0), 0.02, 0.62)

    # Coordinate reminder: Blender Y = 0.0 is wall backplane; front projects into -Y (Godot +Z).
    # Blender Z is height (Godot +Y), main phone housing centered at (X=0, Z=0).

    # ------------------------------------------------------------------
    # 1. HEAVY CAST-IRON ARMORED PHONE HOUSING & BOLTED MOUNTING FLANGE
    # ------------------------------------------------------------------
    b.add_box("Phone_WallGasket", (0.246, 0.005, 0.306), (0.0, -0.0025, 0.0), M_RUBBER, bevel=0.0006)
    b.add_box("Phone_BackMountFlange", (0.256, 0.014, 0.316), (0.0, -0.011, 0.0), M_IRON, bevel=0.0020)

    # 4 cast corner mounting ears + hex bolts + washers
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            ex = sx * 0.138
            ez = sz * 0.128
            b.add_box(f"Phone_MountEar_{sx:.0f}_{sz:.0f}", (0.036, 0.014, 0.034), (ex, -0.009, ez), M_IRON, bevel=0.0018)
            b.add_cyl(f"Phone_MountWasher_{sx:.0f}_{sz:.0f}", 0.010, 0.003, (ex + sx * 0.003, -0.0175, ez), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0004)
            b.add_hex_bolt(f"Phone_MountBolt_{sx:.0f}_{sz:.0f}", 0.0075, 0.009, (ex + sx * 0.003, -0.023, ez), M_BRASS)

    # Main chamfered cast-iron housing body (~0.236W x 0.296H x 0.118D)
    b.add_box("Phone_MainBody", (0.236, 0.116, 0.296), (0.0, -0.074, 0.0), M_IRON, bevel=0.0075, segments=3)
    # External cast stiffening ribs along sides & top/bottom
    for sx in (-1.0, 1.0):
        b.add_box(f"Phone_SideRibUpper_{sx:.0f}", (0.012, 0.088, 0.018), (sx * 0.119, -0.072, 0.075), M_IRON, bevel=0.0018)
        b.add_box(f"Phone_SideRibLower_{sx:.0f}", (0.012, 0.088, 0.018), (sx * 0.119, -0.072, -0.078), M_IRON, bevel=0.0018)
    b.add_box("Phone_DoorGasketSeam", (0.220, 0.010, 0.280), (0.0, -0.132, 0.0), M_RUBBER, bevel=0.001)
    # Stepped cast front hinged cover door (Z_g = 0.134..0.154 -> Blender Y = -0.134..-0.154)
    b.add_box("Phone_FrontCoverDoor", (0.224, 0.022, 0.284), (0.0, -0.143, 0.0), M_IRON, bevel=0.0045, segments=3)
    # Recessed decorative cast border bezel on front cover
    b.add_box("Phone_FrontTrimTop", (0.202, 0.008, 0.012), (0.0, -0.154, 0.126), M_IRON, bevel=0.0014)
    b.add_box("Phone_FrontTrimBot", (0.202, 0.008, 0.012), (0.0, -0.154, -0.126), M_IRON, bevel=0.0014)
    b.add_box("Phone_FrontTrimL", (0.012, 0.008, 0.244), (-0.095, -0.154, 0.0), M_IRON, bevel=0.0014)
    b.add_box("Phone_FrontTrimR", (0.012, 0.008, 0.244), (0.095, -0.154, 0.0), M_IRON, bevel=0.0014)

    # Left-side heavy door hinges + right-side armored captive hex latch screw
    for hz in (-0.085, 0.085):
        b.add_cyl(f"Phone_CoverHinge_{hz:.2f}", 0.008, 0.030, (-0.116, -0.135, hz), M_IRON, verts=16, bevel=0.001)
        b.add_cyl(f"Phone_CoverHingePin_{hz:.2f}", 0.0045, 0.036, (-0.116, -0.135, hz), M_CHROME, verts=12, bevel=0.0005)
    b.add_box("Phone_LatchBoss", (0.024, 0.022, 0.034), (0.114, -0.138, 0.0), M_IRON, bevel=0.002)
    b.add_cyl("Phone_LatchCollar", 0.009, 0.010, (0.114, -0.152, 0.0), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0008)
    b.add_hex_bolt("Phone_LatchScrew", 0.0065, 0.012, (0.114, -0.158, 0.0), M_CHROME)

    # Recessed upper stamped factory serial nameplate lip + 4 corner rivets
    b.add_box("Phone_NameplateLip", (0.136, 0.008, 0.038), (0.0, -0.155, 0.094), M_IRON, bevel=0.0014)
    b.add_box("Phone_NameplateInset", (0.124, 0.004, 0.028), (0.0, -0.158, 0.094), M_CREAM, bevel=0.0006)
    for rx in (-0.056, 0.056):
        for rz in (0.084, 0.104):
            b.add_cyl(f"Phone_PlateRivet_{rx:.2f}_{rz:.2f}", 0.0026, 0.004, (rx, -0.1605, rz), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)

    # Top brass conduit compression gland (offset slightly rear of bells, stays below Z=0.20)
    b.add_cyl("Phone_TopGlandBase", 0.018, 0.014, (0.0, -0.042, 0.154), M_BRASS, verts=24, bevel=0.001)
    b.add_hex_bolt("Phone_TopGlandHex", 0.016, 0.014, (0.0, -0.042, 0.166), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_cyl("Phone_TopGlandNut", 0.012, 0.018, (0.0, -0.042, 0.180), M_BRASS, verts=24, bevel=0.001)
    b.add_cyl("Phone_TopStrainBoot", 0.009, 0.016, (0.0, -0.042, 0.194), M_RUBBER, verts=16, bevel=0.0008)

    # ------------------------------------------------------------------
    # 2. TWIN MACHINED 40-SEG BRASS RINGER BELLS & CENTRAL STRIKER
    # ------------------------------------------------------------------
    # Mounted side-by-side on top of housing facing forward (+Z Godot / -Y Blender)
    bell_z = 0.184
    bell_y = -0.106
    for sx in (-1.0, 1.0):
        bx = sx * 0.056
        # Cast bell stanchion bracket + base flange
        b.add_box(f"Phone_BellBracket_{sx:.0f}", (0.028, 0.032, 0.052), (bx, -0.082, 0.168), M_IRON, bevel=0.002)
        b.add_cyl(f"Phone_BellPost_{sx:.0f}", 0.009, 0.034, (bx, -0.095, bell_z), M_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0008)
        # 40-seg machined brass hemispherical bell dome with rolled rim lip
        bell_prof = []
        r_bell = 0.045
        d_bell = 0.028
        # Inner rim return + rolled bead + hemispherical dome curve
        bell_prof.append((r_bell - 0.004, 0.003))
        bell_prof.append((r_bell, 0.0))
        for k in range(1, 10):
            t = k / 9.0
            ang = t * (math.pi * 0.49)
            bell_prof.append((r_bell * math.cos(ang), math.sin(ang) * d_bell))
        bell_prof.append((0.008, d_bell))
        b.add_lathe_profile(
            f"Phone_BrassBell_{sx:.0f}",
            bell_prof,
            (bx, bell_y, bell_z),
            M_BRASS,
            rot=(math.pi * 0.5, 0.0, 0.0),
            segs=40,
            cap_bottom=False,
            cap_top=True,
        )
        # Chrome washer + machined brass acorn dome nut
        b.add_cyl(f"Phone_BellWasher_{sx:.0f}", 0.011, 0.003, (bx, bell_y - d_bell - 0.001, bell_z), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0004)
        b.add_hex_bolt(f"Phone_BellAcornHex_{sx:.0f}", 0.0085, 0.008, (bx, bell_y - d_bell - 0.006, bell_z), M_BRASS)
        acorn_prof = [
            (0.0072, 0.0),
            (0.0072, 0.003),
            (0.0056, 0.0065),
            (0.0028, 0.0085),
            (0.0008, 0.0092),
        ]
        b.add_lathe_profile(
            f"Phone_BellAcornCap_{sx:.0f}",
            acorn_prof,
            (bx, bell_y - d_bell - 0.009, bell_z),
            M_BRASS,
            rot=(math.pi * 0.5, 0.0, 0.0),
            segs=24,
            cap_bottom=True,
            cap_top=True,
        )

    # Central striker clapper hammer between both bells
    b.add_box("Phone_ClapperBoss", (0.026, 0.026, 0.020), (0.0, -0.100, 0.154), M_IRON, bevel=0.002)
    b.add_cyl("Phone_ClapperRod", 0.0032, 0.044, (0.0, -0.112, 0.172), M_CHROME, rot=(math.radians(10.0), 0.0, 0.0), verts=16, bevel=0.0004)
    # Brass striker sphere
    ball_prof = []
    for k in range(11):
        ang = -math.pi * 0.5 + math.pi * k / 10.0
        ball_prof.append((max(0.0095 * math.cos(ang), 0.0006), 0.0095 * math.sin(ang)))
    b.add_lathe_profile("Phone_ClapperBall", ball_prof, (0.0, -0.116, 0.194), M_BRASS, segs=24)

    # ------------------------------------------------------------------
    # 3. REAL 3D RECESSED 10-HOLE ROTARY DIAL (36-40 SEG)
    # ------------------------------------------------------------------
    dial_z = -0.024
    dial_y = -0.155
    dial_rot = (math.pi * 0.5, 0.0, 0.0)

    # Stepped cast-iron dial mount collar & outer chrome bezel ring
    b.add_cyl("Dial_CastHousingBase", 0.066, 0.016, (0.0, dial_y - 0.006, dial_z), M_IRON, rot=dial_rot, verts=40, bevel=0.0020)
    b.add_tube_ring("Dial_ChromeOuterBezel", 0.062, 0.053, 0.012, (0.0, dial_y - 0.015, dial_z), M_CHROME, rot=dial_rot, segs=40, bevel=0.0012)
    # Cream enamel number backplate inside the recess
    b.add_cyl("Dial_EnamelNumberPlate", 0.0545, 0.004, (0.0, dial_y - 0.012, dial_z), M_CREAM, rot=dial_rot, verts=40, bevel=0.0005)
    # Recessed dark bakelite wheel dish behind the 10 chrome finger-hole rings
    b.add_tube_ring("Dial_WheelOuterWeb", 0.0525, 0.024, 0.0045, (0.0, dial_y - 0.0175, dial_z), M_BAKELITE, rot=dial_rot, segs=40, bevel=0.0006)

    # 10 distinct 3D recessed finger holes (raised beveled chrome hole rings + dark inner number dots)
    # Authentic Soviet rotary arc: 1 at upper-right (+60 deg) counter-clockwise to 0 at lower-right (-54 deg)
    hole_orbit_r = 0.039
    for hi in range(10):
        # 26.5 deg step counter-clockwise around the dial face (looking at -Y front face: +X is right, +Z is up)
        ang_deg = 62.0 + float(hi) * 26.5
        ang = math.radians(ang_deg)
        hx = math.cos(ang) * hole_orbit_r
        hz = dial_z + math.sin(ang) * hole_orbit_r
        # Raised 3D machined chrome finger-hole collar ring (32-seg)
        b.add_tube_ring(f"Dial_FingerHoleRim_{hi}", 0.0086, 0.0063, 0.0065, (hx, dial_y - 0.0205, hz), M_CHROME, rot=dial_rot, segs=32, bevel=0.0006)
        # Small dark enamel numeral pip visible inside the cream recessed hole
        b.add_cyl(f"Dial_NumberPip_{hi}", 0.0024, 0.0018, (hx, dial_y - 0.0145, hz), M_BAKELITE, rot=dial_rot, verts=16, bevel=0.0002)

    # Central chrome bezel cup + cream subscriber number card + brass center screw
    b.add_tube_ring("Dial_CenterChromeRing", 0.025, 0.0195, 0.009, (0.0, dial_y - 0.021, dial_z), M_CHROME, rot=dial_rot, segs=36, bevel=0.0009)
    b.add_cyl("Dial_CenterNumberCard", 0.0195, 0.004, (0.0, dial_y - 0.022, dial_z), M_CREAM, rot=dial_rot, verts=36, bevel=0.0004)
    b.add_cyl("Dial_CenterScrew", 0.0038, 0.004, (0.0, dial_y - 0.0245, dial_z), M_BRASS, rot=dial_rot, verts=16, bevel=0.0004)

    # Curved chrome finger-stop hook at lower-right (-46 deg)
    stop_ang = math.radians(-44.0)
    b.add_box(
        "Dial_FingerStopFoot",
        (0.014, 0.012, 0.016),
        (math.cos(stop_ang) * 0.060, dial_y - 0.018, dial_z + math.sin(stop_ang) * 0.060),
        M_CHROME,
        rot=(0.0, -stop_ang, 0.0),
        bevel=0.0012,
    )
    stop_pts = []
    for k in range(10):
        t = k / 9.0
        r_cur = 0.061 - t * 0.029
        a_cur = stop_ang + t * math.radians(14.0)
        y_cur = dial_y - 0.022 - math.sin(t * math.pi) * 0.009 - t * 0.004
        stop_pts.append((math.cos(a_cur) * r_cur, y_cur, dial_z + math.sin(a_cur) * r_cur))
    b.add_swept_tube("Dial_FingerStopHook", stop_pts, 0.0028, M_CHROME, sides=16, scale_xy=(1.2, 0.65))

    # ------------------------------------------------------------------
    # 4. SIDE FORKED CRADLE HOOK & SCULPTED BAKELITE HANDSET
    # ------------------------------------------------------------------
    # Mounted cleanly on the LEFT side (X = -0.12..-0.18) so dial stays 100% clear!
    cradle_z = 0.056
    cradle_y = -0.096
    b.add_box("Cradle_SwitchHousing", (0.024, 0.044, 0.064), (-0.126, cradle_y, cradle_z), M_IRON, bevel=0.0025)
    b.add_cyl("Cradle_RubberBellows", 0.013, 0.016, (-0.140, cradle_y, cradle_z), M_RUBBER, rot=(0.0, math.pi * 0.5, 0.0), verts=20, bevel=0.0008)
    b.add_cyl("Cradle_ArmShaft", 0.0075, 0.032, (-0.153, cradle_y, cradle_z), M_CHROME, rot=(0.0, math.pi * 0.5, 0.0), verts=20, bevel=0.0008)

    # Twin curved chrome cradle fork tines snugly hugging the handset neck right under the earpiece cup
    for fy_off in (-0.0175, 0.0175):
        fork_pts = [
            (-0.155, cradle_y, cradle_z),
            (-0.165, cradle_y + fy_off * 0.80, cradle_z - 0.005),
            (-0.176, cradle_y + fy_off * 1.02, cradle_z + 0.004),
            (-0.185, cradle_y + fy_off * 1.00, cradle_z + 0.018),
            (-0.183, cradle_y + fy_off * 0.85, cradle_z + 0.032),
        ]
        b.add_swept_tube(f"Cradle_ForkTine_{fy_off:+.2f}", fork_pts, 0.0038, M_CHROME, sides=16)

    # Sculpted Bakelite Handset seated snugly inside the fork cradle (zero floating gap!)
    hs_root = bpy.data.objects.new("Handset_Group", None)
    b.col.objects.link(hs_root)
    hs_root.parent = b.root
    hs_root.location = Vector((-0.162, -0.096, 0.006))
    hs_root.rotation_euler = Euler((0.0, math.radians(-2.5), math.radians(4.0)), "XYZ")

    # Contoured ergonomic arched bakelite handle grip (swept elliptical cross-section)
    grip_pts = []
    grip_rads = []
    for k in range(15):
        t = k / 14.0
        z_g = -0.088 + t * 0.176
        # Gentle ergonomic outward arch away from phone body (-X)
        x_g = -0.004 - math.sin(t * math.pi) * 0.018
        y_g = -math.sin(t * math.pi) * 0.006
        r_g = 0.0145 - math.sin(t * math.pi) * 0.0022
        grip_pts.append((x_g, y_g, z_g))
        grip_rads.append(r_g)
    b.add_swept_tube("Handset_BakeliteGrip", grip_pts, grip_rads, M_BAKELITE, sides=24, parent=hs_root, scale_xy=(0.78, 1.15))

    # Central spine ridge & two recessed chrome screw bosses along handset back
    for sz_b in (-0.036, 0.036):
        b.add_cyl(f"Handset_ScrewBoss_{sz_b:+.2f}", 0.0042, 0.004, (-0.028, -0.004, sz_b), M_CHROME, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=hs_root, bevel=0.0004)

    # Upper Bell-Shaped Earpiece Cup + Threaded Acoustic Cap + Perforated Grid (36-seg)
    ear_prof = [
        (0.014, 0.0),
        (0.017, 0.010),
        (0.025, 0.022),
        (0.030, 0.030),
        (0.032, 0.035),
        (0.029, 0.039),
        (0.022, 0.041),
        (0.004, 0.041),
    ]
    ear_rot = (0.0, math.radians(78.0), 0.0)
    b.add_lathe_profile("Handset_EarpieceCup", ear_prof, (-0.002, 0.0, 0.092), M_BAKELITE, rot=ear_rot, segs=36, parent=hs_root)
    b.add_tube_ring("Handset_EarpieceKnurlRing", 0.0328, 0.0285, 0.007, (0.030, 0.0, 0.098), M_BAKELITE, rot=ear_rot, segs=36, parent=hs_root, bevel=0.0006)
    b.add_cyl("Handset_EarpieceAcousticGrid", 0.013, 0.003, (0.038, 0.0, 0.100), M_CHROME, rot=ear_rot, verts=28, parent=hs_root, bevel=0.0003)

    # Lower Flared Mouthpiece Cup + Threaded Horn Cap + Acoustic Boss (36-seg)
    mouth_prof = [
        (0.014, 0.0),
        (0.017, 0.010),
        (0.024, 0.022),
        (0.029, 0.032),
        (0.031, 0.040),
        (0.025, 0.044),
        (0.015, 0.042),
        (0.004, 0.040),
    ]
    mouth_rot = (0.0, math.radians(104.0), 0.0)
    b.add_lathe_profile("Handset_MouthpieceCup", mouth_prof, (-0.002, 0.0, -0.092), M_BAKELITE, rot=mouth_rot, segs=36, parent=hs_root)
    b.add_tube_ring("Handset_MouthpieceLipRing", 0.0318, 0.0272, 0.007, (0.032, 0.0, -0.100), M_BAKELITE, rot=mouth_rot, segs=36, parent=hs_root, bevel=0.0006)
    b.add_cyl("Handset_MouthpieceGrid", 0.012, 0.003, (0.038, 0.0, -0.102), M_CHROME, rot=mouth_rot, verts=28, parent=hs_root, bevel=0.0003)

    # Handset bottom brass cord ferrule & rubber strain relief boot
    b.add_cyl("Handset_CordFerrule", 0.0085, 0.014, (-0.005, 0.0, -0.106), M_BRASS, verts=20, parent=hs_root, bevel=0.0007)
    b.add_cone("Handset_CordStrainBoot", 0.0055, 0.0078, 0.022, (-0.005, 0.0, -0.122), M_RUBBER, verts=16, parent=hs_root, bevel=0.0005)

    # ------------------------------------------------------------------
    # 5. LOWER HOUSING CABLE GLAND & REAL 3D HELICAL COILED RUBBER CORD
    # ------------------------------------------------------------------
    b.add_cyl("Phone_CordGlandBase", 0.013, 0.012, (-0.068, -0.092, -0.150), M_BRASS, verts=20, bevel=0.0008)
    b.add_hex_bolt("Phone_CordGlandHex", 0.0115, 0.010, (-0.068, -0.092, -0.159), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_cone("Phone_CordGlandBoot", 0.0055, 0.0085, 0.018, (-0.068, -0.092, -0.171), M_RUBBER, verts=16, bevel=0.0005)

    # Real 3D helical coiled rubber cord from lower housing gland to handset bottom boot
    # Stays cleanly above the writing shelf (shelf top is Z = -0.277; cord dips to Z = -0.232)
    p0 = Vector((-0.068, -0.092, -0.178))
    p1 = Vector((-0.092, -0.108, -0.242))
    p2 = Vector((-0.152, -0.112, -0.238))
    p3 = Vector((-0.165, -0.096, -0.118))

    def cubic_bezier(t):
        u = 1.0 - t
        return (u**3) * p0 + 3.0 * (u**2) * t * p1 + 3.0 * u * (t**2) * p2 + (t**3) * p3

    def cubic_bezier_tan(t):
        u = 1.0 - t
        return (3.0 * (u**2) * (p1 - p0) + 6.0 * u * t * (p2 - p1) + 3.0 * (t**2) * (p3 - p2)).normalized()

    coil_pts = []
    n_samples = 220
    n_turns = 24.0
    coil_radius = 0.0082
    prev_n = None
    prev_t = None
    for i in range(n_samples + 1):
        t = i / float(n_samples)
        c_pos = cubic_bezier(t)
        c_tan = cubic_bezier_tan(t)
        if prev_n is None:
            ref = Vector((0.0, 1.0, 0.0))
            b_v = c_tan.cross(ref).normalized()
            n_v = b_v.cross(c_tan).normalized()
        else:
            ax = prev_t.cross(c_tan)
            if ax.length > 1e-6:
                n_v = (Matrix.Rotation(prev_t.angle(c_tan), 3, ax.normalized()) @ prev_n).normalized()
            else:
                n_v = prev_n
            n_v = (n_v - c_tan * n_v.dot(c_tan)).normalized()
            b_v = c_tan.cross(n_v).normalized()
        prev_n = n_v
        prev_t = c_tan
        # Smoothly taper helix radius to 0 at both strain boots
        env = min(1.0, t / 0.09) * min(1.0, (1.0 - t) / 0.09)
        ang = t * n_turns * 2.0 * math.pi
        offset = (n_v * math.cos(ang) + b_v * math.sin(ang)) * (coil_radius * env)
        coil_pts.append(c_pos + offset)
    b.add_swept_tube("Phone_HelicalCoiledCord", coil_pts, 0.0027, M_RUBBER, sides=10)

    # ------------------------------------------------------------------
    # 6. BOLTED STEEL WRITING SHELF (Y_godot = -0.285), LOGBOOK, PENCIL & MUG
    # ------------------------------------------------------------------
    shelf_z = -0.285
    # Rear vertical wall mounting upstand flange (flush at Y = 0.0)
    b.add_box("Shelf_WallUpstand", (0.440, 0.012, 0.056), (0.0, -0.006, shelf_z + 0.022), M_IRON, bevel=0.0018)
    for sx in (-0.190, -0.068, 0.068, 0.190):
        b.add_cyl(f"Shelf_WallWasher_{sx:+.2f}", 0.0085, 0.0025, (sx, -0.013, shelf_z + 0.032), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.0003)
        b.add_hex_bolt(f"Shelf_WallBolt_{sx:+.2f}", 0.0062, 0.0075, (sx, -0.0175, shelf_z + 0.032), M_BRASS)

    # Main horizontal steel writing deck (~0.44W x 0.24D, top surface at Z = -0.277)
    b.add_box("Shelf_TopDeck", (0.440, 0.236, 0.016), (0.0, -0.122, shelf_z), M_IRON, bevel=0.0025)
    # Folded front bullnose edge trim & low raised side retention lips
    b.add_box("Shelf_FrontBullnose", (0.440, 0.012, 0.024), (0.0, -0.238, shelf_z - 0.004), M_IRON, bevel=0.0022)
    for sx in (-1.0, 1.0):
        b.add_box(f"Shelf_SideLip_{sx:.0f}", (0.008, 0.232, 0.014), (sx * 0.216, -0.122, shelf_z + 0.010), M_IRON, bevel=0.0012)

    # Two heavy gusseted L-brackets beneath shelf
    for sx in (-1.0, 1.0):
        bx = sx * 0.162
        # Vertical wall leg (flush at Y = 0.0)
        b.add_box(f"Shelf_BracketWallLeg_{sx:.0f}", (0.028, 0.012, 0.148), (bx, -0.006, shelf_z - 0.080), M_IRON, bevel=0.0018)
        # Horizontal under-shelf arm
        b.add_box(f"Shelf_BracketArm_{sx:.0f}", (0.028, 0.205, 0.014), (bx, -0.106, shelf_z - 0.014), M_IRON, bevel=0.0018)
        # 45-deg flanged diagonal support strut
        b.add_box(f"Shelf_BracketStrut_{sx:.0f}", (0.018, 0.192, 0.016), (bx, -0.098, shelf_z - 0.082), M_IRON, rot=(math.radians(-39.0), 0.0, 0.0), bevel=0.0016)
        # Gusset web plate
        b.add_box(f"Shelf_BracketWeb_{sx:.0f}", (0.008, 0.132, 0.095), (bx, -0.072, shelf_z - 0.062), M_IRON, bevel=0.0012)
        # Wall anchor hex bolts (2 per bracket)
        for bz in (shelf_z - 0.050, shelf_z - 0.125):
            b.add_hex_bolt(f"Shelf_BracketBolt_{sx:.0f}_{bz:.2f}", 0.0065, 0.008, (bx, -0.0155, bz), M_BRASS)

    shelf_top_z = shelf_z + 0.008  # -0.277

    # ------------------------------------------------------------------
    # 7. WEATHERED OPEN SHIFT LOGBOOK (CLEAN [0..1] UV) & WOODEN PENCIL
    # ------------------------------------------------------------------
    book_root = bpy.data.objects.new("Logbook_Group", None)
    b.col.objects.link(book_root)
    book_root.parent = b.root
    book_root.location = Vector((-0.056, -0.124, shelf_top_z))
    book_root.rotation_euler = Euler((0.0, 0.0, math.radians(-5.5)), "XYZ")

    # Left & right hardcover backing boards + central cloth spine
    b.add_box("Logbook_BoardL", (0.122, 0.176, 0.0045), (-0.063, 0.0, 0.0022), M_BAKELITE, parent=book_root, bevel=0.0008)
    b.add_box("Logbook_BoardR", (0.122, 0.176, 0.0045), (0.063, 0.0, 0.0022), M_BAKELITE, parent=book_root, bevel=0.0008)
    b.add_cyl("Logbook_ClothSpine", 0.0055, 0.178, (0.0, 0.0, 0.0045), M_RUBBER, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=book_root, bevel=0.0004)
    # Layered page-block thickness stacks underneath the top curved pages
    b.add_box("Logbook_PageStackL", (0.114, 0.166, 0.011), (-0.060, 0.0, 0.0095), M_CREAM, parent=book_root, bevel=0.0012)
    b.add_box("Logbook_PageStackR", (0.114, 0.166, 0.011), (0.060, 0.0, 0.0095), M_CREAM, parent=book_root, bevel=0.0012)
    # Thin cloth ribbon bookmark peeking out toward operator (-Y)
    b.add_box("Logbook_BookmarkRibbon", (0.010, 0.042, 0.0014), (0.005, -0.095, 0.0022), M_MUG, rot=(0.0, 0.0, math.radians(14.0)), parent=book_root, bevel=0.0003)

    # Top open curved 2-page spread with CLEAN [0..1] UV (preserve_uv=True!)
    # U: 0 (left -X) -> 1 (right +X); V_blender: 0 (operator side -Y) -> 1 (wall side +Y)
    # In Godot, glTF flips V so image top (0,0) lands at wall-side left (-X, +Y_blender)!
    pg_mesh = bpy.data.meshes.new("Logbook_OpenSpreadPages")
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()
    nx = 24
    ny = 8
    pg_w = 0.228
    pg_d = 0.164
    grid = []
    for iy in range(ny + 1):
        v = iy / float(ny)
        py = (v - 0.5) * pg_d
        row = []
        for ix in range(nx + 1):
            u = ix / float(nx)
            px = (u - 0.5) * pg_w
            # Authentic arched 2-page gutter dip at u=0.5, rising smoothly across each page
            half_u = abs(u - 0.5) * 2.0  # 0 at spine gutter, 1 at outer page edge
            arch = math.sin(half_u * math.pi) * 0.0065 + (1.0 - math.exp(-half_u * 6.0)) * 0.0035
            # Subtle corner wear curl on outer lower-right corner
            curl = max(0.0, (half_u - 0.72) / 0.28) * max(0.0, (0.35 - v) / 0.35) * 0.0025
            pz = 0.0150 + arch + curl
            row.append(bm.verts.new(Vector((px, py, pz))))
        grid.append(row)
    for iy in range(ny):
        for ix in range(nx):
            v00 = grid[iy][ix]
            v10 = grid[iy][ix + 1]
            v11 = grid[iy + 1][ix + 1]
            v01 = grid[iy + 1][ix]
            f = bm.faces.new((v00, v10, v11, v01))
            u0 = ix / float(nx)
            u1 = (ix + 1) / float(nx)
            v0 = iy / float(ny)
            v1 = (iy + 1) / float(ny)
            f.loops[0][uv_layer].uv = (u0, v0)
            f.loops[1][uv_layer].uv = (u1, v0)
            f.loops[2][uv_layer].uv = (u1, v1)
            f.loops[3][uv_layer].uv = (u0, v1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(pg_mesh)
    bm.free()
    pg_obj = bpy.data.objects.new("Logbook_OpenSpreadPages", pg_mesh)
    b.col.objects.link(pg_obj)
    pg_obj.parent = book_root
    b.finalize_obj(pg_obj, M_PAPER, bevel_width=0.0, preserve_uv=True)

    # Hexagonal Soviet wooden pencil resting diagonally across the right logbook page
    pen_root = bpy.data.objects.new("Pencil_Group", None)
    b.col.objects.link(pen_root)
    pen_root.parent = book_root
    pen_root.location = Vector((0.056, -0.012, 0.0265))
    pen_root.rotation_euler = Euler((0.0, math.pi * 0.5, math.radians(-28.0)), "XYZ")
    b.add_cyl("Pencil_HexShaft", 0.0040, 0.132, (0.0, 0.0, 0.0), M_PENCIL, verts=6, parent=pen_root, bevel=0.0003)
    b.add_cone("Pencil_WoodCone", 0.0040, 0.0014, 0.018, (0.0, 0.0, 0.075), M_CREAM, verts=16, parent=pen_root, bevel=0.0002)
    b.add_cone("Pencil_GraphiteTip", 0.0014, 0.0003, 0.007, (0.0, 0.0, 0.0875), M_BAKELITE, verts=12, parent=pen_root, bevel=0.0)
    b.add_cyl("Pencil_BrassFerrule", 0.0042, 0.011, (0.0, 0.0, -0.071), M_BRASS, verts=18, parent=pen_root, bevel=0.0003)
    b.add_cyl("Pencil_EraserStub", 0.0038, 0.007, (0.0, 0.0, -0.079), M_RUBBER, verts=16, parent=pen_root, bevel=0.0004)

    # ------------------------------------------------------------------
    # 8. CHIPPED SOVIET ENAMEL MUG (HOLLOW CUP + ROLLED RIM + C-HANDLE)
    # ------------------------------------------------------------------
    mug_root = bpy.data.objects.new("EnamelMug_Group", None)
    b.col.objects.link(mug_root)
    mug_root.parent = b.root
    mug_root.location = Vector((0.146, -0.140, shelf_top_z))
    mug_root.rotation_euler = Euler((0.0, 0.0, math.radians(32.0)), "XYZ")

    # 36-seg true hollow lathed enamel cup with recessed foot & rolled rim
    mug_prof = [
        (0.036, 0.001),
        (0.0385, 0.004),
        (0.0405, 0.014),
        (0.0410, 0.076),
        (0.0428, 0.080),
        (0.0425, 0.084),
        (0.0390, 0.0845),
        (0.0368, 0.080),
        (0.0362, 0.009),
        (0.003, 0.008),
    ]
    b.add_lathe_profile("Mug_HollowCup", mug_prof, (0.0, 0.0, 0.0), M_MUG, segs=36, cap_bottom=True, cap_top=True, parent=mug_root)
    # Classic dark rolled lip enamel band around mug top
    b.add_tube_ring("Mug_DarkRimBand", 0.0432, 0.0382, 0.0042, (0.0, 0.0, 0.0832), M_BAKELITE, segs=36, parent=mug_root, bevel=0.0006)
    # Smooth 20-segment curved C-shaped stamped steel handle + upper/lower weld tabs
    handle_pts = []
    for k in range(21):
        t = k / 20.0
        ang = math.radians(82.0) - t * math.radians(164.0)
        hx = 0.039 + max(0.0, math.cos(ang)) * 0.031
        hz = 0.044 + math.sin(ang) * 0.025
        handle_pts.append((hx, 0.0, hz))
    b.add_swept_tube("Mug_CHandle", handle_pts, 0.0046, M_MUG, sides=16, parent=mug_root, scale_xy=(0.62, 1.35))
    b.add_box("Mug_HandleWeldTop", (0.006, 0.014, 0.012), (0.0405, 0.0, 0.0685), M_MUG, parent=mug_root, bevel=0.0008)
    b.add_box("Mug_HandleWeldBot", (0.006, 0.014, 0.012), (0.0405, 0.0, 0.0195), M_MUG, parent=mug_root, bevel=0.0008)

    return b.finalize_and_export(OUT_PHONE, "Tash1319", cube_size=0.35)


# ==============================================================================
# ASSET B: SOVIET DP-6 WALL RADIATION DOSIMETER CABINET
# ==============================================================================
def build_dp6_dosimeter_cabinet():
    b = CADBuilder("SovietDP6DosimeterCabinet")

    # Clean distinct material slots matching @hallway remapping spec
    M_CABINET = b.make_mat("enamel_cabinet", (0.20, 0.26, 0.22, 1.0), 0.25, 0.52)
    M_IRON = b.make_mat("cast_iron", (0.11, 0.12, 0.125, 1.0), 0.80, 0.54)
    M_CHROME = b.make_mat("chrome_bezel", (0.76, 0.78, 0.80, 1.0), 0.94, 0.20)
    M_BRASS = b.make_mat("brass", (0.64, 0.46, 0.16, 1.0), 0.86, 0.34)
    M_BAKELITE = b.make_mat("bakelite", (0.045, 0.045, 0.048, 1.0), 0.08, 0.30)
    M_GLASS = b.make_mat("glass_window", (0.78, 0.86, 0.82, 1.0), 0.05, 0.08, alpha=0.32)
    M_DIAL = b.make_mat("meter_dial", (0.86, 0.82, 0.69, 1.0), 0.02, 0.52)
    M_J_RED = b.make_mat("jewel_red", (0.78, 0.10, 0.08, 1.0), 0.05, 0.16, emission=(0.9, 0.14, 0.10, 1.0), emission_strength=0.6)
    M_J_AMBER = b.make_mat("jewel_amber", (0.84, 0.52, 0.08, 1.0), 0.05, 0.16, emission=(0.95, 0.60, 0.12, 1.0), emission_strength=0.6)
    M_J_GREEN = b.make_mat("jewel_green", (0.14, 0.72, 0.28, 1.0), 0.05, 0.16, emission=(0.20, 0.85, 0.34, 1.0), emission_strength=0.6)
    M_CABLE = b.make_mat("armored_cable", (0.28, 0.30, 0.31, 1.0), 0.76, 0.48)

    # Coordinate reminder: Blender Y = 0.0 is wall backplane; front projects into -Y (Godot +Z).
    # Cabinet centered on (X = 0.0, Z = 0.0); ~0.34W x 0.44H x 0.16D.

    # ------------------------------------------------------------------
    # 1. WALL MOUNTING FLANGE, CABINET SHELL, HINGED DOOR & PIANO HINGE
    # ------------------------------------------------------------------
    b.add_box("DP6_WallGasket", (0.372, 0.005, 0.472), (0.0, -0.0025, 0.0), M_BAKELITE, bevel=0.0006)
    b.add_box("DP6_WallMountFlange", (0.382, 0.012, 0.482), (0.0, -0.009, 0.0), M_IRON, bevel=0.0020)

    # 6 bolted wall anchor ears + hex bolts + chrome washers (top/mid/bottom on L & R)
    for sx in (-1.0, 1.0):
        for bz in (-0.215, 0.0, 0.215):
            bx = sx * 0.174
            b.add_cyl(f"DP6_FlangeWasher_{sx:.0f}_{bz:+.2f}", 0.009, 0.0025, (bx, -0.016, bz), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.0003)
            b.add_hex_bolt(f"DP6_FlangeBolt_{sx:.0f}_{bz:+.2f}", 0.0068, 0.008, (bx, -0.0205, bz), M_BRASS)

    # Main sheet-metal cabinet body (0.336W x 0.436H x 0.128D, Y = -0.014..-0.142)
    b.add_box("DP6_CabinetBody", (0.336, 0.128, 0.436), (0.0, -0.078, 0.0), M_CABINET, bevel=0.0055, segments=3)
    # Recessed perimeter door seal gasket (4 outer strips so the center meter aperture stays 100% open!)
    b.add_box("DP6_DoorSealTop", (0.324, 0.008, 0.012), (0.0, -0.144, 0.208), M_BAKELITE, bevel=0.0008)
    b.add_box("DP6_DoorSealBot", (0.324, 0.008, 0.012), (0.0, -0.144, -0.208), M_BAKELITE, bevel=0.0008)
    b.add_box("DP6_DoorSealL", (0.012, 0.008, 0.408), (-0.156, -0.144, 0.0), M_BAKELITE, bevel=0.0008)
    b.add_box("DP6_DoorSealR", (0.012, 0.008, 0.408), (0.156, -0.144, 0.0), M_BAKELITE, bevel=0.0008)

    # Single-piece seamless chamfered front hinged door with TRUE cut recessed meter aperture!
    # Door outer: X = -0.165..+0.165, Z = -0.215..+0.215, Y = -0.146..-0.166 (thickness 0.020)
    # Cutout hole: X = -0.104..+0.104, Z = +0.024..+0.156 (center Z = +0.090, 0.208W x 0.132H)
    door_mesh = bpy.data.meshes.new("DP6_SeamlessHingedDoor")
    bm = bmesh.new()
    y_back = -0.146
    y_front = -0.166
    outer_pts = [(-0.165, -0.215), (0.165, -0.215), (0.165, 0.215), (-0.165, 0.215)]
    inner_pts = [(-0.104, 0.024), (0.104, 0.024), (0.104, 0.156), (-0.104, 0.156)]
    of_v = [bm.verts.new(Vector((x, y_front, z))) for x, z in outer_pts]
    if_v = [bm.verts.new(Vector((x, y_front, z))) for x, z in inner_pts]
    ob_v = [bm.verts.new(Vector((x, y_back, z))) for x, z in outer_pts]
    ib_v = [bm.verts.new(Vector((x, y_back, z))) for x, z in inner_pts]
    for i in range(4):
        ni = (i + 1) % 4
        # Front face quads (4 mitered bridge quads = zero horizontal seams!)
        bm.faces.new((of_v[i], of_v[ni], if_v[ni], if_v[i]))
        # Back face quads
        bm.faces.new((ib_v[i], ib_v[ni], ob_v[ni], ob_v[i]))
        # Outer rim walls
        bm.faces.new((ob_v[i], ob_v[ni], of_v[ni], of_v[i]))
        # Inner aperture walls
        bm.faces.new((if_v[i], if_v[ni], ib_v[ni], ib_v[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(door_mesh)
    bm.free()
    door_obj = bpy.data.objects.new("DP6_SeamlessHingedDoor", door_mesh)
    b.col.objects.link(door_obj)
    door_obj.parent = b.root
    b.finalize_obj(door_obj, M_CABINET, bevel_width=0.0032, segments=2)

    # Subtle recessed border rib along door edges + top drip hood brow
    b.add_box("DP6_TopDripVisor", (0.342, 0.036, 0.010), (0.0, -0.152, 0.220), M_CABINET, rot=(math.radians(-10.0), 0.0, 0.0), bevel=0.0018)

    # Left-edge multi-knuckle Piano Hinge (9 alternating knuckles + continuous chrome pin)
    hinge_x = -0.171
    hinge_y = -0.151
    b.add_cyl("DP6_PianoHingePin", 0.0042, 0.402, (hinge_x, hinge_y, 0.0), M_CHROME, verts=16, bevel=0.0005)
    for ki in range(9):
        kz = -0.172 + ki * 0.043
        kmat = M_CHROME if (ki % 2 == 0) else M_IRON
        b.add_cyl(f"DP6_PianoKnuckle_{ki}", 0.0078, 0.039, (hinge_x, hinge_y, kz), kmat, verts=18, bevel=0.0008)
        b.add_box(f"DP6_PianoLeaf_{ki}", (0.012, 0.018, 0.036), (hinge_x + 0.006, hinge_y + (0.008 if ki % 2 == 0 else -0.008), kz), kmat, bevel=0.0008)

    # Right-edge Cam Latch Handle & Padlock Hasp
    latch_z = -0.018
    b.add_box("DP6_LatchBody", (0.018, 0.032, 0.056), (0.172, -0.146, latch_z), M_IRON, bevel=0.0020)
    b.add_cyl("DP6_LatchCamBarrel", 0.010, 0.014, (0.166, -0.168, latch_z), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0008)
    b.add_box("DP6_LatchHandleBar", (0.012, 0.012, 0.052), (0.166, -0.178, latch_z - 0.016), M_CHROME, bevel=0.0016)
    b.add_box("DP6_PadlockHaspBase", (0.014, 0.024, 0.026), (0.172, -0.132, latch_z + 0.048), M_IRON, bevel=0.0015)
    b.add_tube_ring("DP6_PadlockStaple", 0.012, 0.007, 0.007, (0.181, -0.134, latch_z + 0.048), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), segs=20, bevel=0.0005)

    # Recessed Cooling Louver Stacks on BOTH Left & Right Cabinet Sides
    for sx in (-1.0, 1.0):
        lx = sx * 0.169
        b.add_box(f"DP6_LouverFrame_{sx:.0f}", (0.008, 0.078, 0.128), (lx, -0.074, 0.072), M_IRON, bevel=0.0012)
        for li in range(5):
            lz = 0.028 + li * 0.022
            b.add_box(
                f"DP6_LouverSlat_{sx:.0f}_{li}",
                (0.010, 0.068, 0.011),
                (lx + sx * 0.003, -0.074, lz),
                M_CABINET,
                rot=(0.0, sx * math.radians(26.0), 0.0),
                bevel=0.0010,
            )

    # Top & Bottom Brass Conduit Compression Glands (top entry OFFSET laterally at X = +0.112 so conduits NEVER slice centered plaque!)
    for gname, gx, gz, flip in [
        ("TopActive", 0.112, 0.222, 1.0),
        ("TopSparePlug", -0.112, 0.222, 1.0),
        ("BotDrain", 0.0, -0.222, -1.0),
    ]:
        b.add_cyl(f"DP6_GlandBase_{gname}", 0.019, 0.012, (gx, -0.056, gz), M_BRASS, verts=24, bevel=0.001)
        b.add_hex_bolt(f"DP6_GlandHex_{gname}", 0.017, 0.014, (gx, -0.056, gz + flip * 0.012), M_BRASS, rot=(0.0, 0.0, 0.0))
        b.add_cyl(f"DP6_GlandCap_{gname}", 0.013, 0.016, (gx, -0.056, gz + flip * 0.025), M_BRASS, verts=24, bevel=0.001)

    # ------------------------------------------------------------------
    # 2. RECESSED BEVELED GLASS WINDOW, CURVED MICROAMMETER DIAL & 3D NEEDLE
    # ------------------------------------------------------------------
    win_z = 0.090
    # Dark cast-iron recessed meter well seated cleanly INSIDE the door aperture (ahead of CabinetBody Y=-0.142!)
    b.add_box("DP6_MeterWellBack", (0.208, 0.006, 0.132), (0.0, -0.143, win_z), M_IRON, bevel=0.0008)
    b.add_box("DP6_MeterWellTop", (0.208, 0.024, 0.006), (0.0, -0.154, win_z + 0.064), M_IRON, bevel=0.0006)
    b.add_box("DP6_MeterWellBot", (0.208, 0.024, 0.006), (0.0, -0.154, win_z - 0.064), M_IRON, bevel=0.0006)
    b.add_box("DP6_MeterWellL", (0.006, 0.024, 0.126), (-0.102, -0.154, win_z), M_IRON, bevel=0.0006)
    b.add_box("DP6_MeterWellR", (0.006, 0.024, 0.126), (0.102, -0.154, win_z), M_IRON, bevel=0.0006)

    # Recessed gently curved Analog Microammeter Dial Face (meter_dial, preserve_uv=True!)
    # Facing -Y Blender (Godot +Z): U=0 at left (-X), U=1 at right (+X), V=0 at bottom (-Z), V=1 at top (+Z)
    dial_mesh = bpy.data.meshes.new("DP6_MicroammeterDialFace")
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()
    dnx = 18
    dnz = 8
    dw = 0.196
    dh = 0.120
    dgrid = []
    for iz in range(dnz + 1):
        v = iz / float(dnz)
        pz = win_z + (v - 0.5) * dh
        row = []
        for ix in range(dnx + 1):
            u = ix / float(dnx)
            px = (u - 0.5) * dw
            # Subtle concave vintage Soviet meter dial curve (center Y=-0.148, edges Y=-0.152)
            curve_y = -0.148 - (2.0 * (u - 0.5)) ** 2 * 0.0042
            row.append(bm.verts.new(Vector((px, curve_y, pz))))
        dgrid.append(row)
    for iz in range(dnz):
        for ix in range(dnx):
            v00 = dgrid[iz][ix]
            v10 = dgrid[iz][ix + 1]
            v11 = dgrid[iz + 1][ix + 1]
            v01 = dgrid[iz + 1][ix]
            f = bm.faces.new((v00, v10, v11, v01))
            u0 = ix / float(dnx)
            u1 = (ix + 1) / float(dnx)
            v0 = iz / float(dnz)
            v1 = (iz + 1) / float(dnz)
            f.loops[0][uv_layer].uv = (u0, v0)
            f.loops[1][uv_layer].uv = (u1, v0)
            f.loops[2][uv_layer].uv = (u1, v1)
            f.loops[3][uv_layer].uv = (u0, v1)
    # Ensure front normal points strictly toward -Y (Godot +Z)
    for f in bm.faces:
        if f.normal.y > 0.0:
            f.normal_flip()
    bm.to_mesh(dial_mesh)
    bm.free()
    dial_obj = bpy.data.objects.new("DP6_MicroammeterDialFace", dial_mesh)
    b.col.objects.link(dial_obj)
    dial_obj.parent = b.root
    b.finalize_obj(dial_obj, M_DIAL, bevel_width=0.0, preserve_uv=True)

    # Physical 3D Indicator Needle, Brass Pivot Hub, Zero-Stop & Red Limit Pin
    piv_z = win_z - 0.044
    piv_y = -0.1545
    b.add_cyl("DP6_NeedlePivotHub", 0.011, 0.008, (0.0, piv_y, piv_z), M_BAKELITE, rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0008)
    b.add_cyl("DP6_NeedleBrassCap", 0.0062, 0.005, (0.0, piv_y - 0.004, piv_z), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0005)
    # Tapered 3D indicator needle pivoted dead-center at (0, piv_y, piv_z), angled +22 deg toward active scale
    needle_ang = math.radians(22.0)
    b.add_cone(
        "DP6_IndicatorNeedle",
        0.0022,
        0.0006,
        0.086,
        (math.sin(needle_ang) * 0.041, piv_y - 0.002, piv_z + math.cos(needle_ang) * 0.041),
        M_BAKELITE,
        rot=(0.0, needle_ang, 0.0),
        verts=12,
        bevel=0.0002,
    )
    b.add_box(
        "DP6_NeedleCounterweight",
        (0.004, 0.0025, 0.014),
        (-math.sin(needle_ang) * 0.009, piv_y - 0.002, piv_z - math.cos(needle_ang) * 0.009),
        M_BRASS,
        rot=(0.0, needle_ang, 0.0),
        bevel=0.0003,
    )
    # Left zero-stop pin & right red alarm limit pin
    b.add_cyl("DP6_ZeroStopPin", 0.0022, 0.010, (-0.068, -0.154, win_z - 0.012), M_CHROME, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, bevel=0.0003)
    b.add_cyl("DP6_RedLimitPin", 0.0032, 0.011, (0.064, -0.1545, win_z + 0.008), M_J_RED, rot=(math.pi * 0.5, 0.0, 0.0), verts=14, bevel=0.0004)

    # Recessed Beveled Glass Window Pane (cleanly ahead of needle Y=-0.158, recessed inside chrome bezel Y=-0.174!)
    b.add_box("DP6_MeterGlassWindow", (0.204, 0.0035, 0.126), (0.0, -0.1635, win_z), M_GLASS, bevel=0.0006)

    # Bolted 4-Screw Stepped Chrome Window Bezel Frame
    b.add_box("DP6_BezelTop", (0.236, 0.014, 0.018), (0.0, -0.168, win_z + 0.069), M_CHROME, bevel=0.0020)
    b.add_box("DP6_BezelBot", (0.236, 0.014, 0.018), (0.0, -0.168, win_z - 0.069), M_CHROME, bevel=0.0020)
    b.add_box("DP6_BezelL", (0.018, 0.014, 0.124), (-0.109, -0.168, win_z), M_CHROME, bevel=0.0020)
    b.add_box("DP6_BezelR", (0.018, 0.014, 0.124), (0.109, -0.168, win_z), M_CHROME, bevel=0.0020)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(
                f"DP6_BezelScrew_{sx:.0f}_{sz:.0f}",
                0.0048,
                0.005,
                (sx * 0.109, -0.1755, win_z + sz * 0.069),
                M_CHROME,
                rot=(math.pi * 0.5, 0.0, 0.0),
                verts=18,
                bevel=0.0006,
            )

    # ------------------------------------------------------------------
    # 3. THREE PHYSICAL CHROME-BEZELED FRESNEL INDICATOR JEWELS
    # ------------------------------------------------------------------
    jewel_z = -0.026
    jewel_rot = (math.pi * 0.5, 0.0, 0.0)
    # 3-tier faceted Fresnel domed lens profile (concentric optical steps catch highlights!)
    fresnel_prof = [
        (0.0145, 0.0),
        (0.0145, 0.005),
        (0.0124, 0.0065),
        (0.0126, 0.0105),
        (0.0096, 0.0125),
        (0.0098, 0.0158),
        (0.0060, 0.0185),
        (0.0020, 0.0200),
    ]
    for jname, jx, jmat in [
        ("Red", -0.094, M_J_RED),
        ("Amber", 0.0, M_J_AMBER),
        ("Green", 0.094, M_J_GREEN),
    ]:
        # Cast mounting collar + brass hex retaining nut
        b.add_cyl(f"DP6_JewelCollar_{jname}", 0.023, 0.005, (jx, -0.168, jewel_z), M_IRON, rot=jewel_rot, verts=28, bevel=0.0008)
        b.add_hex_bolt(f"DP6_JewelHexNut_{jname}", 0.021, 0.007, (jx, -0.172, jewel_z), M_BRASS)
        # Stepped knurled chrome bezel shroud (36-seg fluted ring!)
        b.add_fluted_knob(
            f"DP6_JewelChromeBezel_{jname}",
            0.0185,
            0.0009,
            18,
            0.012,
            (jx, -0.179, jewel_z),
            M_CHROME,
            rot=jewel_rot,
            segs_per_flute=2,
        )
        b.add_tube_ring(f"DP6_JewelInnerRing_{jname}", 0.0172, 0.0146, 0.006, (jx, -0.184, jewel_z), M_CHROME, rot=jewel_rot, segs=36, bevel=0.0006)
        # Physical faceted Fresnel glass jewel lens
        b.add_lathe_profile(f"DP6_JewelLens_{jname}", fresnel_prof, (jx, -0.181, jewel_z), jmat, rot=jewel_rot, segs=36)
        # Small dark stamped legend plate directly beneath each lamp
        b.add_box(f"DP6_JewelLegendPlate_{jname}", (0.044, 0.003, 0.014), (jx, -0.167, jewel_z - 0.032), M_IRON, bevel=0.0005)

    # ------------------------------------------------------------------
    # 4. LOWER CONTROL DECK: TOGGLE SWITCH, 36-SEG KNURLED KNOB & TEST BUTTON
    # ------------------------------------------------------------------
    deck_z = -0.130
    b.add_box("DP6_ControlSubPlate", (0.282, 0.006, 0.112), (0.0, -0.168, deck_z), M_IRON, bevel=0.0014)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_cyl(
                f"DP6_DeckScrew_{sx:.0f}_{sz:.0f}",
                0.0038,
                0.004,
                (sx * 0.130, -0.172, deck_z + sz * 0.046),
                M_CHROME,
                rot=(math.pi * 0.5, 0.0, 0.0),
                verts=14,
                bevel=0.0004,
            )

    # 4A. Left (X = -0.088): Armored Toggle Switch (Bat Handle + Chrome U-Guard + Hex Nut)
    tx = -0.088
    b.add_cyl("DP6_ToggleBushing", 0.010, 0.012, (tx, -0.175, deck_z), M_BRASS, rot=jewel_rot, verts=20, bevel=0.0006)
    b.add_hex_bolt("DP6_ToggleHexNut", 0.0125, 0.006, (tx, -0.174, deck_z), M_BRASS)
    b.add_cyl("DP6_ToggleBoot", 0.007, 0.008, (tx, -0.182, deck_z), M_BAKELITE, rot=jewel_rot, verts=16, bevel=0.0005)
    # Tapered chrome bat handle tilted up 22 deg
    b.add_cone(
        "DP6_ToggleBatHandle",
        0.0028,
        0.0054,
        0.030,
        (tx, -0.197, deck_z + 0.006),
        M_CHROME,
        rot=(math.pi * 0.5 + math.radians(22.0), 0.0, 0.0),
        verts=24,
        bevel=0.0006,
    )
    # Chrome U-shaped safety bump guards flanking the toggle
    for ux_off in (-0.017, 0.017):
        u_pts = [
            (tx + ux_off, -0.170, deck_z - 0.016),
            (tx + ux_off, -0.204, deck_z - 0.014),
            (tx + ux_off, -0.210, deck_z),
            (tx + ux_off, -0.204, deck_z + 0.014),
            (tx + ux_off, -0.170, deck_z + 0.016),
        ]
        b.add_swept_tube(f"DP6_ToggleGuard_{ux_off:+.2f}", u_pts, 0.0024, M_CHROME, sides=12)

    # 4B. Center (X = 0.0): 36-Seg Fluted Knurled Zero-Adjust Rotary Knob + Skirt + Pointer
    b.add_cyl("DP6_KnobScaleRing", 0.038, 0.003, (0.0, -0.172, deck_z), M_CHROME, rot=jewel_rot, verts=36, bevel=0.0005)
    b.add_cone("DP6_KnobSkirt", 0.032, 0.025, 0.011, (0.0, -0.178, deck_z), M_BAKELITE, rot=jewel_rot, verts=36, bevel=0.0008)
    b.add_hex_bolt("DP6_KnobCollarNut", 0.016, 0.006, (0.0, -0.175, deck_z), M_BRASS)
    b.add_fluted_knob(
        "DP6_ZeroAdjustKnob",
        0.0225,
        0.0018,
        18,
        0.026,
        (0.0, -0.195, deck_z),
        M_BAKELITE,
        rot=jewel_rot,
        segs_per_flute=2,
    )
    b.add_cyl("DP6_KnobChromeCap", 0.014, 0.004, (0.0, -0.2085, deck_z), M_CHROME, rot=jewel_rot, verts=36, bevel=0.0005)
    # Crisp white/chrome pointer index bar angled at +28 deg
    b.add_box(
        "DP6_KnobPointerBar",
        (0.0042, 0.006, 0.022),
        (-0.0045, -0.209, deck_z + 0.0085),
        M_CHROME,
        rot=(0.0, math.radians(-28.0), 0.0),
        bevel=0.0005,
    )

    # 4C. Right (X = +0.088): Calibration Test Push-Button
    px = 0.088
    b.add_hex_bolt("DP6_CalibHexNut", 0.0155, 0.007, (px, -0.174, deck_z), M_BRASS)
    b.add_tube_ring("DP6_CalibChromeShroud", 0.0155, 0.0112, 0.016, (px, -0.184, deck_z), M_CHROME, rot=jewel_rot, segs=36, bevel=0.0008)
    b.add_cyl("DP6_CalibPlunger", 0.0102, 0.018, (px, -0.189, deck_z), M_BAKELITE, rot=jewel_rot, verts=36, bevel=0.0016)
    b.add_cyl("DP6_CalibRedTip", 0.0072, 0.004, (px, -0.198, deck_z), M_J_RED, rot=jewel_rot, verts=28, bevel=0.0006)

    # ------------------------------------------------------------------
    # 5. SIDE BRAIDED ARMORED SENSOR CABLE & BOLTED WALL JUNCTION CLAMP
    # ------------------------------------------------------------------
    gland_z = -0.120
    gland_y = -0.072
    side_rot = (0.0, math.pi * 0.5, 0.0)
    # Brass side cable gland on right cabinet wall (X = +0.168)
    b.add_cyl("DP6_SideGlandBase", 0.016, 0.012, (0.174, gland_y, gland_z), M_BRASS, rot=side_rot, verts=24, bevel=0.0008)
    b.add_hex_bolt("DP6_SideGlandHex", 0.015, 0.012, (0.184, gland_y, gland_z), M_BRASS, rot=side_rot)
    b.add_cyl("DP6_SideGlandNut", 0.0115, 0.014, (0.195, gland_y, gland_z), M_BRASS, rot=side_rot, verts=24, bevel=0.0008)
    b.add_cone("DP6_SideGlandBoot", 0.0082, 0.0105, 0.018, (0.207, gland_y, gland_z), M_BAKELITE, rot=side_rot, verts=18, bevel=0.0005)

    # Bolted Wall Junction Clamp Box seated flush on the wall (Y = 0.0) at X = +0.252, Z = -0.155
    jx = 0.252
    jz = -0.155
    b.add_box("DP6_WallJuncFlange", (0.076, 0.010, 0.092), (jx, -0.005, jz), M_IRON, bevel=0.0014)
    b.add_box("DP6_WallJuncBox", (0.056, 0.044, 0.068), (jx, -0.026, jz), M_CABINET, bevel=0.0025)
    b.add_box("DP6_WallJuncLid", (0.058, 0.008, 0.070), (jx, -0.050, jz), M_IRON, bevel=0.0014)
    for sz_j in (-0.038, 0.038):
        b.add_hex_bolt(f"DP6_WallJuncBolt_{sz_j:+.2f}", 0.0052, 0.007, (jx, -0.013, jz + sz_j), M_BRASS)
    for sx_l in (-0.021, 0.021):
        for sz_l in (-0.026, 0.026):
            b.add_cyl(f"DP6_WallJuncLidScrew_{sx_l:+.2f}_{sz_l:+.2f}", 0.0026, 0.004, (jx + sx_l, -0.0545, jz + sz_l), M_CHROME, rot=jewel_rot, verts=12, bevel=0.0003)
    # Bottom brass compression gland on wall junction box receiving the armored sensor cable
    b.add_hex_bolt("DP6_JuncGlandHex", 0.012, 0.010, (jx, -0.028, jz - 0.039), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_cyl("DP6_JuncGlandCollar", 0.0095, 0.012, (jx, -0.028, jz - 0.049), M_BRASS, verts=20, bevel=0.0006)
    # Corrugated / braided armored sensor cable sweeping from cabinet side gland down & into wall junction box
    cp0 = Vector((0.212, gland_y, gland_z))
    cp1 = Vector((0.258, -0.066, -0.145))
    cp2 = Vector((0.268, -0.024, -0.258))
    cp3 = Vector((jx, -0.028, jz - 0.052))

    def cable_pt(t):
        u = 1.0 - t
        return (u**3) * cp0 + 3.0 * (u**2) * t * cp1 + 3.0 * u * (t**2) * cp2 + (t**3) * cp3

    c_pts = []
    c_rads = []
    n_c = 72
    for i in range(n_c + 1):
        t = i / float(n_c)
        c_pts.append(cable_pt(t))
        # Fine armored metallic spiral corrugation ribs along flex conduit
        env = min(1.0, t / 0.06) * min(1.0, (1.0 - t) / 0.06)
        c_rads.append(0.0072 * (1.0 + 0.10 * env * math.sin(t * 28.0 * 2.0 * math.pi)))
    b.add_swept_tube("DP6_ArmoredSensorCable", c_pts, c_rads, M_CABLE, sides=20)

    # Bolted steel U-clamp saddle seated directly over the lowest bend of the armored cable flush against wall!
    p_cl = cable_pt(0.68)
    b.add_box("DP6_CableClampBase", (0.034, 0.008, 0.026), (p_cl.x, -0.004, p_cl.z), M_IRON, bevel=0.0010)
    b.add_box("DP6_CableClampSpacer", (0.020, max(0.008, abs(p_cl.y) - 0.008), 0.016), (p_cl.x, p_cl.y * 0.5, p_cl.z), M_IRON, bevel=0.0008)
    b.add_cyl("DP6_CableClampArch", 0.0110, 0.016, (p_cl.x, p_cl.y, p_cl.z), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=16, bevel=0.0008)
    b.add_hex_bolt("DP6_CableClampBolt", 0.0048, 0.007, (p_cl.x, -0.011, p_cl.z + 0.011), M_BRASS)

    return b.finalize_and_export(OUT_DP6, "DP6", cube_size=0.35)


if __name__ == "__main__":
    info_phone = build_tash1319_wall_phone()
    info_dp6 = build_dp6_dosimeter_cabinet()
    print("[FORGE-DONE] Both 80-120+ part Sector 84 corridor wall prop .glb assemblies exported & verified.")
