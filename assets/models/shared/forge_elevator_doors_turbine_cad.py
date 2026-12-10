"""Blender 5.3 Hard-Surface CAD Forge: Batch 6 Elevator, Technical/Blast Doors & Turbine Add-Ons (13 GLB Assemblies).

Exports THIRTEEN 85-140+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/shared/:
  1.  soviet_caged_crimson_beacon.glb     (Y=0..0.75m, preserved pivot BeaconRotor at (0,0.38,0), K-500 & 3x Aux Skids)
  2.  soviet_emergency_trip_lever.glb     (floor Y=0, preserved pivot TripSpakerPivot at (0,1.24,0), K-500 pedestal)
  3.  soviet_manifold_gauge_tree.glb      (floor Y=0..2.22m, 22-deg angled panel + isolation valves & handwheels)
  4.  soviet_technical_side_door.glb      (wall flush Z=0, front +Z, 6x shared corridor armored doors + viewport/closer)
  5.  soviet_south_security_door_frame.glb(South Corridor Hero frame, concrete arch, jambs, sill, KPP-84 interlock box)
  6.  soviet_south_security_door_leaf.glb (hinge pivot (0,0,0), preserved pivot SouthDoorWheelPivot at (0.73,0.90,0.095))
  7.  soviet_radiation_blast_door_frame.glb (2x North Hallway centered frame, 3.10m clear width x 2.87m H x 0.78m D)
  8.  soviet_radiation_blast_door_leaf_l.glb (hinge pivot (0,0,0), preserved pivot BlastDoorWheelPivot at (+1.16,1.18,0))
  9.  soviet_radiation_blast_door_leaf_r.glb (hinge pivot (0,0,0), preserved pivot BlastDoorWheelPivot at (-1.16,1.18,0))
  10. soviet_elevator_landing_portal.glb  (4x floor portals at (2.43, 0, -40.0), threshold, architrave, ind/call housings)
  11. soviet_elevator_sliding_door_leaf.glb (10x door panels, 0.046 X x 2.36 Y x 0.65 Z, true cutout vision slit & rollers)
  12. soviet_elevator_cab_interior.glb    (centered (0,0,0) -> (4.04, 0, -39.71), coffered cab walls, rails, escape hatch)
  13. soviet_elevator_cab_console.glb     (back flush Z=0, front +Z, 1.12W x 1.08H, hollow CRT bezel, collars, conduits)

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
        """Create beveled box where `size` is in Godot (width_X, height_Y, depth_Z)."""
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

    def add_swept_tube(self, name, pts, radii, mat, sides=14, closed=False, parent=None, cap_ends=True):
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


def standard_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.09, 0.10, 0.10, 1.0), metallic=0.82, roughness=0.52),
        "forged_steel": b.make_mat("forged_steel", (0.28, 0.30, 0.31, 1.0), metallic=0.88, roughness=0.36),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.64, 0.67, 0.69, 1.0), metallic=0.94, roughness=0.22),
        "brass": b.make_mat("brass", (0.58, 0.44, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.56),
        "armor_door": b.make_mat("armor_door", (0.12, 0.15, 0.14, 1.0), metallic=0.42, roughness=0.54),
        "tread_plate": b.make_mat("tread_plate", (0.18, 0.20, 0.21, 1.0), metallic=0.76, roughness=0.46),
        "concrete_plinth": b.make_mat("concrete_plinth", (0.26, 0.27, 0.26, 1.0), metallic=0.04, roughness=0.86),
        "alarm_red": b.make_mat("alarm_red", (0.48, 0.08, 0.07, 1.0), metallic=0.15, roughness=0.46),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.62, 0.42, 0.07, 1.0), metallic=0.12, roughness=0.48),
        "bakelite": b.make_mat("bakelite", (0.06, 0.055, 0.055, 1.0), metallic=0.04, roughness=0.36),
        "rubber_black": b.make_mat("rubber_black", (0.05, 0.05, 0.055, 1.0), metallic=0.02, roughness=0.82),
        "galvanized_steel": b.make_mat("galvanized_steel", (0.40, 0.43, 0.44, 1.0), metallic=0.78, roughness=0.42),
        "console_face": b.make_mat("console_face", (0.10, 0.12, 0.11, 1.0), metallic=0.32, roughness=0.48),
        "glass_window": b.make_mat("glass_window", (0.70, 0.80, 0.76, 1.0), metallic=0.05, roughness=0.08, alpha=0.26),
        "fresnel_glass": b.make_mat("fresnel_glass", (0.82, 0.12, 0.10, 1.0), metallic=0.04, roughness=0.10, alpha=0.45, emission=(0.88, 0.14, 0.12, 1.0), emission_strength=0.6),
        "beacon_core": b.make_mat("beacon_core", (1.0, 0.24, 0.18, 1.0), metallic=0.0, roughness=0.18, emission=(1.0, 0.18, 0.14, 1.0), emission_strength=4.5),
        "interior_amber": b.make_mat("interior_amber", (0.76, 0.46, 0.18, 1.0), metallic=0.0, roughness=0.45, emission=(0.76, 0.46, 0.18, 1.0), emission_strength=0.45),
        "jewel_amber": b.make_mat("jewel_amber", (0.72, 0.48, 0.08, 1.0), metallic=0.04, roughness=0.14, emission=(1.0, 0.68, 0.04, 1.0), emission_strength=1.1),
        "jewel_red": b.make_mat("jewel_red", (0.66, 0.10, 0.08, 1.0), metallic=0.04, roughness=0.14, emission=(1.0, 0.16, 0.14, 1.0), emission_strength=1.2),
        "porcelain_white": b.make_mat("porcelain_white", (0.76, 0.74, 0.68, 1.0), metallic=0.02, roughness=0.30),
    }


# ==============================================================================
# 1. soviet_caged_crimson_beacon.glb
#    Y=0..0.75m, preserved child pivot BeaconRotor at (0, 0.38, 0)
# ==============================================================================
def build_caged_crimson_beacon():
    b = CADBuilder("SovietCagedCrimsonBeacon")
    m = standard_mats(b)

    # Bolted cast-iron mounting base flange + perimeter anchor studs & washers + conduit gland
    b.add_cyl("MountFlangeBot", 0.245, 0.055, g2b(0.0, 0.0275, 0.0), m["cast_iron"], verts=32)
    b.add_cyl("MountFlangeStep", 0.210, 0.036, g2b(0.0, 0.068, 0.0), m["forged_steel"], verts=32)
    b.add_cyl("BakeliteCollarDrum", 0.188, 0.155, g2b(0.0, 0.162, 0.0), m["bakelite"], verts=32)
    b.add_cyl("CollarLowerTrim", 0.194, 0.018, g2b(0.0, 0.092, 0.0), m["cast_iron"], verts=32)
    b.add_cyl("CollarUpperRing", 0.196, 0.026, g2b(0.0, 0.244, 0.0), m["cast_iron"], verts=32)
    for ri in range(6):
        ra = 2.0 * math.pi * ri / 6.0
        b.add_cyl(f"FlangeWasher_{ri}", 0.024, 0.008, g2b(math.cos(ra) * 0.212, 0.058, math.sin(ra) * 0.212), m["forged_steel"], verts=14)
        b.add_hex_bolt(f"FlangeBolt_{ri}", 0.016, 0.036, g2b(math.cos(ra) * 0.212, 0.078, math.sin(ra) * 0.212), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"CollarFluteRib_{ri}", (0.018, 0.135, 0.018), g2b(math.cos(ra + 0.52) * 0.188, 0.162, math.sin(ra + 0.52) * 0.188), m["bakelite"], rot=rot_g2b(0.0, -math.degrees(ra + 0.52), 0.0))
    b.add_cyl("SideConduitBoss", 0.030, 0.042, g2b(0.192, 0.155, 0.0), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    b.add_hex_bolt("SideConduitNut", 0.026, 0.022, g2b(0.218, 0.155, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    b.add_box("CollarIdPlate", (0.11, 0.042, 0.010), g2b(0.0, 0.162, 0.190), m["brass"], bevel=0.0008)

    # Preserved child pivot BeaconRotor at (0, 0.38, 0) for rotating sweep SpotLight3D!
    rotor = b.make_pivot("BeaconRotor", g2b(0.0, 0.38, 0.0), preserve=True)
    b.add_cyl("RotorDriveSpindle", 0.036, 0.08, g2b(0.0, -0.10, 0.0), m["forged_steel"], verts=16, parent=rotor)
    b.add_cyl("RotorSocketCap", 0.062, 0.035, g2b(0.0, -0.095, 0.0), m["brass"], verts=20, parent=rotor)
    b.add_cyl("BeaconBulbCore", 0.070, 0.21, g2b(0.0, 0.0, 0.0), m["beacon_core"], verts=24, parent=rotor, bevel=0.0)
    b.add_sphere("BulbTip", 0.068, g2b(0.0, 0.10, 0.0), m["beacon_core"], segs=20, rings=10, parent=rotor)
    b.add_box("ReflectorBackScoop", (0.145, 0.21, 0.020), g2b(0.0, 0.0, 0.068), m["chrome_bezel"], parent=rotor, bevel=0.002)
    b.add_box("ReflectorWingL", (0.020, 0.21, 0.088), g2b(-0.078, 0.0, 0.036), m["chrome_bezel"], rot=rot_g2b(0.0, 26.0, 0.0), parent=rotor)
    b.add_box("ReflectorWingR", (0.020, 0.21, 0.088), g2b(0.078, 0.0, 0.036), m["chrome_bezel"], rot=rot_g2b(0.0, -26.0, 0.0), parent=rotor)

    # Translucent crimson Fresnel glass dome + crown + 5 horizontal molded Fresnel prism rings
    b.add_cyl("FresnelDomeCylinder", 0.155, 0.33, g2b(0.0, 0.405, 0.0), m["fresnel_glass"], verts=32, bevel=0.0)
    b.add_sphere("FresnelDomeCrown", 0.155, g2b(0.0, 0.56, 0.0), m["fresnel_glass"], segs=28, rings=14)
    for ri in range(5):
        ry = 0.275 + ri * 0.068
        b.add_torus(f"FresnelPrismRing_{ri}", 0.158, 0.011, g2b(0.0, ry, 0.0), m["fresnel_glass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=10)

    # Heavy 8-rib welded steel wire-guard cage + 3 retention hoops + weld lugs + top cast-iron cap + brass locknut
    for wi in range(8):
        ang = 2.0 * math.pi * wi / 8.0
        cx, cz = math.cos(ang) * 0.205, math.sin(ang) * 0.205
        b.add_cyl(f"CageBar_{wi}", 0.011, 0.46, g2b(cx, 0.455, cz), m["forged_steel"], verts=10)
        b.add_box(f"CageBarFoot_{wi}", (0.028, 0.024, 0.032), g2b(cx * 0.96, 0.252, cz * 0.96), m["cast_iron"], rot=rot_g2b(0.0, -math.degrees(ang), 0.0))
        b.add_hex_bolt(f"CageBaseBolt_{wi}", 0.007, 0.014, g2b(cx * 0.96, 0.268, cz * 0.96), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"CageTopBolt_{wi}", 0.007, 0.014, g2b(cx * 0.92, 0.706, cz * 0.92), m["forged_steel"], rot=(0.0, 0.0, 0.0))
        b.add_cyl(f"CageWeldCollar_{wi}", 0.015, 0.022, g2b(cx, 0.48, cz), m["cast_iron"], verts=10)
    b.add_hex_bolt("CollarPlateBoltL", 0.004, 0.008, g2b(-0.044, 0.162, 0.194), m["forged_steel"])
    b.add_hex_bolt("CollarPlateBoltR", 0.004, 0.008, g2b(0.044, 0.162, 0.194), m["forged_steel"])
    for hi, hy in enumerate((0.33, 0.48, 0.62)):
        b.add_torus(f"CageHoop_{hi}", 0.206, 0.011, g2b(0.0, hy, 0.0), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=10)
    b.add_cyl("CageTopCapDisc", 0.216, 0.032, g2b(0.0, 0.692, 0.0), m["cast_iron"], verts=28)
    b.add_cyl("CageTopHub", 0.072, 0.022, g2b(0.0, 0.714, 0.0), m["forged_steel"], verts=20)
    b.add_hex_bolt("CageCenterCapNut", 0.042, 0.042, g2b(0.0, 0.736, 0.0), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_caged_crimson_beacon.glb"), "Beacon", cube_size=0.45, expected_pivots=("BeaconRotor",))


# ==============================================================================
# 2. soviet_emergency_trip_lever.glb
#    Floor-grounded Y=0.0, preserved child pivot TripSpakerPivot at (0, 1.24, 0)
# ==============================================================================
def build_emergency_trip_lever():
    b = CADBuilder("SovietEmergencyTripLever")
    m = standard_mats(b)

    # Bolted cast-iron floor pedestal base + 4 anchor bolt studs + corner gussets + armored bearing conduit
    b.add_box("BasePlinthBottom", (0.40, 0.044, 0.40), g2b(0.0, 0.022, 0.0), m["cast_iron"], bevel=0.003)
    b.add_box("BasePlinthStep", (0.31, 0.036, 0.31), g2b(0.0, 0.060, 0.0), m["forged_steel"], bevel=0.002)
    for ax in (-0.165, 0.165):
        for az in (-0.165, 0.165):
            b.add_cyl(f"AnchorWasher_{int(ax*100)}_{int(az*100)}", 0.022, 0.008, g2b(ax, 0.048, az), m["forged_steel"], verts=14)
            b.add_hex_bolt(f"AnchorBolt_{int(ax*100)}_{int(az*100)}", 0.014, 0.026, g2b(ax, 0.062, az), m["brass"], rot=(0.0, 0.0, 0.0))
            b.add_box(f"BaseGusset_{int(ax*100)}_{int(az*100)}", (0.024, 0.12, 0.048), g2b(ax * 0.78, 0.12, az * 0.78), m["cast_iron"], rot=rot_g2b(0.0, 45.0 if (ax * az < 0) else -45.0, 0.0))

    # Tapered olive pedestal column + bolted service door + armored conduit stub toward Bearing #1 (-X)
    b.add_box("PedestalColumn", (0.24, 0.90, 0.26), g2b(0.0, 0.52, 0.0), m["enamel_olive"], bevel=0.004)
    b.add_box("ServiceDoor", (0.016, 0.52, 0.18), g2b(-0.122, 0.50, 0.0), m["forged_steel"], bevel=0.002)
    for sy in (0.34, 0.66):
        b.add_cyl(f"DoorHinge_{int(sy*100)}", 0.009, 0.055, g2b(-0.130, sy, -0.09), m["cast_iron"], verts=12)
        b.add_hex_bolt(f"DoorLock_{int(sy*100)}", 0.009, 0.014, g2b(-0.132, sy, 0.075), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for rx in (-0.11, 0.11):
        for rz in (-0.12, 0.12):
            for ry in (0.20, 0.45, 0.70, 0.92):
                b.add_hex_bolt(f"ColRivet_{int(rx*100)}_{int(rz*100)}_{int(ry*100)}", 0.006, 0.008, g2b(rx, ry, rz + (0.012 if rz > 0 else -0.012)), m["forged_steel"])

    b.add_cyl("BearingTripConduit", 0.024, 1.18, g2b(-0.62, 0.28, -0.18), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_cyl("ConduitWallFlange", 0.056, 0.036, g2b(-1.20, 0.28, -0.18), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    b.add_cyl("ConduitPedestalCollar", 0.044, 0.036, g2b(-0.12, 0.28, -0.18), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for bi in range(4):
        ba = math.radians(45.0 + bi * 90.0)
        b.add_hex_bolt(f"CondFlangeBolt_{bi}", 0.007, 0.022, g2b(-1.20, 0.28 + math.cos(ba) * 0.042, -0.18 + math.sin(ba) * 0.042), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Slotted Bakelite quadrant head + hazard cheeks + crimson top slot bezel + detent teeth + East plaque pad
    b.add_box("QuadrantTopFlange", (0.34, 0.034, 0.36), g2b(0.0, 0.97, 0.0), m["cast_iron"], bevel=0.002)
    for fx in (-0.148, 0.148):
        for fz in (-0.155, 0.155):
            b.add_hex_bolt(f"QuadFlangeBolt_{int(fx*100)}_{int(fz*100)}", 0.008, 0.014, g2b(fx, 0.992, fz), m["forged_steel"], rot=(0.0, 0.0, 0.0))
    b.add_box("QuadrantHousing", (0.32, 0.35, 0.34), g2b(0.0, 1.15, 0.0), m["bakelite"], bevel=0.004)
    b.add_box("HazardCheekN", (0.34, 0.37, 0.028), g2b(0.0, 1.15, -0.175), m["hazard_yellow"], bevel=0.002)
    b.add_box("HazardCheekS", (0.34, 0.37, 0.028), g2b(0.0, 1.15, 0.175), m["hazard_yellow"], bevel=0.002)
    for cz in (-0.188, 0.188):
        for dx in (-0.13, 0.0, 0.13):
            b.add_hex_bolt(f"CheekDetentPin_{int(dx*100)}_{int(cz*100)}", 0.005, 0.010, g2b(dx, 1.305, cz), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
    b.add_box("TopCrimsonBezel", (0.28, 0.028, 0.14), g2b(0.0, 1.335, 0.0), m["alarm_red"], bevel=0.002)
    for sx in (-0.11, -0.04, 0.04, 0.11):
        for sz in (-0.055, 0.055):
            b.add_hex_bolt(f"SlotScrew_{int(sx*100)}_{int(sz*100)}", 0.005, 0.008, g2b(sx, 1.350, sz), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_box("EastPlaqueBacking", (0.016, 0.20, 0.30), g2b(0.166, 1.14, 0.0), m["cast_iron"], bevel=0.001)
    for py in (1.055, 1.225):
        for pz in (-0.132, 0.132):
            b.add_hex_bolt(f"PlaqueRivet_{int(py*100)}_{int(pz*100)}", 0.005, 0.012, g2b(0.174, py, pz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Preserved child pivot TripSpakerPivot at (0, 1.24, 0) (spins around Z in XY plane!)
    spaker = b.make_pivot("TripSpakerPivot", g2b(0.0, 1.24, 0.0), preserve=True)
    b.add_cyl("PivotAxle", 0.032, 0.39, g2b(0.0, 0.0, 0.0), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=spaker)
    for sz in (-0.195, 0.195):
        b.add_cyl(f"AxleBushing_{int(sz*100)}", 0.026, 0.024, g2b(0.0, 0.0, sz), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18, parent=spaker)
        b.add_hex_bolt(f"AxleCapBolt_{int(sz*100)}", 0.014, 0.016, g2b(0.0, 0.0, sz + (0.015 if sz > 0 else -0.015)), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), parent=spaker)
    b.add_cyl("SpakerBossClamp", 0.044, 0.08, g2b(0.0, 0.03, 0.0), m["forged_steel"], verts=20, parent=spaker)
    b.add_cyl("LeverShaftArm", 0.022, 0.42, g2b(0.0, 0.21, 0.0), m["chrome_bezel"], verts=22, parent=spaker)
    b.add_cyl("TriggerLatchRod", 0.008, 0.34, g2b(0.032, 0.20, 0.0), m["forged_steel"], verts=12, parent=spaker)
    b.add_box("TriggerHandleGrip", (0.024, 0.065, 0.022), g2b(0.034, 0.34, 0.0), m["brass"], parent=spaker)
    b.add_cyl("GripBrassCollar", 0.036, 0.048, g2b(0.0, 0.41, 0.0), m["brass"], verts=22, parent=spaker)
    b.add_cyl("CrimsonTGripCore", 0.034, 0.22, g2b(0.0, 0.44, 0.0), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24, parent=spaker)
    for ez in (-0.115, 0.115):
        b.add_cyl(f"GripEndCap_{int(ez*1000)}", 0.038, 0.024, g2b(0.0, 0.44, ez), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=spaker)
        b.add_hex_bolt(f"GripEndScrew_{int(ez*1000)}", 0.010, 0.012, g2b(0.0, 0.44, ez + (0.014 if ez > 0 else -0.014)), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), parent=spaker)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_emergency_trip_lever.glb"), "TripLever", cube_size=0.45, expected_pivots=("TripSpakerPivot",))


# ==============================================================================
# 3. soviet_manifold_gauge_tree.glb
#    Floor-grounded Y=0..2.22m, 22-deg angled panel centered at (0.02, 1.68, 0)
# ==============================================================================
def build_manifold_gauge_tree():
    b = CADBuilder("SovietManifoldGaugeTree")
    m = standard_mats(b)

    # Bolted cast-iron anchor flange base + 4 anchor bolts & washers
    b.add_cyl("BaseAnchorFlange", 0.145, 0.052, g2b(0.0, 0.026, 0.0), m["cast_iron"], verts=28)
    b.add_cyl("BaseNeckCollar", 0.068, 0.062, g2b(0.0, 0.075, 0.0), m["forged_steel"], verts=22)
    for bi in range(4):
        ba = math.radians(45.0 + bi * 90.0)
        bx, bz = math.cos(ba) * 0.105, math.sin(ba) * 0.105
        b.add_cyl(f"BaseWasher_{bi}", 0.020, 0.006, g2b(bx, 0.054, bz), m["forged_steel"], verts=14)
        b.add_hex_bolt(f"BaseBolt_{bi}", 0.014, 0.028, g2b(bx, 0.068, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main vertical manifold header standpipe + top domed cap + stiffening collar bands
    b.add_cyl("VerticalHeaderPipe", 0.038, 2.16, g2b(0.0, 1.10, 0.0), m["forged_steel"], verts=24)
    b.add_cyl("HeaderTopCap", 0.054, 0.048, g2b(0.0, 2.20, 0.0), m["cast_iron"], verts=22)
    for cy in (0.40, 0.90, 1.45, 2.02):
        b.add_cyl(f"HeaderClampRing_{int(cy*100)}", 0.046, 0.028, g2b(0.0, cy, 0.0), m["cast_iron"], verts=20)
        b.add_hex_bolt(f"HeaderClampBolt_{int(cy*100)}", 0.007, 0.014, g2b(0.046, cy, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # 3 Bundled vertical brass drop tubes + machined isolation valves + spoked crimson handwheels
    for pi in range(3):
        z_off = (pi - 1) * 0.055
        vy = 0.72 + pi * 0.16
        b.add_cyl(f"DropTube_{pi}", 0.012, 1.24, g2b(-0.050, 0.64, z_off), m["brass"], verts=14)
        b.add_cyl(f"DropUnionBot_{pi}", 0.018, 0.024, g2b(-0.050, 0.12, z_off), m["forged_steel"], verts=8)
        b.add_cyl(f"DropUnionTop_{pi}", 0.018, 0.024, g2b(-0.050, 1.24, z_off), m["forged_steel"], verts=8)
        b.add_cyl(f"IsoValveBody_{pi}", 0.026, 0.056, g2b(-0.068, vy, z_off), m["brass"], verts=18)
        b.add_cyl(f"IsoValveStem_{pi}", 0.010, 0.048, g2b(-0.068, vy, z_off + 0.032), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_handwheel(f"IsoWheel_{pi}", (-0.068, vy, z_off + 0.056), 0.044, 4, m["alarm_red"], m["alarm_red"], rot_euler=(math.pi * 0.5, 0.0, 0.0))

    # Angled 22-deg Y gauge shroud frame centered at (0.02, 1.68, 0.0) matching k500 panel_pivot
    panel_piv = b.make_pivot("GaugeFramePivot", g2b(0.02, 1.68, 0.0), bl_rot=rot_g2b(0.0, 22.0, 0.0))
    b.add_box("BackingShroudCore", (0.46, 0.98, 0.054), g2b(0.0, 0.0, 0.0), m["enamel_olive"], parent=panel_piv, bevel=0.004)
    b.add_box("BackingSideFlangeL", (0.022, 0.96, 0.072), g2b(-0.235, 0.0, 0.006), m["cast_iron"], parent=panel_piv, bevel=0.002)
    b.add_box("BackingSideFlangeR", (0.022, 0.96, 0.072), g2b(0.235, 0.0, 0.006), m["cast_iron"], parent=panel_piv, bevel=0.002)
    b.add_box("BorderHazardTop", (0.49, 0.036, 0.074), g2b(0.0, 0.492, 0.0), m["hazard_yellow"], parent=panel_piv, bevel=0.002)
    b.add_box("BorderHazardBot", (0.49, 0.036, 0.074), g2b(0.0, -0.492, 0.0), m["hazard_yellow"], parent=panel_piv, bevel=0.002)
    b.add_box("PlaqueBasePad", (0.41, 0.115, 0.012), g2b(0.0, 0.40, 0.032), m["cast_iron"], parent=panel_piv, bevel=0.001)
    for px in (-0.19, 0.19):
        for py in (-0.42, -0.15, 0.15, 0.44):
            b.add_hex_bolt(f"PanelCornerBolt_{int(px*100)}_{int(py*100)}", 0.007, 0.012, g2b(px, py, 0.032), m["brass"], parent=panel_piv)

    # 3 Rear brass impulse pigtail siphon loops + gauge mounting collars (leaving +Z=0.030 clean for live gauges!)
    for gi in range(3):
        gy = 0.21 - gi * 0.295
        b.add_tube_ring(f"GaugeMountCollar_{gi}", 0.128, 0.106, 0.014, g2b(0.0, gy, 0.030), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), segs=28, parent=panel_piv)
        b.add_cyl(f"GaugeRearNut_{gi}", 0.026, 0.044, g2b(0.0, gy, -0.042), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=panel_piv)
        # Brass siphon coil behind cabinet
        b.add_torus(f"RearPigtailLoop_{gi}", 0.045, 0.009, g2b(-0.04, gy - 0.04, -0.072), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), major_segs=20, minor_segs=8, parent=panel_piv)
        for bi in range(4):
            ba = math.radians(45.0 + bi * 90.0)
            b.add_hex_bolt(f"GaugeCollarBolt_{gi}_{bi}", 0.005, 0.010, g2b(math.cos(ba) * 0.117, gy + math.sin(ba) * 0.117, 0.038), m["brass"], parent=panel_piv)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_manifold_gauge_tree.glb"), "ManifoldTree", cube_size=0.50)


# ==============================================================================
# 4. soviet_technical_side_door.glb
#    Wall-flush Z=0.0, front +Z, 1.40W x 2.38H x 0.22D (rotated ±90 in corridors)
# ==============================================================================
def build_technical_side_door():
    b = CADBuilder("SovietTechnicalSideDoor")
    m = standard_mats(b)

    # 2-Tier armored doorframe + inner rebate stops + threshold sill & hazard toe + gussets + jamb bolts
    b.add_box("FramePostL", (0.14, 2.34, 0.16), g2b(-0.62, 1.17, 0.08), m["cast_iron"], bevel=0.003)
    b.add_box("FramePostR", (0.14, 2.34, 0.16), g2b(0.62, 1.17, 0.08), m["cast_iron"], bevel=0.003)
    b.add_box("FrameHeader", (1.40, 0.15, 0.18), g2b(0.0, 2.31, 0.09), m["cast_iron"], bevel=0.003)
    b.add_box("RebateL", (0.05, 2.22, 0.08), g2b(-0.535, 1.11, 0.05), m["forged_steel"])
    b.add_box("RebateR", (0.05, 2.22, 0.08), g2b(0.535, 1.11, 0.05), m["forged_steel"])
    b.add_box("RebateTop", (1.12, 0.05, 0.08), g2b(0.0, 2.21, 0.05), m["forged_steel"])
    b.add_box("ThresholdSill", (1.38, 0.036, 0.22), g2b(0.0, 0.018, 0.10), m["tread_plate"], bevel=0.002)
    b.add_box("ThresholdHazardLip", (1.34, 0.016, 0.042), g2b(0.0, 0.008, 0.21), m["hazard_yellow"], bevel=0.001)
    for sx in (-1.0, 1.0):
        b.add_box(f"TopGusset_{int(sx)}", (0.18, 0.18, 0.026), g2b(sx * 0.58, 2.24, 0.168), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 45.0))
        b.add_box(f"BotGusset_{int(sx)}", (0.16, 0.18, 0.026), g2b(sx * 0.62, 0.12, 0.168), m["forged_steel"])
        for jy in (0.16, 0.56, 1.04, 1.52, 1.98, 2.30):
            b.add_hex_bolt(f"JambBolt_{int(sx)}_{int(jy*100)}", 0.010, 0.014, g2b(sx * 0.62, jy, 0.170), m["forged_steel"])
    for hx in (-0.36, 0.0, 0.36):
        b.add_hex_bolt(f"HdrBolt_{int(hx*100)}", 0.010, 0.014, g2b(hx, 2.31, 0.186), m["forged_steel"])

    # Multi-layer armored recessed door leaf + welded stiles/rails + riveted ribbed kickplate
    b.add_box("DoorLeafCore", (1.04, 2.18, 0.065), g2b(0.0, 1.11, 0.045), m["armor_door"], bevel=0.002)
    b.add_box("DoorStileL", (0.10, 2.16, 0.032), g2b(-0.47, 1.11, 0.088), m["enamel_olive"], bevel=0.002)
    b.add_box("DoorStileR", (0.10, 2.16, 0.032), g2b(0.47, 1.11, 0.088), m["enamel_olive"], bevel=0.002)
    b.add_box("DoorRailTop", (1.04, 0.12, 0.032), g2b(0.0, 2.13, 0.088), m["enamel_olive"], bevel=0.002)
    b.add_box("DoorRailMid", (0.88, 0.10, 0.030), g2b(0.0, 1.18, 0.086), m["cast_iron"], bevel=0.002)
    b.add_box("DoorKickPlate", (0.96, 0.40, 0.022), g2b(0.0, 0.24, 0.094), m["tread_plate"], bevel=0.002)
    for kx in (-0.40, -0.14, 0.14, 0.40):
        b.add_hex_bolt(f"KickBoltTop_{int(kx*100)}", 0.007, 0.010, g2b(kx, 0.40, 0.108), m["forged_steel"])
        b.add_hex_bolt(f"KickBoltBot_{int(kx*100)}", 0.007, 0.010, g2b(kx, 0.08, 0.108), m["forged_steel"])
    for ry in (0.65, 1.00, 1.45, 2.08):
        for sx in (-0.47, 0.47):
            b.add_hex_bolt(f"StileRivet_{int(sx*100)}_{int(ry*100)}", 0.007, 0.010, g2b(sx, ry, 0.106), m["brass"])
    for rx in (-0.30, 0.0, 0.30):
        b.add_hex_bolt(f"MidRailRivet_{int(rx*100)}", 0.007, 0.010, g2b(rx, 1.18, 0.104), m["forged_steel"])
        b.add_hex_bolt(f"TopRailRivet_{int(rx*100)}", 0.007, 0.010, g2b(rx, 2.13, 0.106), m["brass"])

    # 3 Heavy barrel hinges + brass pins + bolted strap plates (Left X = -0.54)
    for hy in (0.40, 1.14, 1.88):
        b.add_cyl(f"HingeBarrel_{int(hy*100)}", 0.024, 0.12, g2b(-0.54, hy, 0.125), m["cast_iron"], verts=16)
        b.add_cyl(f"HingePin_{int(hy*100)}", 0.016, 0.145, g2b(-0.54, hy, 0.125), m["brass"], verts=14)
        b.add_box(f"HingeStrap_{int(hy*100)}", (0.30, 0.075, 0.022), g2b(-0.37, hy, 0.108), m["forged_steel"], bevel=0.0015)
        for sbx in (-0.45, -0.35, -0.26):
            b.add_hex_bolt(f"HingeBolt_{int(hy*100)}_{int(sbx*100)}", 0.007, 0.010, g2b(sbx, hy, 0.122), m["forged_steel"])

    # Hollow 4-piece bolted steel viewport bezel + security grille + warm interior amber backing + wired glass
    b.add_box("ViewportBezelT", (0.36, 0.05, 0.044), g2b(0.0, 1.795, 0.102), m["cast_iron"], bevel=0.0015)
    b.add_box("ViewportBezelB", (0.36, 0.05, 0.044), g2b(0.0, 1.405, 0.102), m["cast_iron"], bevel=0.0015)
    b.add_box("ViewportBezelL", (0.05, 0.34, 0.044), g2b(-0.155, 1.60, 0.102), m["cast_iron"], bevel=0.0015)
    b.add_box("ViewportBezelR", (0.05, 0.34, 0.044), g2b(0.155, 1.60, 0.102), m["cast_iron"], bevel=0.0015)
    b.add_box("ViewportBackGlow", (0.26, 0.34, 0.012), g2b(0.0, 1.60, 0.088), m["interior_amber"], bevel=0.0)
    b.add_box("ViewportGlass", (0.26, 0.34, 0.012), g2b(0.0, 1.60, 0.112), m["glass_window"], bevel=0.0)
    for gx in (-0.065, 0.065):
        b.add_cyl(f"GrilleBarV_{int(gx*1000)}", 0.007, 0.35, g2b(gx, 1.60, 0.128), m["forged_steel"], verts=10)
    for gy in (1.51, 1.69):
        b.add_cyl(f"GrilleBarH_{int(gy*100)}", 0.007, 0.27, g2b(0.0, gy, 0.128), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    for vbx in (-0.155, 0.0, 0.155):
        for vby in (1.405, 1.795):
            b.add_hex_bolt(f"ViewportBolt_{int(vbx*1000)}_{int(vby*100)}", 0.006, 0.010, g2b(vbx, vby, 0.126), m["brass"])

    # Cast-brass lever handle + deadbolt cylinder + escutcheon + overhead hydraulic door closer
    b.add_box("LockEscutcheonBack", (0.095, 0.28, 0.022), g2b(0.42, 1.04, 0.106), m["cast_iron"], bevel=0.0015)
    b.add_box("LockEscutcheonBrass", (0.068, 0.23, 0.016), g2b(0.42, 1.04, 0.118), m["brass"], bevel=0.001)
    b.add_cyl("DeadboltCylinder", 0.018, 0.028, g2b(0.42, 1.11, 0.126), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("LeverNeck", 0.016, 0.055, g2b(0.42, 1.00, 0.138), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_box("LeverHandle", (0.15, 0.026, 0.026), g2b(0.36, 1.00, 0.162), m["brass"], bevel=0.002)

    b.add_box("CloserMountPlate", (0.28, 0.08, 0.018), g2b(-0.24, 2.13, 0.108), m["cast_iron"], bevel=0.0015)
    b.add_cyl("CloserCylinder", 0.030, 0.24, g2b(-0.24, 2.13, 0.142), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    b.add_box("CloserHeaderShoe", (0.09, 0.04, 0.045), g2b(0.05, 2.28, 0.165), m["cast_iron"])
    b.add_swept_tube("CloserArmA", [g2b(-0.18, 2.16, 0.142), g2b(-0.11, 2.23, 0.205), g2b(0.05, 2.28, 0.175)], 0.011, m["forged_steel"], sides=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_technical_side_door.glb"), "TechSideDoor", cube_size=0.55)


# ==============================================================================
# 5. soviet_south_security_door_frame.glb
#    Centered (0,0,0) at South corridor Z=50.23 facing -Z
# ==============================================================================
def build_south_security_door_frame():
    b = CADBuilder("SovietSouthSecurityDoorFrame")
    m = standard_mats(b)

    # Outer concrete surround arch + heavy 2-tier dark-iron stepped armor jambs + rebate stops + rubber seals
    b.add_box("OuterConcreteArchL", (0.24, 2.74, 0.16), g2b(-1.02, 1.37, -0.06), m["concrete_plinth"], bevel=0.004)
    b.add_box("OuterConcreteArchR", (0.24, 2.74, 0.16), g2b(1.02, 1.37, -0.06), m["concrete_plinth"], bevel=0.004)
    b.add_box("OuterConcreteHeader", (2.28, 0.24, 0.18), g2b(0.0, 2.66, -0.07), m["concrete_plinth"], bevel=0.004)

    b.add_box("ArmorJambOuterL", (0.18, 2.54, 0.24), g2b(-0.84, 1.27, -0.12), m["forged_steel"], bevel=0.004)
    b.add_box("ArmorJambOuterR", (0.18, 2.54, 0.24), g2b(0.84, 1.27, -0.12), m["forged_steel"], bevel=0.004)
    b.add_box("ArmorHeaderOuter", (1.86, 0.18, 0.26), g2b(0.0, 2.48, -0.13), m["forged_steel"], bevel=0.004)
    b.add_box("ArmorRebateL", (0.06, 2.38, 0.14), g2b(-0.73, 1.20, -0.08), m["cast_iron"], bevel=0.002)
    b.add_box("ArmorRebateR", (0.06, 2.38, 0.14), g2b(0.73, 1.20, -0.08), m["cast_iron"], bevel=0.002)
    b.add_box("ArmorRebateTop", (1.52, 0.06, 0.14), g2b(0.0, 2.36, -0.08), m["cast_iron"], bevel=0.002)
    b.add_box("SealGasketL", (0.018, 2.34, 0.025), g2b(-0.70, 1.18, -0.125), m["rubber_black"])
    b.add_box("SealGasketR", (0.018, 2.34, 0.025), g2b(0.70, 1.18, -0.125), m["rubber_black"])
    b.add_box("SealGasketTop", (1.42, 0.018, 0.025), g2b(0.0, 2.33, -0.125), m["rubber_black"])

    # Heavy threshold sill + hazard lip + tread ribs + corner gussets + 28 jamb hex bolts
    b.add_box("ThresholdSillBase", (1.88, 0.045, 0.34), g2b(0.0, 0.0225, -0.16), m["tread_plate"], bevel=0.003)
    b.add_box("ThresholdHazardLip", (1.84, 0.018, 0.055), g2b(0.0, 0.012, -0.34), m["hazard_yellow"], bevel=0.0015)
    for ti in range(4):
        b.add_box(f"SillTreadRib_{ti}", (1.42, 0.010, 0.018), g2b(0.0, 0.048, -0.08 - ti * 0.055), m["forged_steel"])

    for sx in (-1.0, 1.0):
        b.add_box(f"TopGusset_{int(sx)}", (0.24, 0.24, 0.032), g2b(sx * 0.80, 2.40, -0.245), m["cast_iron"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.002)
        b.add_box(f"BotGusset_{int(sx)}", (0.20, 0.22, 0.032), g2b(sx * 0.84, 0.15, -0.245), m["cast_iron"], bevel=0.002)
        for hy in (0.14, 0.45, 0.88, 1.32, 1.76, 2.18, 2.46):
            b.add_hex_bolt(f"JambBolt_{int(sx)}_{int(hy*100)}", 0.012, 0.018, g2b(sx * 0.84, hy, -0.252), m["forged_steel"])
        for gx in (-0.05, 0.05):
            b.add_hex_bolt(f"GussetBolt_{int(sx)}_{int(gx*100)}", 0.011, 0.016, g2b(sx * 0.78 + gx, 2.42, -0.264), m["brass"])
    for hx in (-0.56, -0.20, 0.20, 0.56):
        b.add_hex_bolt(f"HeaderBolt_{int(hx*100)}", 0.012, 0.018, g2b(hx, 2.48, -0.264), m["forged_steel"])
    for sx in (-1.02, 1.02):
        for ay in (0.32, 0.96, 1.60, 2.24):
            b.add_hex_bolt(f"ArchAnchor_{int(sx*100)}_{int(ay*100)}", 0.014, 0.020, g2b(sx, ay, -0.142), m["cast_iron"])
    for tx in (-0.64, -0.32, 0.0, 0.32, 0.64):
        b.add_hex_bolt(f"ThresholdAnchor_{int(tx*100)}", 0.010, 0.012, g2b(tx, 0.048, -0.29), m["brass"], rot=(0.0, 0.0, 0.0))

    # 3 Heavy barrel hinge pins + brass endcaps + jamb hinge straps + closer header shoe
    for hy in (0.40, 1.24, 2.04):
        b.add_cyl(f"BarrelPin_{int(hy*100)}", 0.032, 0.16, g2b(-0.73, hy, -0.17), m["cast_iron"], verts=18)
        b.add_cyl(f"HingeCapT_{int(hy*100)}", 0.024, 0.022, g2b(-0.73, hy + 0.09, -0.17), m["brass"], verts=16)
        b.add_cyl(f"HingeCapB_{int(hy*100)}", 0.024, 0.022, g2b(-0.73, hy - 0.09, -0.17), m["brass"], verts=16)
        b.add_box(f"JambStrap_{int(hy*100)}", (0.14, 0.11, 0.026), g2b(-0.82, hy, -0.242), m["forged_steel"])
    b.add_box("CloserHeaderShoe", (0.14, 0.06, 0.05), g2b(0.08, 2.44, -0.248), m["cast_iron"])

    # Overhead cross-conduit & T-junction box for Pilot Cage Lamps at Y=3.00..3.43
    for lx in (-0.115, 0.115):
        b.add_cyl(f"PilotGland_{int(lx*1000)}", 0.010, 0.075, g2b(lx, 3.148, -0.020), m["forged_steel"], verts=10)
        b.add_sphere(f"PilotElbow_{int(lx*1000)}", 0.015, g2b(lx, 3.185, -0.020), m["cast_iron"], segs=12, rings=8)
    b.add_cyl("PilotCrossConduit", 0.010, 0.23, g2b(0.0, 3.185, -0.020), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    b.add_box("PilotTJunction", (0.056, 0.056, 0.044), g2b(0.0, 3.185, -0.020), m["cast_iron"])
    b.add_cyl("PilotConduitUp", 0.014, 0.50, g2b(0.0, 3.43, -0.020), m["forged_steel"], verts=14)

    # East Interlock Keycard Box ("KPP-84") at (1.24, 1.38, -0.08) + armored conduit riser/drop
    ix, iy, iz = 1.24, 1.38, -0.08
    b.add_box("InterlockBackplate", (0.32, 0.44, 0.025), g2b(ix, iy, iz + 0.055), m["cast_iron"], bevel=0.002)
    for bx in (-0.13, 0.13):
        for by in (-0.19, 0.19):
            b.add_hex_bolt(f"KppMountBolt_{int(bx*100)}_{int(by*100)}", 0.008, 0.012, g2b(ix + bx, iy + by, iz + 0.040), m["brass"])
    b.add_box("InterlockBody", (0.26, 0.36, 0.11), g2b(ix, iy, iz), m["armor_door"], bevel=0.003)
    b.add_box("InterlockBezel", (0.23, 0.33, 0.022), g2b(ix, iy, iz - 0.052), m["forged_steel"], bevel=0.002)
    b.add_box("InterlockSlot", (0.14, 0.032, 0.025), g2b(ix, iy - 0.08, iz - 0.058), m["bakelite"])
    b.add_cyl("InterlockRedCollar", 0.024, 0.012, g2b(ix - 0.05, iy + 0.09, iz - 0.060), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_sphere("InterlockRedJewel", 0.018, g2b(ix - 0.05, iy + 0.09, iz - 0.068), m["jewel_red"], segs=14, rings=10)
    b.add_cyl("InterlockAmbCollar", 0.024, 0.012, g2b(ix + 0.05, iy + 0.09, iz - 0.060), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_sphere("InterlockAmberJewel", 0.018, g2b(ix + 0.05, iy + 0.09, iz - 0.068), m["jewel_amber"], segs=14, rings=10)
    b.add_cyl("InterlockGlandT", 0.022, 0.036, g2b(ix + 0.08, iy + 0.195, iz + 0.03), m["brass"], verts=14)
    b.add_cyl("InterlockGlandB", 0.022, 0.036, g2b(ix - 0.08, iy - 0.195, iz + 0.03), m["brass"], verts=14)
    b.add_cyl("InterlockRiser", 0.015, 2.15, g2b(ix + 0.08, iy + 1.27, iz + 0.03), m["forged_steel"], verts=14)
    b.add_cyl("InterlockDrop", 0.015, 1.22, g2b(ix - 0.08, iy - 0.80, iz + 0.03), m["forged_steel"], verts=14)
    for cy in (0.58, 1.35, 2.02):
        b.add_box(f"InterlockClamp_{int(cy*100)}", (0.056, 0.026, 0.036), g2b(ix + 0.08, iy + cy, iz + 0.042), m["cast_iron"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_south_security_door_frame.glb"), "SouthDoorFrame", cube_size=0.60)


# ==============================================================================
# 6. soviet_south_security_door_leaf.glb
#    Origin at hinge pivot; leaf centered X=+0.73, Z=+0.095; wheel at (0.73, 0.90, 0.095)
# ==============================================================================
def build_south_security_door_leaf():
    b = CADBuilder("SovietSouthSecurityDoorLeaf")
    m = standard_mats(b)
    ox, oz = 0.73, 0.095  # exact hinge_off relative to _south_door_pivot!

    # Multi-layer armored door leaf cut out around 0.36 x 0.44m transparent viewport
    b.add_box("CorePlateL", (0.51, 2.28, 0.085), g2b(ox - 0.435, 1.18, oz), m["armor_door"], bevel=0.003)
    b.add_box("CorePlateR", (0.51, 2.28, 0.085), g2b(ox + 0.435, 1.18, oz), m["armor_door"], bevel=0.003)
    b.add_box("CorePlateB", (0.36, 1.46, 0.085), g2b(ox, 0.77, oz), m["armor_door"], bevel=0.003)
    b.add_box("CorePlateT", (0.36, 0.38, 0.085), g2b(ox, 2.13, oz), m["armor_door"], bevel=0.003)

    # Raised olive perimeter stiles & rails + riveted ribbed kickplates on BOTH N and S faces
    for fz_off, ftag in ((-0.050, "N"), (0.050, "S")):
        fz = oz + fz_off
        b.add_box(f"StileL_{ftag}", (0.13, 2.26, 0.042), g2b(ox - 0.625, 1.18, fz), m["enamel_olive"], bevel=0.002)
        b.add_box(f"StileR_{ftag}", (0.13, 2.26, 0.042), g2b(ox + 0.625, 1.18, fz), m["enamel_olive"], bevel=0.002)
        b.add_box(f"RailTop_{ftag}", (1.38, 0.14, 0.042), g2b(ox, 2.25, fz), m["enamel_olive"], bevel=0.002)
        b.add_box(f"RailMid_{ftag}", (1.16, 0.12, 0.036), g2b(ox, 1.24, fz), m["cast_iron"], bevel=0.002)
        b.add_box(f"RailLow_{ftag}", (1.16, 0.09, 0.036), g2b(ox, 0.56, fz), m["cast_iron"], bevel=0.002)
    b.add_box("KickPlateN", (1.26, 0.48, 0.028), g2b(ox, 0.28, oz - 0.057), m["tread_plate"], bevel=0.002)
    b.add_box("KickPlateS", (1.26, 0.48, 0.028), g2b(ox, 0.28, oz + 0.057), m["tread_plate"], bevel=0.002)
    for kx in (-0.56, -0.28, 0.0, 0.28, 0.56):
        b.add_hex_bolt(f"KickBoltT_{int(kx*100)}", 0.008, 0.012, g2b(ox + kx, 0.48, oz - 0.072), m["forged_steel"])
        b.add_hex_bolt(f"KickBoltB_{int(kx*100)}", 0.008, 0.012, g2b(ox + kx, 0.10, oz - 0.072), m["forged_steel"])
        b.add_hex_bolt(f"KickBoltS_{int(kx*100)}", 0.008, 0.012, g2b(ox + kx, 0.48, oz + 0.072), m["forged_steel"])
    for sx in (-0.625, 0.625):
        for ry in (0.68, 1.08, 1.56, 2.18):
            b.add_hex_bolt(f"StileBoltN_{int(sx*100)}_{int(ry*100)}", 0.008, 0.012, g2b(ox + sx, ry, oz - 0.072), m["brass"])
            b.add_hex_bolt(f"StileBoltS_{int(sx*100)}_{int(ry*100)}", 0.008, 0.012, g2b(ox + sx, ry, oz + 0.072), m["brass"])

    # 3 Heavy bolted hinge strap leaves on West edge
    for hy in (0.40, 1.24, 2.04):
        b.add_box(f"HingeStrap_{int(hy*100)}", (0.42, 0.095, 0.028), g2b(ox - 0.50, hy, oz - 0.077), m["forged_steel"], bevel=0.002)
        for sbx in (-0.62, -0.48, -0.35):
            b.add_hex_bolt(f"StrapBolt_{int(hy*100)}_{int(sbx*100)}", 0.009, 0.012, g2b(ox + sbx, hy, oz - 0.092), m["brass"])

    # See-through wired-glass viewport + both-side bolted steel bezels & crisscross security grille
    for vtag, vz_off in (("N", -0.070), ("S", 0.070)):
        vz = oz + vz_off
        b.add_box(f"VpBezelT_{vtag}", (0.48, 0.06, 0.042), g2b(ox, 1.97, vz), m["cast_iron"], bevel=0.002)
        b.add_box(f"VpBezelB_{vtag}", (0.48, 0.06, 0.042), g2b(ox, 1.47, vz), m["cast_iron"], bevel=0.002)
        b.add_box(f"VpBezelL_{vtag}", (0.06, 0.44, 0.042), g2b(ox - 0.21, 1.72, vz), m["cast_iron"], bevel=0.002)
        b.add_box(f"VpBezelR_{vtag}", (0.06, 0.44, 0.042), g2b(ox + 0.21, 1.72, vz), m["cast_iron"], bevel=0.002)
    b.add_box("ViewportGlass", (0.36, 0.44, 0.014), g2b(ox, 1.72, oz), m["glass_window"], bevel=0.0)
    for gtag, gz_off in (("N", -0.083), ("S", 0.083)):
        gz = oz + gz_off
        for gvx in (-0.09, 0.09):
            b.add_cyl(f"GrilleV_{gtag}_{int(gvx*100)}", 0.0085, 0.45, g2b(ox + gvx, 1.72, gz), m["forged_steel"], verts=10)
        for ghy in (1.60, 1.84):
            b.add_cyl(f"GrilleH_{gtag}_{int(ghy*100)}", 0.0085, 0.38, g2b(ox, ghy, gz), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    for vbx in (-0.21, 0.0, 0.21):
        for vby in (1.47, 1.97):
            b.add_hex_bolt(f"VpBolt_{int(vbx*100)}_{int(vby*100)}", 0.008, 0.012, g2b(ox + vbx, vby, oz - 0.092), m["forged_steel"])

    # Dual-side industrial lever handle + deadbolt escutcheons + overhead hydraulic door closer
    b.add_box("LockBackN", (0.11, 0.34, 0.028), g2b(ox + 0.54, 1.06, oz - 0.073), m["cast_iron"], bevel=0.0015)
    b.add_box("LockBrassN", (0.08, 0.28, 0.018), g2b(ox + 0.54, 1.06, oz - 0.090), m["brass"], bevel=0.001)
    b.add_cyl("DeadboltN", 0.022, 0.032, g2b(ox + 0.54, 1.14, oz - 0.103), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_cyl("LeverSpindle", 0.020, 0.22, g2b(ox + 0.54, 1.01, oz), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_box("LeverGripN", (0.19, 0.030, 0.030), g2b(ox + 0.45, 1.01, oz - 0.145), m["brass"], bevel=0.002)
    b.add_box("LockBackS", (0.11, 0.34, 0.028), g2b(ox + 0.54, 1.06, oz + 0.073), m["cast_iron"], bevel=0.0015)
    b.add_box("LockBrassS", (0.08, 0.28, 0.018), g2b(ox + 0.54, 1.06, oz + 0.090), m["brass"], bevel=0.001)
    b.add_box("LeverGripS", (0.19, 0.030, 0.030), g2b(ox + 0.45, 1.01, oz + 0.130), m["brass"], bevel=0.002)

    b.add_box("CloserMountPlate", (0.36, 0.095, 0.022), g2b(ox - 0.32, 2.26, oz - 0.073), m["cast_iron"])
    b.add_cyl("CloserCylinder", 0.036, 0.28, g2b(ox - 0.32, 2.26, oz - 0.113), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)

    # Preserved interactive child pivot SouthDoorWheelPivot at (ox, 0.90, oz)
    wpiv = b.make_pivot("SouthDoorWheelPivot", g2b(ox, 0.90, oz), preserve=True)
    b.add_cyl("DoggingShaft", 0.048, 0.28, g2b(0.0, 0.0, 0.0), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=wpiv)
    for wtag, wz in (("N", -0.130), ("S", 0.130)):
        b.add_torus(f"WheelRim_{wtag}", 0.172, 0.018, g2b(0.0, 0.0, wz), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=12, parent=wpiv)
        b.add_cyl(f"WheelHub_{wtag}", 0.056, 0.032, g2b(0.0, 0.0, wz), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=wpiv)
        b.add_hex_bolt(f"WheelHubNut_{wtag}", 0.022, 0.020, g2b(0.0, 0.0, wz + (0.022 if wz > 0 else -0.022)), m["forged_steel"], parent=wpiv)
        for sp_i in range(5):
            sa = 2.0 * math.pi * sp_i / 5.0
            b.add_cyl(f"WheelSpoke_{wtag}_{sp_i}", 0.012, 0.155, g2b(math.cos(sa) * 0.088, math.sin(sa) * 0.088, wz), m["cast_iron"], rot=(0.0, math.pi * 0.5 - sa, 0.0), verts=12, parent=wpiv)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_south_security_door_leaf.glb"), "SouthDoorLeaf", cube_size=0.60, expected_pivots=("SouthDoorWheelPivot",))


# ==============================================================================
# 7. soviet_radiation_blast_door_frame.glb
#    Centered (0,0,0), clear width 3.10m, height 2.872m, depth 0.78m
# ==============================================================================
def build_radiation_blast_door_frame():
    b = CADBuilder("SovietRadiationBlastDoorFrame")
    m = standard_mats(b)
    portal_hw, seal_top_y, lintel_h, t_depth = 1.55, 2.872, 0.36, 0.78
    lintel_cy = seal_top_y + lintel_h * 0.5

    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0 else "R"
        b.add_box(f"JambCore_{stag}", (0.18, seal_top_y + lintel_h, t_depth), g2b(sx * (portal_hw + 0.09), (seal_top_y + lintel_h) * 0.5, 0.0), m["cast_iron"], bevel=0.004)
        b.add_box(f"JambSeal_{stag}", (0.028, seal_top_y, 0.026), g2b(sx * (portal_hw - 0.014), seal_top_y * 0.5, 0.096), m["rubber_black"])
        for fz, ftag in ((t_depth * 0.5 + 0.036, "F"), (-t_depth * 0.5 - 0.036, "B")):
            fsign = 1.0 if fz > 0 else -1.0
            b.add_box(f"JambFlange_{stag}_{ftag}", (0.28, seal_top_y, 0.068), g2b(sx * (portal_hw + 0.14), seal_top_y * 0.5, fz), m["cast_iron"], bevel=0.006, segments=3)
            b.add_box(f"CornerGusset_{stag}_{ftag}", (0.32, lintel_h, 0.068), g2b(sx * (portal_hw + 0.14), lintel_cy, fz), m["forged_steel"], bevel=0.005)
            for bi in range(8):
                by = 0.32 + bi * 0.36
                b.add_hex_bolt(f"FlangeBolt_{stag}_{ftag}_{bi}", 0.016, 0.022, g2b(sx * (portal_hw + 0.17), by, fz + fsign * 0.042), m["brass"])

    lintel_w = portal_hw * 2.0
    b.add_box("LintelCore", (lintel_w, lintel_h, t_depth), g2b(0.0, lintel_cy, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("LintelSeal", (lintel_w + 0.02, 0.028, 0.032), g2b(0.0, seal_top_y - 0.004, 0.096), m["rubber_black"])
    for fz, ftag in ((t_depth * 0.5 + 0.036, "F"), (-t_depth * 0.5 - 0.036, "B")):
        fsign = 1.0 if fz > 0 else -1.0
        b.add_box(f"LintelFace_{ftag}", (lintel_w - 0.02, lintel_h, 0.068), g2b(0.0, lintel_cy, fz), m["cast_iron"], bevel=0.005)
        b.add_box(f"LintelBrow_{ftag}", (lintel_w - 0.04, 0.080, 0.026), g2b(0.0, seal_top_y + 0.044, fz + fsign * 0.044), m["hazard_yellow"], bevel=0.002)
        for lx in (-1.20, -0.60, 0.0, 0.60, 1.20):
            b.add_hex_bolt(f"LintelBolt_{ftag}_{int(lx*100)}", 0.016, 0.022, g2b(lx, lintel_cy + 0.08, fz + fsign * 0.042), m["forged_steel"])

    # Heavy beveled tread threshold sill + central brass drop-bolt keeper + outer anchor bolts
    b.add_box("ThresholdSill", (lintel_w + 0.12, 0.024, t_depth + 0.08), g2b(0.0, 0.012, 0.0), m["tread_plate"], bevel=0.004)
    b.add_box("ThresholdKeeper", (0.16, 0.016, 0.14), g2b(0.0, 0.026, 0.0), m["brass"], bevel=0.001)
    for tx in (-1.10, -0.55, 0.55, 1.10):
        for tz in (-0.36, 0.36):
            b.add_hex_bolt(f"SillBolt_{int(tx*100)}_{int(tz*100)}", 0.012, 0.012, g2b(tx, 0.026, tz), m["cast_iron"], rot=(0.0, 0.0, 0.0))
    for sx in (-1.0, 1.0):
        for sy in (0.50, 1.05, 1.60, 2.15, 2.65):
            b.add_hex_bolt(f"SealRetainer_{int(sx)}_{int(sy*100)}", 0.009, 0.014, g2b(sx * (portal_hw - 0.012), sy, 0.112), m["forged_steel"])
    for lx in (-0.95, -0.35, 0.35, 0.95):
        b.add_hex_bolt(f"LintelSealScrew_{int(lx*100)}", 0.009, 0.014, g2b(lx, seal_top_y - 0.004, 0.112), m["forged_steel"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_radiation_blast_door_frame.glb"), "BlastFrame", cube_size=0.70)


# ==============================================================================
# 8 & 9. soviet_radiation_blast_door_leaf_l.glb / _r.glb
#    Hinge pivot (0,0,0), preserved pivot BlastDoorWheelPivot at (dir_x*1.16, 1.18, 0)
# ==============================================================================
def build_radiation_blast_door_leaf(is_left):
    side_tag = "L" if is_left else "R"
    b = CADBuilder(f"SovietRadiationBlastDoorLeaf{side_tag}")
    m = standard_mats(b)
    dir_x = 1.0 if is_left else -1.0
    leaf_w = 1.56
    cx = dir_x * (leaf_w * 0.5)
    rail_w = leaf_w - 0.290

    # Main armor core plate + top/bottom compression rubber gaskets + central meeting astragal
    b.add_box("DoorLeafCore", (leaf_w, 2.84, 0.132), g2b(cx, 1.43, 0.0), m["armor_door"], bevel=0.004)
    b.add_box("GasketTop", (leaf_w, 0.024, 0.155), g2b(cx, 2.862, 0.0), m["rubber_black"])
    b.add_box("GasketBot", (leaf_w, 0.026, 0.155), g2b(cx, 0.013, 0.0), m["rubber_black"])
    astragal_z = 0.088 if is_left else -0.088
    b.add_box("CentralAstragal", (0.090, 2.82, 0.036), g2b(dir_x * (leaf_w - 0.012), 1.43, astragal_z), m["forged_steel"], bevel=0.003)

    # Dual-side chamfered armor stiles, rails, tread kickplates, portholes, gearboxes, lock rods, & perimeter bolts
    for sz, ftag in ((1.0, "F"), (-1.0, "B")):
        fz = sz * 0.082
        b.add_box(f"StileJamb_{ftag}", (0.140, 2.82, 0.030), g2b(dir_x * 0.072, 1.43, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"StileMeet_{ftag}", (0.140, 2.82, 0.030), g2b(dir_x * (leaf_w - 0.072), 1.43, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"RailTop_{ftag}", (rail_w, 0.12, 0.030), g2b(cx, 2.77, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"RailMid_{ftag}", (rail_w, 0.10, 0.030), g2b(cx, 1.92, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"RailKick_{ftag}", (rail_w, 0.09, 0.030), g2b(cx, 0.56, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"Kickplate_{ftag}", (rail_w, 0.44, 0.022), g2b(cx, 0.28, sz * 0.077), m["tread_plate"], bevel=0.002)

        # Circular bolted brass porthole viewport at (dir_x * 0.78, 1.62)
        vp_x, vp_y = dir_x * 0.78, 1.62
        b.add_tube_ring(f"VpCollar_{ftag}", 0.172, 0.125, 0.036, g2b(vp_x, vp_y, sz * 0.084), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=32)
        b.add_tube_ring(f"VpBezel_{ftag}", 0.130, 0.104, 0.042, g2b(vp_x, vp_y, sz * 0.088), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), segs=32)
        b.add_cyl(f"VpGlass_{ftag}", 0.106, 0.012, g2b(vp_x, vp_y, sz * 0.106), m["glass_window"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0)
        for vbi in range(6):
            va = 2.0 * math.pi * vbi / 6.0
            b.add_hex_bolt(f"VpBolt_{ftag}_{vbi}", 0.009, 0.014, g2b(vp_x + math.cos(va) * 0.148, vp_y + math.sin(va) * 0.148, sz * 0.106), m["brass"])

        # Dogging gearbox + upper/lower vertical stainless locking rods + keeper brackets
        gb_x, gb_y = dir_x * 1.16, 1.18
        b.add_cyl(f"Gearbox_{ftag}", 0.122, 0.054, g2b(gb_x, gb_y, sz * 0.090), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
        b.add_cyl(f"DogRodUp_{ftag}", 0.014, 1.32, g2b(gb_x, 1.84, sz * 0.092), m["chrome_bezel"], verts=14)
        b.add_cyl(f"DogRodDn_{ftag}", 0.014, 0.84, g2b(gb_x, 0.74, sz * 0.092), m["chrome_bezel"], verts=14)
        for gy in (0.42, 2.48):
            b.add_box(f"RodKeeper_{ftag}_{int(gy*100)}", (0.048, 0.042, 0.040), g2b(gb_x, gy, sz * 0.092), m["cast_iron"])

        for bi, by_s in enumerate((0.24, 0.72, 1.20, 1.68, 2.16, 2.64)):
            b.add_hex_bolt(f"EdgeBoltJ_{ftag}_{bi}", 0.014, 0.018, g2b(dir_x * 0.072, by_s, sz * 0.102), m["forged_steel"])
            b.add_hex_bolt(f"EdgeBoltM_{ftag}_{bi}", 0.014, 0.018, g2b(dir_x * (leaf_w - 0.072), by_s, sz * 0.102), m["forged_steel"])

    # 3 Oversized barrel hinges + brass caps + bolted strap plates
    for hy in (0.44, 1.43, 2.42):
        b.add_cyl(f"BarrelHinge_{int(hy*100)}", 0.044, 0.28, g2b(dir_x * 0.018, hy, 0.095), m["cast_iron"], verts=20)
        b.add_cyl(f"HingeCap_{int(hy*100)}", 0.048, 0.024, g2b(dir_x * 0.018, hy + 0.15, 0.095), m["brass"], verts=18)
        b.add_box(f"HingeStrap_{int(hy*100)}", (0.42, 0.11, 0.028), g2b(dir_x * 0.23, hy, 0.104), m["forged_steel"], bevel=0.003)
        for sbx in (0.20, 0.36):
            b.add_hex_bolt(f"StrapBolt_{int(hy*100)}_{int(sbx*100)}", 0.012, 0.016, g2b(dir_x * sbx, hy, 0.122), m["brass"])

    # Preserved child pivot BlastDoorWheelPivot at (dir_x * 1.16, 1.18, 0.0)
    wpiv = b.make_pivot("BlastDoorWheelPivot", g2b(dir_x * 1.16, 1.18, 0.0), preserve=True)
    b.add_cyl("WheelAxleShaft", 0.044, 0.34, g2b(0.0, 0.0, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=wpiv)
    for wtag, side_z in (("F", 1.0), ("B", -1.0)):
        wz = side_z * 0.175
        b.add_torus(f"WheelRim_{wtag}", 0.222, 0.018, g2b(0.0, 0.0, wz), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=12, parent=wpiv)
        b.add_cyl(f"WheelBoss_{wtag}", 0.058, 0.042, g2b(0.0, 0.0, wz), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=wpiv)
        b.add_hex_bolt(f"WheelNut_{wtag}", 0.020, 0.020, g2b(0.0, 0.0, wz + side_z * 0.024), m["forged_steel"], parent=wpiv)
        for si in range(6):
            sa = 2.0 * math.pi * si / 6.0
            b.add_cyl(f"WheelSpoke_{wtag}_{si}", 0.014, 0.205, g2b(math.cos(sa) * 0.11, math.sin(sa) * 0.11, wz), m["alarm_red"], rot=(0.0, math.pi * 0.5 - sa, 0.0), verts=12, parent=wpiv)
        b.add_cyl(f"CrankKnob_{wtag}", 0.017, 0.078, g2b(0.18, 0.12, wz + side_z * 0.036), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16, parent=wpiv)

    fname = "soviet_radiation_blast_door_leaf_l.glb" if is_left else "soviet_radiation_blast_door_leaf_r.glb"
    return b.finalize_and_export(os.path.join(OUT_DIR, fname), f"BlastLeaf{side_tag}", cube_size=0.65, expected_pivots=("BlastDoorWheelPivot",))


# ==============================================================================
# 10. soviet_elevator_landing_portal.glb
#     Origin (2.43, 0, -40.0) in elevator local space (Y=0..2.80m, facing -X)
# ==============================================================================
def build_elevator_landing_portal():
    b = CADBuilder("SovietElevatorLandingPortal")
    m = standard_mats(b)
    pw, ph = 1.24, 2.38

    # Walkable threshold sill (+0.13 X = 2.56) + recessed twin sliding guide grooves + hazard bevel
    b.add_box("ThresholdSillMain", (0.70, 0.028, pw + 0.06), g2b(0.13, -0.010, 0.0), m["tread_plate"], bevel=0.004)
    b.add_box("GuideGrooveTrackA", (0.022, 0.010, pw + 0.04), g2b(0.355, 0.005, 0.0), m["cast_iron"])
    b.add_box("GuideGrooveTrackB", (0.022, 0.010, pw + 0.04), g2b(0.400, 0.005, 0.0), m["cast_iron"])
    b.add_box("ThresholdNoseEdge", (0.042, 0.024, pw + 0.06), g2b(-0.20, -0.010, 0.0), m["forged_steel"], bevel=0.002)

    # Deep steel portal throat jambs & header (centered X=0 -> 2.43)
    b.add_box("ThroatJambN", (0.44, ph - 0.004, 0.09), g2b(0.0, ph * 0.5, -pw * 0.5 - 0.045), m["cast_iron"], bevel=0.003)
    b.add_box("ThroatJambS", (0.44, ph - 0.004, 0.09), g2b(0.0, ph * 0.5, pw * 0.5 + 0.045), m["cast_iron"], bevel=0.003)
    b.add_box("ThroatHeader", (0.44, 0.16, pw + 0.18), g2b(0.0, ph + 0.08, 0.0), m["cast_iron"], bevel=0.003)

    # Front Hall/Room-facing chamfered architrave surround (X = -0.25 -> 2.18) + corner gussets + 16 hex bolts
    b.add_box("FrontTrimN", (0.06, ph + 0.34, 0.14), g2b(-0.25, (ph + 0.34) * 0.5, -pw * 0.5 - 0.07), m["forged_steel"], bevel=0.005)
    b.add_box("FrontTrimS", (0.06, ph + 0.34, 0.14), g2b(-0.25, (ph + 0.34) * 0.5, pw * 0.5 + 0.07), m["forged_steel"], bevel=0.005)
    b.add_box("FrontHeader", (0.08, 0.36, pw + 0.28), g2b(-0.26, ph + 0.18, 0.0), m["cast_iron"], bevel=0.005)
    b.add_box("HazardBrow", (0.03, 0.07, pw + 0.04), g2b(-0.30, ph + 0.03, 0.0), m["hazard_yellow"], bevel=0.002)
    for sz in (-1.0, 1.0):
        b.add_box(f"FrontCornerGusset_{int(sz)}", (0.025, 0.16, 0.16), g2b(-0.295, ph + 0.08, sz * (pw * 0.5 + 0.06)), m["forged_steel"], rot=rot_g2b(45.0, 0.0, 0.0))
        for jy in (0.25, 0.65, 1.05, 1.45, 1.85, 2.25, 2.55):
            b.add_hex_bolt(f"TrimBolt_{int(sz)}_{int(jy*100)}", 0.011, 0.016, g2b(-0.290, jy, sz * (pw * 0.5 + 0.07)), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for hz in (-0.42, -0.14, 0.14, 0.42):
        b.add_hex_bolt(f"HdrTrimBolt_{int(hz*100)}", 0.011, 0.016, g2b(-0.306, ph + 0.28, hz), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    # Overhead Landing Transceiver Indicator Housing (X = -0.31 -> 2.12, Y = 2.57, Z = 0.0 -> hollow bezel around window!)
    ix, iy = -0.31, 2.57
    b.add_box("IndHousingBox", (0.052, 0.18, 0.54), g2b(ix, iy, 0.0), m["bakelite"], bevel=0.004)
    b.add_box("IndFaceBack", (0.012, 0.12, 0.46), g2b(ix - 0.022, iy, 0.0), m["cast_iron"])
    b.add_box("IndBezelT", (0.016, 0.022, 0.50), g2b(ix - 0.028, iy + 0.068, 0.0), m["forged_steel"])
    b.add_box("IndBezelB", (0.016, 0.022, 0.50), g2b(ix - 0.028, iy - 0.068, 0.0), m["forged_steel"])
    b.add_box("IndBezelN", (0.016, 0.114, 0.022), g2b(ix - 0.028, iy, -0.239), m["forged_steel"])
    b.add_box("IndBezelS", (0.016, 0.114, 0.022), g2b(ix - 0.028, iy, 0.239), m["forged_steel"])
    for bz in (-0.23, 0.23):
        for by in (-0.066, 0.066):
            b.add_hex_bolt(f"IndScrew_{int(bz*100)}_{int(by*1000)}", 0.005, 0.008, g2b(ix - 0.036, iy + by, bz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # South-Jamb Hall Call Station Housing (X = -0.29 -> 2.14, Y = 1.24, Z = +0.69) + conduit riser
    cx, cy, cz = -0.29, 1.24, pw * 0.5 + 0.07
    b.add_box("CallBoxBackplate", (0.018, 0.28, 0.16), g2b(cx - 0.008, cy, cz), m["cast_iron"], bevel=0.002)
    b.add_box("CallBoxBody", (0.048, 0.26, 0.14), g2b(cx - 0.022, cy, cz), m["cast_iron"], bevel=0.004)
    b.add_box("CallFaceFrame", (0.012, 0.21, 0.11), g2b(cx - 0.046, cy, cz), m["forged_steel"], bevel=0.001)
    for cz_b in (-0.06, 0.06):
        for cy_b in (-0.115, 0.115):
            b.add_hex_bolt(f"CallScrew_{int(cz_b*100)}_{int(cy_b*1000)}", 0.0045, 0.008, g2b(cx - 0.048, cy + cy_b, cz + cz_b), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    b.add_cyl("CallConduitGland", 0.014, 0.022, g2b(cx - 0.020, cy + 0.138, cz), m["brass"], verts=12)
    b.add_cyl("CallConduitPipe", 0.009, 1.32, g2b(cx - 0.020, cy + 0.80, cz), m["forged_steel"], verts=10)
    for kcy in (1.65, 2.25):
        b.add_box(f"CallClamp_{int(kcy*100)}", (0.028, 0.022, 0.036), g2b(cx - 0.012, kcy, cz), m["cast_iron"])
        b.add_hex_bolt(f"CallClampBolt_{int(kcy*100)}", 0.0045, 0.008, g2b(cx - 0.028, kcy, cz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        for sy in (0.35, 0.95, 1.55, 2.15):
            b.add_hex_bolt(f"ThroatBolt_{int(sz)}_{int(sy*100)}", 0.008, 0.012, g2b(-0.08, sy, sz * (pw * 0.5 + 0.002)), m["forged_steel"])
            b.add_hex_bolt(f"ThroatBoltB_{int(sz)}_{int(sy*100)}", 0.008, 0.012, g2b(0.08, sy, sz * (pw * 0.5 + 0.002)), m["forged_steel"])
    for tz in (-0.54, -0.28, 0.0, 0.28, 0.54):
        b.add_hex_bolt(f"SillAnchor_{int((tz+1.0)*100)}", 0.008, 0.010, g2b(-0.14, 0.008, tz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"HdrGussetRivet_{int((tz+1.0)*100)}", 0.008, 0.012, g2b(-0.306, ph + 0.14, tz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for hz_c in (-0.42, -0.14, 0.14, 0.42):
        b.add_hex_bolt(f"HdrTopRivet_{int((hz_c+1.0)*100)}", 0.009, 0.012, g2b(-0.26, ph + 0.365, hz_c), m["forged_steel"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_elevator_landing_portal.glb"), "ElevPortal", cube_size=0.55)


# ==============================================================================
# 11. soviet_elevator_sliding_door_leaf.glb
#     Centered (0,0,0), 0.046 X x 2.36 Y x 0.65 Z (10x shared sliding doors)
# ==============================================================================
def build_elevator_sliding_door_leaf():
    b = CADBuilder("SovietElevatorSlidingDoorLeaf")
    m = standard_mats(b)
    pw, ph = 0.65, 2.36
    y_bot, y_top = -ph * 0.5, ph * 0.5
    win_y0, win_y1, win_w = 0.22, 0.62, 0.12
    kick_h, top_trim_h = 0.32, 0.09
    stile_w = (pw - win_w) * 0.5
    win_h = win_y1 - win_y0
    win_cy = (win_y0 + win_y1) * 0.5

    # Kickplate (tread_plate), main armor mid/upper panels, top hanger track carriage + twin steel guide rollers
    b.add_box("LeafKickplate", (0.042, kick_h, pw), g2b(0.0, y_bot + kick_h * 0.5, 0.0), m["tread_plate"], bevel=0.002)
    mid_h = win_y0 - (y_bot + kick_h)
    b.add_box("LeafCoreLow", (0.036, mid_h, pw), g2b(0.0, y_bot + kick_h + mid_h * 0.5, 0.0), m["armor_door"], bevel=0.002)
    up_h = (y_top - top_trim_h) - win_y1
    b.add_box("LeafCoreHigh", (0.036, up_h, pw), g2b(0.0, win_y1 + up_h * 0.5, 0.0), m["armor_door"], bevel=0.002)
    b.add_box("LeafTrimTop", (0.044, top_trim_h, pw), g2b(0.0, y_top - top_trim_h * 0.5, 0.0), m["forged_steel"], bevel=0.002)
    b.add_box("LeafStileN", (0.036, win_h, stile_w), g2b(0.0, win_cy, -(win_w * 0.5 + stile_w * 0.5)), m["armor_door"], bevel=0.002)
    b.add_box("LeafStileS", (0.036, win_h, stile_w), g2b(0.0, win_cy, win_w * 0.5 + stile_w * 0.5), m["armor_door"], bevel=0.002)

    # Dual-side reinforcing horizontal ribs + seam rivets
    for ry in (-0.82, -0.45, 0.08, 0.78):
        b.add_box(f"LeafStiffRib_{int((ry+1.5)*100)}", (0.044, 0.028, pw - 0.04), g2b(0.0, ry, 0.0), m["forged_steel"], bevel=0.001)
    for rz in (-0.28, -0.14, 0.14, 0.28):
        for ry in (-1.12, -0.88, -0.45, 0.08, 0.78, 1.12):
            for sx in (-1.0, 1.0):
                b.add_hex_bolt(f"LeafRivet_{int(sx)}_{int((ry+1.5)*100)}_{int(rz*100)}", 0.005, 0.006, g2b(sx * 0.022, ry, rz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Hollow 4-piece riveted steel vision bezel + translucent glass + vertical security bar
    b.add_box("VisionBezelT", (0.048, 0.024, win_w + 0.048), g2b(0.0, win_y1 - 0.011, 0.0), m["cast_iron"], bevel=0.001)
    b.add_box("VisionBezelB", (0.048, 0.024, win_w + 0.048), g2b(0.0, win_y0 + 0.011, 0.0), m["cast_iron"], bevel=0.001)
    b.add_box("VisionBezelN", (0.048, win_h - 0.044, 0.024), g2b(0.0, win_cy, -(win_w * 0.5 + 0.012)), m["cast_iron"], bevel=0.001)
    b.add_box("VisionBezelS", (0.048, win_h - 0.044, 0.024), g2b(0.0, win_cy, win_w * 0.5 + 0.012), m["cast_iron"], bevel=0.001)
    b.add_box("VisionGlass", (0.010, win_h - 0.044, win_w - 0.004), g2b(0.0, win_cy, 0.0), m["glass_window"], bevel=0.0)
    b.add_cyl("VisionCenterMullion", 0.0045, win_h - 0.044, g2b(0.0, win_cy, 0.0), m["forged_steel"], verts=10)
    for sx in (-1.0, 1.0):
        for bz in (-(win_w * 0.5 + 0.012), win_w * 0.5 + 0.012):
            for by in (win_y0 + 0.014, win_cy, win_y1 - 0.014):
                b.add_hex_bolt(f"BezelScrew_{int(sx)}_{int(bz*1000)}_{int(by*1000)}", 0.004, 0.006, g2b(sx * 0.025, by, bz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Recessed flush pull handle pockets on both sides + vertical rubber bumper gaskets on both meeting edges
    for sx in (-1.0, 1.0):
        b.add_box(f"PullPocket_{int(sx)}", (0.012, 0.14, 0.044), g2b(sx * 0.020, -0.10, -0.22), m["bakelite"])
        b.add_box(f"PullLip_{int(sx)}", (0.014, 0.15, 0.010), g2b(sx * 0.022, -0.10, -0.245), m["forged_steel"])
    for sz in (-1.0, 1.0):
        b.add_box(f"MeetingGasket_{int(sz)}", (0.038, ph - 0.004, 0.018), g2b(0.0, 0.0, sz * (pw * 0.5 - 0.002)), m["rubber_black"])

    # Overhead hanger trolley rollers & top guide pins + bottom sill guide shoes
    for rz in (-0.22, 0.22):
        b.add_box(f"HangerStrap_{int(rz*100)}", (0.028, 0.06, 0.044), g2b(0.0, y_top + 0.01, rz), m["cast_iron"])
        b.add_cyl(f"HangerRoller_{int(rz*100)}", 0.022, 0.018, g2b(0.0, y_top + 0.028, rz), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
        b.add_hex_bolt(f"RollerAxle_{int(rz*100)}", 0.007, 0.032, g2b(0.0, y_top + 0.028, rz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
        b.add_box(f"BottomGuideShoe_{int(rz*100)}", (0.018, 0.024, 0.048), g2b(0.0, y_bot - 0.006, rz), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_elevator_sliding_door_leaf.glb"), "ElevDoorLeaf", cube_size=0.50)


# ==============================================================================
# 12. soviet_elevator_cab_interior.glb
#     Origin (cab_cx=4.04, 0, cab_cz=-39.71); 2.20 X x 2.58 Y x 1.94 Z; West doorway open
# ==============================================================================
def build_elevator_cab_interior():
    b = CADBuilder("SovietElevatorCabInterior")
    m = standard_mats(b)
    cab_w_x, cab_h, cab_w_z = 2.20, 2.58, 1.94
    hx, hz = cab_w_x * 0.5, cab_w_z * 0.5  # ±1.10, ±0.97
    portal_z0, portal_z1, portal_h = -0.91, 0.33, 2.38  # relative to cab_cz = -39.71!

    # Diamond-plate cab floor deck + perimeter baseboard trim + corner floor plugs
    b.add_box("CabFloorDeck", (cab_w_x, 0.18, cab_w_z), g2b(0.0, -0.09, 0.0), m["tread_plate"], bevel=0.003)
    b.add_box("BaseboardE", (0.024, 0.14, cab_w_z - 0.16), g2b(hx - 0.092, 0.07, 0.0), m["cast_iron"])
    b.add_box("BaseboardN", (cab_w_x - 0.10, 0.14, 0.024), g2b(0.0, 0.07, -hz + 0.092), m["cast_iron"])
    b.add_box("BaseboardS", (cab_w_x - 0.10, 0.14, 0.024), g2b(0.0, 0.07, hz - 0.092), m["cast_iron"])

    # Coffered heavy ceiling + outer cornice ribs + West lintel + Front-South return wall
    b.add_box("CabCeilingDeck", (cab_w_x, 0.16, cab_w_z), g2b(0.0, cab_h + 0.08, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("CabBackWall", (0.08, cab_h - 0.008, cab_w_z - 0.164), g2b(hx - 0.04, cab_h * 0.5, 0.0), m["armor_door"], bevel=0.003)
    b.add_box("CabNorthWall", (cab_w_x - 0.004, cab_h - 0.008, 0.08), g2b(0.0, cab_h * 0.5, -hz + 0.04), m["armor_door"], bevel=0.003)
    b.add_box("CabSouthWall", (cab_w_x - 0.004, cab_h - 0.008, 0.08), g2b(0.0, cab_h * 0.5, hz - 0.04), m["armor_door"], bevel=0.003)

    ret_len = (hz - 0.082) - portal_z1
    ret_cz = (portal_z1 + hz - 0.082) * 0.5
    b.add_box("CabFrontReturn", (0.10, cab_h - 0.008, ret_len), g2b(-hx + 0.05, cab_h * 0.5, ret_cz), m["forged_steel"], bevel=0.002)
    hdr_h = cab_h - portal_h - 0.006
    hdr_len = portal_z1 - (-hz + 0.082)
    hdr_cz = (-hz + 0.082 + portal_z1) * 0.5
    b.add_box("CabFrontHeader", (0.10, hdr_h, hdr_len), g2b(-hx + 0.05, portal_h + hdr_h * 0.5, hdr_cz), m["forged_steel"], bevel=0.002)

    # Interior coffered vertical ribs, ceiling beams, & 36 brass/iron rivets
    for rx in (-0.70, 0.0, 0.70):
        b.add_box(f"WallRibN_{int((rx+1)*100)}", (0.04, cab_h - 0.10, 0.024), g2b(rx, cab_h * 0.5, -hz + 0.094), m["forged_steel"], bevel=0.001)
        b.add_box(f"WallRibS_{int((rx+1)*100)}", (0.04, cab_h - 0.10, 0.024), g2b(rx, cab_h * 0.5, hz - 0.094), m["forged_steel"], bevel=0.001)
        b.add_box(f"CeilRib_{int((rx+1)*100)}", (0.05, 0.04, cab_w_z - 0.18), g2b(rx, cab_h - 0.022, 0.0), m["cast_iron"], bevel=0.001)
        for ry in (0.45, 1.05, 1.65, 2.25):
            b.add_hex_bolt(f"RibRivetN_{int((rx+1)*100)}_{int(ry*100)}", 0.008, 0.010, g2b(rx, ry, -hz + 0.110), m["brass"])
            b.add_hex_bolt(f"RibRivetS_{int((rx+1)*100)}_{int(ry*100)}", 0.008, 0.010, g2b(rx, ry, hz - 0.110), m["brass"])
    for rz in (-0.52, 0.0, 0.52):
        b.add_box(f"WallRibE_{int((rz+1)*100)}", (0.024, cab_h - 0.10, 0.04), g2b(hx - 0.094, cab_h * 0.5, rz), m["forged_steel"], bevel=0.001)
        for ry in (0.45, 1.05, 1.65, 2.25):
            b.add_hex_bolt(f"RibRivetE_{int((rz+1)*100)}_{int(ry*100)}", 0.008, 0.010, g2b(hx - 0.110, ry, rz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Wraparound brushed stainless handrails on East (X=hx-0.14) & North (Z=-hz+0.14) walls + wall rosette flanges
    b.add_cyl("HandrailEast", 0.018, cab_w_z - 0.36, g2b(hx - 0.14, 0.96, 0.0), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_cyl("HandrailNorth", 0.018, cab_w_x - 0.36, g2b(0.0, 0.96, -hz + 0.14), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for hz_b in (-hz + 0.28, 0.0, hz - 0.28):
        b.add_cyl(f"RailFlangeE_{int((hz_b+1)*100)}", 0.036, 0.012, g2b(hx - 0.086, 0.96, hz_b), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
        b.add_box(f"RailStandoffE_{int((hz_b+1)*100)}", (0.06, 0.028, 0.028), g2b(hx - 0.11, 0.96, hz_b), m["forged_steel"])
    for hx_b in (-hx + 0.32, 0.0, hx - 0.32):
        b.add_cyl(f"RailFlangeN_{int((hx_b+1)*100)}", 0.036, 0.012, g2b(hx_b, 0.96, -hz + 0.086), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        b.add_box(f"RailStandoffN_{int((hx_b+1)*100)}", (0.028, 0.028, 0.06), g2b(hx_b, 0.96, -hz + 0.11), m["forged_steel"])

    # Ceiling emergency escape hatch at (0.20, cab_h, 0.0) + latch bar + ventilation louver grille
    ex = 0.20
    b.add_box("HatchFrame", (0.64, 0.032, 0.64), g2b(ex, cab_h - 0.016, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("HatchLidPanel", (0.56, 0.022, 0.56), g2b(ex, cab_h - 0.008, 0.0), m["forged_steel"], bevel=0.002)
    b.add_box("HatchHazardStrip", (0.58, 0.008, 0.032), g2b(ex, cab_h - 0.022, 0.28), m["hazard_yellow"])
    b.add_cyl("HatchGrabHandle", 0.009, 0.14, g2b(ex, cab_h - 0.040, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    for lx in (-0.24, 0.24):
        b.add_cyl(f"HatchHinge_{int(lx*100)}", 0.012, 0.06, g2b(ex + lx, cab_h - 0.026, -0.28), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    b.add_box("VentGrilleFrame", (0.36, 0.024, 0.28), g2b(-0.40, cab_h - 0.012, -0.52), m["cast_iron"])
    for vi in range(5):
        b.add_box(f"VentLouver_{vi}", (0.32, 0.010, 0.016), g2b(-0.40, cab_h - 0.020, -0.60 + vi * 0.04), m["forged_steel"], rot=rot_g2b(22.0, 0.0, 0.0))
    for rx in (-0.85, -0.45, 0.0, 0.45, 0.85):
        b.add_hex_bolt(f"BaseBoltN_{int(rx*100)}", 0.008, 0.010, g2b(rx, 0.07, -hz + 0.106), m["forged_steel"])
        b.add_hex_bolt(f"BaseBoltS_{int(rx*100)}", 0.008, 0.010, g2b(rx, 0.07, hz - 0.106), m["forged_steel"])
    for hz_b in (-0.24, 0.24):
        for hx_b in (-0.28, 0.28):
            b.add_hex_bolt(f"HatchFrameBolt_{int(hx_b*100)}_{int(hz_b*100)}", 0.007, 0.010, g2b(ex + hx_b, cab_h - 0.032, hz_b), m["brass"], rot=(0.0, 0.0, 0.0))

    # East wall pad for CabCapacityPlaque (clean at (hx - 0.084, 1.86, 0.0))
    b.add_box("CapacityPlaquePad", (0.012, 0.22, 0.78), g2b(hx - 0.082, 1.86, 0.0), m["cast_iron"], bevel=0.001)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_elevator_cab_interior.glb"), "ElevCab", cube_size=0.75)


# ==============================================================================
# 13. soviet_elevator_cab_console.glb
#     Back flush Z=0, front +Z, 1.12W x 1.08H, hollow CRT bezel, button & key collars
# ==============================================================================
def build_elevator_cab_console():
    b = CADBuilder("SovietElevatorCabConsole")
    m = standard_mats(b)

    # Heavy chamfered cast-iron console cabinet + 12 perimeter hex bolts + top twin conduit risers + glands
    b.add_box("ConsoleCabinetBody", (1.12, 1.08, 0.11), g2b(0.0, 0.0, 0.055), m["cast_iron"], bevel=0.008, segments=3)
    b.add_box("ConsoleRecessFace", (1.02, 0.98, 0.016), g2b(0.0, 0.0, 0.112), m["console_face"], bevel=0.002)
    for cx in (-0.49, 0.49):
        for cy in (-0.46, -0.15, 0.15, 0.46):
            b.add_hex_bolt(f"CabinetBolt_{int(cx*100)}_{int(cy*100)}", 0.008, 0.012, g2b(cx, cy, 0.120), m["brass"])
    for cx_c in (-0.28, 0.28):
        b.add_cyl(f"TopGland_{int(cx_c*100)}", 0.024, 0.028, g2b(cx_c, 0.548, 0.045), m["brass"], verts=16)
        b.add_cyl(f"ConduitRiser_{int(cx_c*100)}", 0.015, 0.72, g2b(cx_c, 0.90, 0.045), m["chrome_bezel"], verts=16)

    # Hollow 4-piece Bakelite CRT shroud framing 0.60 x 0.17 ElevatorCRTScreen at (0, 0.265, 0.136)!
    cy_crt = 0.265
    b.add_box("CRTShroudT", (0.68, 0.028, 0.034), g2b(0.0, cy_crt + 0.098, 0.125), m["bakelite"], bevel=0.003)
    b.add_box("CRTShroudB", (0.68, 0.028, 0.034), g2b(0.0, cy_crt - 0.098, 0.125), m["bakelite"], bevel=0.003)
    b.add_box("CRTShroudL", (0.042, 0.170, 0.034), g2b(-0.319, cy_crt, 0.125), m["bakelite"], bevel=0.003)
    b.add_box("CRTShroudR", (0.042, 0.170, 0.034), g2b(0.319, cy_crt, 0.125), m["bakelite"], bevel=0.003)
    for bx in (-0.319, 0.0, 0.319):
        for by in (cy_crt - 0.098, cy_crt + 0.098):
            b.add_hex_bolt(f"CRTBezelBolt_{int(bx*100)}_{int(by*1000)}", 0.0045, 0.008, g2b(bx, by, 0.144), m["brass"])

    # Perforated intercom speaker grille & emergency alarm plate flanking CRT cheeks (X = ±0.43)
    for sx in (-1.0, 1.0):
        b.add_box(f"SpeakerEscutcheon_{int(sx)}", (0.12, 0.19, 0.012), g2b(sx * 0.43, cy_crt, 0.118), m["forged_steel"], bevel=0.001)
        for vi in range(5):
            b.add_box(f"SpeakerSlit_{int(sx)}_{vi}", (0.085, 0.010, 0.008), g2b(sx * 0.43, cy_crt - 0.056 + vi * 0.028, 0.124), m["bakelite"])
        for sbx in (-0.048, 0.048):
            b.add_hex_bolt(f"SpkScrew_{int(sx)}_{int(sbx*1000)}", 0.004, 0.006, g2b(sx * 0.43 + sbx, cy_crt + 0.080, 0.125), m["brass"])

    # Heavy brass guard bezels framing each tactile floor row (-0.265, -0.150, -0.035, 0.080) + bottom door toggle & keylock!
    for fi, ry in enumerate((-0.265, -0.150, -0.035, 0.080)):
        b.add_box(f"RowGuardT_{fi}", (0.145, 0.014, 0.018), g2b(-0.37, ry + 0.044, 0.122), m["brass"], bevel=0.001)
        b.add_box(f"RowGuardB_{fi}", (0.145, 0.014, 0.018), g2b(-0.37, ry - 0.044, 0.122), m["brass"], bevel=0.001)
        b.add_box(f"RowPlateRail_{fi}", (0.68, 0.094, 0.006), g2b(0.135, ry, 0.114), m["cast_iron"])
        b.add_hex_bolt(f"RowBoltL_{fi}", 0.005, 0.008, g2b(-0.46, ry, 0.122), m["brass"])
        b.add_hex_bolt(f"RowBoltR_{fi}", 0.005, 0.008, g2b(0.47, ry, 0.122), m["brass"])

    b.add_box("DoorToggleShroudT", (0.37, 0.014, 0.018), g2b(-0.26, -0.360, 0.122), m["brass"], bevel=0.001)
    b.add_box("DoorToggleShroudB", (0.37, 0.014, 0.018), g2b(-0.26, -0.450, 0.122), m["brass"], bevel=0.001)
    for tx in (-0.43, -0.26, -0.09):
        for ty in (-0.360, -0.450):
            b.add_hex_bolt(f"ToggleGuardScrew_{int((tx+1.0)*100)}_{int((ty+1.0)*1000)}", 0.0045, 0.008, g2b(tx, ty, 0.132), m["forged_steel"])
    # Clearance Key Switch heavy brass cylinder housing at (0.12, -0.405, 0.122)
    b.add_cyl("KeyCollarHousing", 0.036, 0.018, g2b(0.12, -0.405, 0.124), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22)
    b.add_tube_ring("KeyGuardRing", 0.042, 0.034, 0.014, g2b(0.12, -0.405, 0.132), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=22)
    b.add_hex_bolt("KeyHousingScrewL", 0.0045, 0.008, g2b(0.080, -0.405, 0.124), m["brass"])
    b.add_hex_bolt("KeyHousingScrewR", 0.0045, 0.008, g2b(0.160, -0.405, 0.124), m["brass"])
    for cx in (-0.42, -0.14, 0.14, 0.42):
        b.add_hex_bolt(f"HeaderRivet_{int(cx*100)}", 0.006, 0.009, g2b(cx, 0.495, 0.120), m["forged_steel"])
        b.add_hex_bolt(f"FooterRivet_{int(cx*100)}", 0.006, 0.009, g2b(cx, -0.495, 0.120), m["forged_steel"])
    for fi, ry in enumerate((-0.265, -0.150, -0.035, 0.080)):
        b.add_hex_bolt(f"GuardBoltL_{fi}", 0.0045, 0.008, g2b(-0.435, ry + 0.044, 0.132), m["forged_steel"])
        b.add_hex_bolt(f"GuardBoltR_{fi}", 0.0045, 0.008, g2b(-0.305, ry + 0.044, 0.132), m["forged_steel"])
        b.add_hex_bolt(f"RowInnerRivet_{fi}", 0.0045, 0.008, g2b(-0.22, ry, 0.118), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_elevator_cab_console.glb"), "ElevConsole", cube_size=0.50)


def main():
    builders = [
        build_caged_crimson_beacon,
        build_emergency_trip_lever,
        build_manifold_gauge_tree,
        build_technical_side_door,
        build_south_security_door_frame,
        build_south_security_door_leaf,
        build_radiation_blast_door_frame,
        lambda: build_radiation_blast_door_leaf(True),
        lambda: build_radiation_blast_door_leaf(False),
        build_elevator_landing_portal,
        build_elevator_sliding_door_leaf,
        build_elevator_cab_interior,
        build_elevator_cab_console,
    ]
    results = []
    for fn in builders:
        results.append(fn())
    print(f"[FORGE-BATCH6] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
