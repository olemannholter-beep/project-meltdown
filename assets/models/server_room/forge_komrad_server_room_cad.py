"""Blender 5.3 Hard-Surface & Organic CAD Forge: Floor 3 K.O.M.R.A.D.-84 Server Room Cathedral (6 Core GLBs).

Exports SIX 95-280+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/server_room/:
  1. komrad_mainframe_core_tower.glb    (monumental 7.60m neural core tower, preserved CoreRotorPivot at (0, 3.65, 0))
  2. komrad_tape_drive_rack.glb         (EC-5017 magnetic tape cabinet 2.58m tall, preserved TapeReelL & TapeReelR)
  3. komrad_crt_terminal_cluster.glb    (3-screen diagnostic workstation desk, open CRT bezels facing +Z/+-24 deg)
  4. komrad_cable_nest_arch.glb         (ceiling-anchored 6.40m span catenary umbilical cable truss & pipes)
  5. komrad_cryo_chiller_unit.glb       (twin torispherical Freon coolant vessels, copper condenser fins, spoked valves)
  6. komrad_suspended_monitor_rig.glb   (ceiling-mounted 2.35m drop 3-monitor gimbal rig)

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

    def add_turned_lathe(self, name, profile_rz, loc, mat, rot=(0.0, 0.0, 0.0), segs=32, parent=None):
        """Revolve a 2D (radius, godot_y) profile around the vertical axis to form a turned organic/machined solid."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        bottom_cap_center = None
        top_cap_center = None
        clean_pts = []
        for idx, (r, z_h) in enumerate(profile_rz):
            if r <= 1e-4:
                if idx == 0:
                    bottom_cap_center = bm.verts.new(Vector((0.0, 0.0, z_h)))
                elif idx == len(profile_rz) - 1:
                    top_cap_center = bm.verts.new(Vector((0.0, 0.0, z_h)))
                else:
                    clean_pts.append((0.002, z_h))
            else:
                clean_pts.append((r, z_h))
        for r, z_h in clean_pts:
            ring = []
            for s_i in range(segs):
                ang = 2.0 * math.pi * s_i / float(segs)
                ring.append(bm.verts.new(Vector((r * math.cos(ang), r * math.sin(ang), z_h))))
            rings.append(ring)
        for ri in range(len(rings) - 1):
            for s_i in range(segs):
                ns = (s_i + 1) % segs
                bm.faces.new((rings[ri][s_i], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][s_i]))
        if bottom_cap_center is not None and rings:
            for s_i in range(segs):
                ns = (s_i + 1) % segs
                bm.faces.new((bottom_cap_center, rings[0][ns], rings[0][s_i]))
        elif rings:
            bm.faces.new(list(reversed(rings[0])))
        if top_cap_center is not None and rings:
            for s_i in range(segs):
                ns = (s_i + 1) % segs
                bm.faces.new((top_cap_center, rings[-1][s_i], rings[-1][ns]))
        elif rings:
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

    def add_curved_leaf(self, name, length, width, arch_drop, cup_depth, twist_deg, loc, mat, rot=(0.0, 0.0, 0.0), parent=None):
        """Generate a double-sided arched botanical leaf blade with midrib cupping and authored UVs."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        nu = 10
        nw = 4
        top_grid = []
        bot_grid = []
        twist_rad = math.radians(twist_deg)
        for iu in range(nu + 1):
            t = iu / float(nu)
            w_env = math.sin(math.pow(t, 0.65) * math.pi)
            if t < 0.04:
                w_env = max(w_env, 0.14)
            half_w = 0.5 * width * w_env
            z_arch = (t * 0.34 - (t * t) * 1.18) * arch_drop
            y_dist = t * length
            tw = t * twist_rad
            ct, st = math.cos(tw), math.sin(tw)
            row_t = []
            row_b = []
            for iw in range(nw + 1):
                s = (iw / float(nw)) * 2.0 - 1.0
                x_local = s * half_w
                cup = (s * s) * cup_depth * w_env - (1.0 - min(1.0, abs(s) * 3.0)) * 0.004
                thick = max(0.0012, 0.0032 * (1.0 - 0.55 * abs(s)) * (1.0 - 0.45 * t))
                rx = x_local * ct - cup * st
                rz = x_local * st + cup * ct + z_arch
                row_t.append(bm.verts.new(Vector((rx, -y_dist, rz + thick * 0.5))))
                row_b.append(bm.verts.new(Vector((rx, -y_dist, rz - thick * 0.5))))
            top_grid.append(row_t)
            bot_grid.append(row_b)
        for iu in range(nu):
            for iw in range(nw):
                f1 = bm.faces.new((top_grid[iu][iw], top_grid[iu][iw + 1], top_grid[iu + 1][iw + 1], top_grid[iu + 1][iw]))
                f2 = bm.faces.new((bot_grid[iu][iw], bot_grid[iu + 1][iw], bot_grid[iu + 1][iw + 1], bot_grid[iu][iw + 1]))
                for l_i, lp in enumerate(f1.loops):
                    u_v = (iw + (1 if l_i in (1, 2) else 0)) / float(nw)
                    v_v = (iu + (1 if l_i in (2, 3) else 0)) / float(nu)
                    lp[uv_layer].uv = (u_v, v_v)
                for l_i, lp in enumerate(f2.loops):
                    u_v = (iw + (1 if l_i in (2, 3) else 0)) / float(nw)
                    v_v = (iu + (1 if l_i in (1, 2) else 0)) / float(nu)
                    lp[uv_layer].uv = (u_v, v_v)
        for iw in range(nw):
            bm.faces.new((top_grid[0][iw], bot_grid[0][iw], bot_grid[0][iw + 1], top_grid[0][iw + 1]))
            bm.faces.new((top_grid[nu][iw], top_grid[nu][iw + 1], bot_grid[nu][iw + 1], bot_grid[nu][iw]))
        for iu in range(nu):
            bm.faces.new((top_grid[iu][0], top_grid[iu + 1][0], bot_grid[iu + 1][0], bot_grid[iu][0]))
            bm.faces.new((top_grid[iu][nw], bot_grid[iu][nw], bot_grid[iu + 1][nw], top_grid[iu + 1][nw]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc)
        obj.rotation_euler = Euler(rot, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0, preserve_uv=True)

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
        "aged_paper": b.make_mat("aged_paper", (0.85, 0.81, 0.69, 1.0), metallic=0.0, roughness=0.86),
        "vinyl_brown": b.make_mat("vinyl_brown", (0.24, 0.15, 0.11, 1.0), metallic=0.02, roughness=0.68),
        "plant_foliage": b.make_mat("plant_foliage", (0.12, 0.28, 0.14, 1.0), metallic=0.0, roughness=0.38),
        "soil_dirt": b.make_mat("soil_dirt", (0.20, 0.14, 0.10, 1.0), metallic=0.0, roughness=0.95),
        "bronze_statue": b.make_mat("bronze_statue", (0.45, 0.34, 0.18, 1.0), metallic=0.82, roughness=0.34),
        "marble_plinth": b.make_mat("marble_plinth", (0.24, 0.26, 0.24, 1.0), metallic=0.04, roughness=0.38),
    }


def add_open_crt_shroud(b, prefix, w, h, d, m, parent, brass_bolts=True):
    """Build hollowed 4-piece Bakelite CRT bezel + outer steel hood centered on Z=0 facing +Z."""
    frame_t = 0.054
    b.add_box(f"{prefix}_Hood", (w + 0.07, h + 0.07, d * 0.72), g2b(0.0, 0.0, -d * 0.38), m["enamel_olive"], parent=parent, bevel=0.004)
    b.add_box(f"{prefix}_ScreenBack", (w - 0.02, h - 0.02, 0.026), g2b(0.0, 0.0, -0.026), m["bakelite"], parent=parent, bevel=0.001)
    b.add_box(f"{prefix}_BezelT", (w + frame_t * 2.0, frame_t, 0.062), g2b(0.0, h * 0.5 + frame_t * 0.5, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelB", (w + frame_t * 2.0, frame_t, 0.062), g2b(0.0, -(h * 0.5 + frame_t * 0.5), 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelL", (frame_t, h, 0.062), g2b(-(w * 0.5 + frame_t * 0.5), 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    b.add_box(f"{prefix}_BezelR", (frame_t, h, 0.062), g2b(w * 0.5 + frame_t * 0.5, 0.0, 0.0), m["bakelite"], parent=parent, bevel=0.003)
    if brass_bolts:
        for sx in (-1.0, 1.0):
            for sy in (-1.0, 1.0):
                b.add_hex_bolt(
                    f"{prefix}_Bolt_{int(sx)}_{int(sy)}",
                    0.007,
                    0.012,
                    g2b(sx * (w * 0.5 + frame_t * 0.5), sy * (h * 0.5 + frame_t * 0.5), 0.034),
                    m["brass"],
                    parent=parent,
                )


# ==============================================================================
# 1. komrad_mainframe_core_tower.glb
#    Monumental 7.60m Octagonal Soviet Neural Mainframe Core (CoreRotorPivot at (0, 3.65, 0))
# ==============================================================================
def build_mainframe_core_tower():
    b = CADBuilder("KomradMainframeCoreTower")
    m = server_mats(b)

    # Stepped brutalist octagonal plinth (Y=0..0.62m) + hazard rim + 12 cable boots + 24 hex anchor bolts
    b.add_cyl("PlinthBase", 2.48, 0.26, g2b(0.0, 0.13, 0.0), m["cast_iron"], verts=8, bevel=0.005)
    b.add_cyl("PlinthHazardRing", 2.24, 0.16, g2b(0.0, 0.34, 0.0), m["hazard_yellow"], verts=8, bevel=0.003)
    b.add_cyl("PlinthTopCap", 2.02, 0.18, g2b(0.0, 0.51, 0.0), m["forged_steel"], verts=8, bevel=0.004)
    b.add_torus("PlinthBrassTrim", 2.04, 0.022, g2b(0.0, 0.60, 0.0), m["brass"], major_segs=32, minor_segs=10)

    for i in range(8):
        ang = 2.0 * math.pi * i / 8.0
        cx, cz = math.sin(ang), math.cos(ang)
        for off in (-0.48, 0.0, 0.48):
            tx = cx * 2.28 + cz * off
            tz = cz * 2.28 - cx * off
            b.add_hex_bolt(f"AnchorBolt_{i}_{int(off*100)}", 0.026, 0.042, g2b(tx, 0.275, tz), m["brass"], rot=(0.0, 0.0, 0.0))

        # 8 curved gusset buttresses + floor-entry umbilical cable boots
        b.add_box(
            f"PlinthGusset_{i}",
            (0.18, 0.58, 0.42),
            g2b(cx * 1.94, 0.72, cz * 1.94),
            m["cast_iron"],
            rot=rot_g2b(-22.0, math.degrees(ang), 0.0),
            bevel=0.003,
        )
        bx, bz = cx * 2.08, cz * 2.08
        fx, fz = cx * 2.54, cz * 2.54
        b.add_cyl(f"FloorBootCollar_{i}", 0.088, 0.18, g2b(bx, 0.66, bz), m["brass"], verts=18)
        b.add_cyl(f"PlinthFloorGland_{i}", 0.072, 0.08, g2b(fx, 0.04, fz), m["brass"], verts=16)
        b.add_swept_tube(
            f"PlinthCableSweep_{i}",
            [g2b(fx, 0.03, fz), g2b(cx * 2.38, 0.18, cz * 2.38), g2b(cx * 2.16, 0.44, bz), g2b(bx, 0.72, bz)],
            0.044,
            m["cable_jacket"],
            sides=12,
        )

    # Lower Tier (Y=0.60..2.75m): Inner core cylinder + 4 Armored Logic Bays + 4 Diagonal Copper Busbar Bays
    b.add_cyl("InnerCoreChassis", 1.24, 4.30, g2b(0.0, 2.75, 0.0), m["cast_iron"], verts=24)
    for bi in range(4):
        yaw = bi * 90.0
        bay = b.make_pivot(f"LogicBay_{bi}", g2b(0.0, 0.0, 0.0), rot_g2b(0.0, yaw, 0.0))
        b.add_box(f"BayCabinet_{bi}", (1.36, 2.05, 0.44), g2b(0.0, 1.68, 1.44), m["enamel_olive"], parent=bay, bevel=0.005)
        b.add_box(f"BayDoorPlate_{bi}", (1.14, 1.78, 0.036), g2b(0.0, 1.66, 1.67), m["forged_steel"], parent=bay, bevel=0.003)
        b.add_box(f"BaySwitchStrip_{bi}", (0.98, 0.26, 0.036), g2b(0.0, 2.38, 1.70), m["bakelite"], parent=bay, bevel=0.002)
        b.add_box(f"BayBrassLatch_{bi}", (0.056, 0.22, 0.032), g2b(0.46, 1.56, 1.70), m["brass"], parent=bay)
        for fi in range(7):
            fx = -0.42 + fi * 0.14
            b.add_box(f"BayFin_{bi}_{fi}", (0.024, 1.24, 0.042), g2b(fx, 1.52, 1.70), m["cast_iron"], parent=bay, bevel=0.001)
        for li in range(5):
            lx = -0.36 + li * 0.18
            lmat = m["led_green"] if li != 2 else m["led_amber"]
            b.add_cyl(f"BayLed_{bi}_{li}", 0.018, 0.024, g2b(lx, 2.38, 1.725), lmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=12, parent=bay)

        # Mid-Crown Canted CRT Bay (Y=2.75..4.55m, opening centered (0, 3.65, 1.66) tilted +8 deg down)
        b.add_box(f"CrownModule_{bi}", (1.52, 1.68, 0.52), g2b(0.0, 3.65, 1.28), m["enamel_olive"], parent=bay, bevel=0.006)
        crt_piv = b.make_pivot(f"CoreCRTBay_{bi}", g2b(0.0, 3.65, 1.66), rot_g2b(8.0, 0.0, 0.0), parent=bay)
        add_open_crt_shroud(b, f"CoreCRT_{bi}", 1.24, 0.78, 0.34, m, crt_piv, brass_bolts=True)
        b.add_box(f"CrownAlarmTile_{bi}", (0.48, 0.10, 0.030), g2b(0.0, 2.98, 1.58), m["alarm_red"], parent=bay)
        b.add_box(f"CrownSubLabelPad_{bi}", (0.76, 0.14, 0.026), g2b(0.0, 4.30, 1.56), m["cast_iron"], parent=bay)

    # 4 Diagonal Copper Busbar & Ferrite-Window Bays (45, 135, 225, 315)
    for di in range(4):
        yaw = 45.0 + di * 90.0
        dbay = b.make_pivot(f"BusBay_{di}", g2b(0.0, 0.0, 0.0), rot_g2b(0.0, yaw, 0.0))
        b.add_box(f"BusFrame_{di}", (0.72, 4.05, 0.18), g2b(0.0, 2.62, 1.38), m["cast_iron"], parent=dbay, bevel=0.003)
        for bx_off in (-0.16, 0.0, 0.16):
            b.add_box(f"CopperBus_{di}_{int(bx_off*100)}", (0.044, 1.98, 0.024), g2b(bx_off, 1.62, 1.50), m["copper_bus"], parent=dbay, bevel=0.001)
        for cy in (0.88, 1.62, 2.36):
            b.add_box(f"CeramicClamp_{di}_{int(cy*100)}", (0.50, 0.056, 0.064), g2b(0.0, cy, 1.48), m["ceramic_white"], parent=dbay, bevel=0.002)
        b.add_box(f"RotorWindowBezelL_{di}", (0.052, 1.36, 0.055), g2b(-0.24, 3.65, 1.44), m["forged_steel"], parent=dbay)
        b.add_box(f"RotorWindowBezelR_{di}", (0.052, 1.36, 0.055), g2b(0.24, 3.65, 1.44), m["forged_steel"], parent=dbay)
        b.add_box(f"RotorGlass_{di}", (0.42, 1.30, 0.014), g2b(0.0, 3.65, 1.43), m["glass_window"], parent=dbay, bevel=0.0)

    # Preserved Child Pivot CoreRotorPivot (Y = 3.65m inside central glass observation core!)
    rotor = b.make_pivot("CoreRotorPivot", g2b(0.0, 3.65, 0.0), preserve=True)
    b.add_cyl("RotorGlowColumn", 0.82, 1.32, g2b(0.0, 0.0, 0.0), m["core_phosphor"], verts=20, parent=rotor, bevel=0.0)
    for ri in range(12):
        ra = 2.0 * math.pi * ri / 12.0
        b.add_box(
            f"RotorFerriteRib_{ri}",
            (0.07, 1.26, 0.09),
            g2b(math.sin(ra) * 0.90, 0.0, math.cos(ra) * 0.90),
            m["copper_bus"],
            rot=rot_g2b(0.0, math.degrees(ra), 0.0),
            parent=rotor,
            bevel=0.002,
        )
    for ry_r in (-0.52, 0.0, 0.52):
        b.add_torus(f"RotorRing_{int((ry_r+1)*100)}", 0.88, 0.038, g2b(0.0, ry_r, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=10, parent=rotor)

    # Monumental Upper Cryogenic & Umbilical Crown (Y=4.65..7.60m)
    b.add_cyl("CrownFlangeRing", 2.06, 0.22, g2b(0.0, 4.74, 0.0), m["cast_iron"], verts=24, bevel=0.004)
    b.add_turned_lathe(
        "UpperPlenumBell",
        [(0.0, 4.85), (1.84, 4.85), (1.76, 5.45), (1.64, 6.15), (1.78, 6.45), (1.78, 6.72), (1.42, 7.12), (0.95, 7.36), (0.0, 7.42)],
        g2b(0.0, 0.0, 0.0),
        m["enamel_olive"],
        segs=32,
    )
    b.add_cyl("UpperHazardCollar", 1.82, 0.20, g2b(0.0, 6.56, 0.0), m["hazard_yellow"], verts=32, bevel=0.002)
    b.add_cyl("TopRedBeaconHub", 0.30, 0.34, g2b(0.0, 7.56, 0.0), m["alarm_red"], verts=20, bevel=0.003)
    for ci_f in range(16):
        fa = 2.0 * math.pi * ci_f / 16.0
        b.add_box(
            f"CrownCoolingFin_{ci_f}",
            (0.04, 1.38, 0.24),
            g2b(math.sin(fa) * 1.80, 5.65, math.cos(fa) * 1.80),
            m["forged_steel"],
            rot=rot_g2b(0.0, math.degrees(fa), 0.0),
            bevel=0.002,
        )

    for ui in range(24):
        ua = 2.0 * math.pi * ui / 24.0
        ux, uz = math.sin(ua), math.cos(ua)
        r_gland = 1.74
        r_mid = 2.85 if (ui % 2 == 0) else 2.40
        r_top = 3.85 if (ui % 2 == 0) else 3.20
        y_g = 5.65 if (ui % 3 == 0) else 6.15
        b.add_cyl(f"UmbGland_{ui}", 0.068, 0.14, g2b(ux * r_gland, y_g, uz * r_gland), m["brass"], rot=rot_g2b(90.0, math.degrees(ua), 0.0), verts=14)
        b.add_swept_tube(
            f"UmbCable_{ui}",
            [
                g2b(ux * 1.68, y_g, uz * 1.68),
                g2b(ux * r_mid, y_g - 0.38 if (ui % 2 == 0) else y_g - 0.15, uz * r_mid),
                g2b(ux * (r_top * 0.90), 7.25, uz * (r_top * 0.90)),
                g2b(ux * r_top, 8.38, uz * r_top),
            ],
            0.044 if (ui % 2 == 0) else 0.030,
            m["cable_jacket"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_mainframe_core_tower.glb"), "CoreTower", cube_size=0.75, expected_pivots=("CoreRotorPivot",))


# ==============================================================================
# 2. komrad_tape_drive_rack.glb
#    Soviet EC-5017 Magnetic Tape & Logic Cabinet (1.08W x 2.58H x 0.92D, +Z front)
# ==============================================================================
def build_tape_drive_rack():
    b = CADBuilder("KomradTapeDriveRack")
    m = server_mats(b)

    b.add_box("RackPlinth", (1.08, 0.16, 0.92), g2b(0.0, 0.08, 0.0), m["cast_iron"], bevel=0.003)
    for fx in (-0.46, 0.46):
        for fz in (-0.39, 0.39):
            b.add_hex_bolt(f"LevelFoot_{int(fx*100)}_{int(fz*100)}", 0.020, 0.032, g2b(fx, 0.175, fz), m["brass"], rot=(0.0, 0.0, 0.0))

    b.add_box("RackBody", (1.04, 2.30, 0.86), g2b(0.0, 1.31, -0.02), m["enamel_olive"], bevel=0.004)
    b.add_box("RackFrontHeader", (1.06, 0.16, 0.90), g2b(0.0, 2.48, 0.0), m["cast_iron"], bevel=0.004)
    for sx in (-0.50, 0.50):
        b.add_box(f"FrontTrimStile_{int(sx*100)}", (0.048, 2.26, 0.048), g2b(sx, 1.29, 0.415), m["forged_steel"], bevel=0.002)
        for ry in (0.30, 0.78, 1.26, 1.74, 2.22):
            b.add_hex_bolt(f"StileBolt_{int(sx*100)}_{int(ry*100)}", 0.008, 0.012, g2b(sx, ry, 0.442), m["brass"])

    b.add_box("LowerDoorPanel", (0.90, 0.92, 0.034), g2b(0.0, 0.64, 0.415), m["forged_steel"], bevel=0.002)
    for li in range(9):
        ly = 0.28 + li * 0.072
        b.add_box(f"IntakeLouver_{li}", (0.72, 0.026, 0.018), g2b(0.0, ly, 0.436), m["cast_iron"], rot=rot_g2b(22.0, 0.0, 0.0))
    b.add_box("LowerHandle", (0.026, 0.18, 0.030), g2b(0.39, 0.76, 0.442), m["brass"], bevel=0.002)
    b.add_box("RearServiceDoor", (0.84, 2.02, 0.026), g2b(0.0, 1.30, -0.452), m["forged_steel"], bevel=0.002)
    for rbx in (-0.37, 0.37):
        for rby in (0.40, 1.02, 1.64, 2.24):
            b.add_hex_bolt(f"RearDoorBolt_{int(rbx*100)}_{int(rby*100)}", 0.010, 0.014, g2b(rbx, rby, -0.468), m["brass"])
    b.add_box("UpperNameplatePad", (0.70, 0.095, 0.020), g2b(0.0, 2.48, 0.456), m["cast_iron"], bevel=0.001)
    for nbx in (-0.31, 0.31):
        b.add_hex_bolt(f"NamePadBolt_{int(nbx*100)}", 0.007, 0.010, g2b(nbx, 2.48, 0.468), m["brass"])

    b.add_box("ControlDeckPlate", (0.92, 0.34, 0.038), g2b(0.0, 1.32, 0.422), m["bakelite"], bevel=0.002)
    for si in range(7):
        sx_t = -0.36 + si * 0.12
        b.add_cyl(f"SwitchBat_{si}", 0.009, 0.030, g2b(sx_t, 1.24, 0.452), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"StatusLamp_{si}", 0.013, 0.018, g2b(sx_t, 1.38, 0.446), m["led_green"] if si % 3 != 1 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    for pi in (-0.20, 0.16):
        b.add_cyl(f"PatchJackL_{int(pi*100)}", 0.013, 0.020, g2b(pi - 0.11, 1.28, 0.444), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"PatchJackR_{int(pi*100)}", 0.013, 0.020, g2b(pi + 0.13, 1.30, 0.444), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_swept_tube(
            f"PatchCord_{int(pi*100)}",
            [g2b(pi - 0.11, 1.28, 0.442), g2b(pi, 1.16, 0.515), g2b(pi + 0.13, 1.30, 0.442)],
            0.009,
            m["alarm_red"] if pi < 0 else m["hazard_yellow"],
            sides=8,
        )

    b.add_box("TapeDeckPlate", (0.90, 0.82, 0.034), g2b(0.0, 1.94, 0.360), m["chrome_bezel"], bevel=0.002)
    b.add_box("ReadWriteHeadBlock", (0.16, 0.14, 0.060), g2b(0.0, 1.66, 0.398), m["brass"], bevel=0.002)
    b.add_swept_tube(
        "MagneticTapePath",
        [
            g2b(-0.31, 1.98, 0.395),
            g2b(-0.35, 1.68, 0.395),
            g2b(-0.20, 1.66, 0.400),
            g2b(0.0, 1.63, 0.408),
            g2b(0.20, 1.66, 0.400),
            g2b(0.35, 1.68, 0.395),
            g2b(0.31, 1.98, 0.395),
        ],
        0.008,
        m["bakelite"],
        sides=6,
    )
    for tx in (-0.35, 0.35):
        b.add_box(f"VacuumColumn_{int(tx*100)}", (0.074, 0.42, 0.034), g2b(tx, 1.75, 0.392), m["cast_iron"], bevel=0.001)
        b.add_cyl(f"TensionRoller_{int(tx*100)}", 0.024, 0.044, g2b(tx * 0.62, 1.66, 0.400), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)

    for rname, rx in (("TapeReelL", -0.215), ("TapeReelR", 0.215)):
        rpiv = b.make_pivot(rname, g2b(rx, 1.98, 0.395), preserve=True)
        b.add_cyl(f"{rname}_BackFlange", 0.180, 0.009, g2b(0.0, 0.0, -0.015), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32, parent=rpiv)
        b.add_cyl(f"{rname}_TapePack", 0.145, 0.020, g2b(0.0, 0.0, 0.0), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28, parent=rpiv)
        b.add_torus(f"{rname}_FrontRim", 0.175, 0.009, g2b(0.0, 0.0, 0.017), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=8, parent=rpiv)
        b.add_cyl(f"{rname}_HubClamp", 0.048, 0.034, g2b(0.0, 0.0, 0.009), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=rpiv)
        for sp_i in range(6):
            sa = 2.0 * math.pi * sp_i / 6.0
            b.add_box(
                f"{rname}_Spoke_{sp_i}",
                (0.125, 0.024, 0.007),
                g2b(math.cos(sa) * 0.105, math.sin(sa) * 0.105, 0.017),
                m["chrome_bezel"],
                rot=rot_g2b(0.0, 0.0, math.degrees(sa)),
                parent=rpiv,
                bevel=0.0005,
            )

    b.add_box("GlassDoorT", (0.94, 0.040, 0.026), g2b(0.0, 2.35, 0.435), m["cast_iron"])
    b.add_box("GlassDoorB", (0.94, 0.040, 0.026), g2b(0.0, 1.52, 0.435), m["cast_iron"])
    b.add_box("GlassDoorPane", (0.88, 0.78, 0.008), g2b(0.0, 1.94, 0.435), m["glass_window"], bevel=0.0)

    b.add_box("TopCableBusBar", (0.84, 0.07, 0.18), g2b(0.0, 2.58, -0.15), m["cast_iron"], bevel=0.002)
    b.add_cyl("RearCableSpine", 0.048, 2.48, g2b(0.0, 1.34, -0.49), m["cable_jacket"], verts=14)
    for gx in (-0.30, 0.0, 0.30):
        b.add_cyl(f"TopCableGland_{int(gx*100)}", 0.048, 0.10, g2b(gx, 2.64, -0.15), m["brass"], verts=16)
        b.add_swept_tube(
            f"TopUmbLoop_{int(gx*100)}",
            [g2b(gx, 2.66, -0.15), g2b(gx * 0.85, 2.76, -0.30), g2b(gx * 0.40, 2.66, -0.49), g2b(0.0, 2.56, -0.49)],
            0.026,
            m["cable_jacket"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_tape_drive_rack.glb"), "TapeRack", cube_size=0.55, expected_pivots=("TapeReelL", "TapeReelR"))


# ==============================================================================
# 3. komrad_crt_terminal_cluster.glb
#    3-Screen Soviet Mainframe Diagnostic Console Desk (1.72W x 2.02H x 1.00D)
# ==============================================================================
def build_crt_terminal_cluster():
    b = CADBuilder("KomradCrtTerminalCluster")
    m = server_mats(b)

    for sx in (-0.79, 0.79):
        b.add_box(f"DeskLegFront_{int(sx*100)}", (0.060, 0.78, 0.060), g2b(sx, 0.39, 0.40), m["cast_iron"], bevel=0.002)
        b.add_box(f"DeskLegBack_{int(sx*100)}", (0.060, 0.78, 0.060), g2b(sx, 0.39, -0.38), m["cast_iron"], bevel=0.002)
        b.add_box(f"DeskSkidFoot_{int(sx*100)}", (0.088, 0.030, 0.88), g2b(sx, 0.015, 0.01), m["forged_steel"], bevel=0.002)
        b.add_box(f"DeskKneeBrace_{int(sx*100)}", (0.048, 0.048, 0.76), g2b(sx, 0.23, 0.01), m["cast_iron"])
        for fz in (-0.38, 0.40):
            b.add_hex_bolt(f"DeskFootBolt_{int(sx*100)}_{int(fz*100)}", 0.013, 0.018, g2b(sx, 0.034, fz), m["brass"], rot=(0.0, 0.0, 0.0))

    b.add_box("UnderChassis", (1.48, 0.40, 0.58), g2b(0.0, 0.57, -0.10), m["enamel_olive"], bevel=0.004)
    b.add_box("DeskWorktop", (1.72, 0.052, 1.00), g2b(0.0, 0.79, 0.02), m["forged_steel"], bevel=0.003)
    b.add_box("KeyboardConsoleBase", (1.42, 0.14, 0.36), g2b(0.0, 0.87, 0.29), m["bakelite"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.004)

    for r in range(4):
        for c in range(14):
            kx = -0.41 + c * 0.045
            kz = 0.21 + r * 0.043
            ky = 0.952 - r * 0.009
            b.add_box(f"KeyCap_{r}_{c}", (0.031, 0.018, 0.031), g2b(kx, ky, kz), m["ceramic_white"] if (r == 3 and c == 6) else m["forged_steel"], bevel=0.001)
    for ti in range(6):
        tx = 0.30 + ti * 0.058
        b.add_cyl(f"DeskToggle_{ti}", 0.008, 0.028, g2b(tx, 0.965, 0.26), m["chrome_bezel"], rot=rot_g2b(24.0, 0.0, 0.0), verts=10)
    b.add_cyl("PaperTapeSpool", 0.082, 0.030, g2b(-0.60, 0.95, 0.23), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=22)

    b.add_box("BridgeShelf", (1.66, 0.058, 0.46), g2b(0.0, 1.16, -0.21), m["cast_iron"], bevel=0.003)
    for sx in (-0.68, 0.68):
        b.add_box(f"BridgePillar_{int(sx*100)}", (0.080, 0.38, 0.38), g2b(sx, 0.98, -0.21), m["cast_iron"], bevel=0.002)

    crt_specs = [
        ("CenterCRT", (0.0, 1.50, -0.02), 0.0, 0.52, 0.34),
        ("LeftCRT", (-0.58, 1.48, 0.09), 24.0, 0.42, 0.30),
        ("RightCRT", (0.58, 1.48, 0.09), -24.0, 0.42, 0.30),
    ]
    for cname, cpos, cyaw, cw, ch in crt_specs:
        cpiv = b.make_pivot(f"{cname}_Pivot", g2b(*cpos), rot_g2b(-6.0, cyaw, 0.0))
        add_open_crt_shroud(b, cname, cw, ch, 0.38, m, cpiv, brass_bolts=True)
        b.add_cyl(f"{cname}_Pedestal", 0.072, 0.16, g2b(cpos[0], 1.23, cpos[2] - 0.14), m["forged_steel"], verts=18)

    for ci, cx in enumerate((-0.28, 0.0, 0.28)):
        b.add_swept_tube(
            f"DeskRearUmbilical_{ci}",
            [g2b(cx, 0.92, -0.34), g2b(cx * 1.15, 0.54, -0.46), g2b(cx * 1.25, 0.16, -0.50), g2b(cx * 1.30, 0.02, -0.52)],
            0.032,
            m["cable_jacket"],
            sides=10,
        )
        b.add_cyl(f"DeskFloorBoot_{ci}", 0.050, 0.06, g2b(cx * 1.30, 0.03, -0.52), m["brass"], verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_crt_terminal_cluster.glb"), "CRTCluster", cube_size=0.50)


# ==============================================================================
# 4. komrad_cable_nest_arch.glb
#    Overhead 6.40m Steel Cable-Ladder Truss & Draped Umbilical Nest (Y=0..-1.65m)
# ==============================================================================
def build_cable_nest_arch():
    b = CADBuilder("KomradCableNestArch")
    m = server_mats(b)

    for sx in (-2.40, 2.40):
        b.add_box(f"AnchorPlate_{int(sx*100)}", (0.34, 0.04, 0.44), g2b(sx, -0.02, 0.0), m["cast_iron"], bevel=0.002)
        b.add_cyl(f"DropHanger_{int(sx*100)}", 0.038, 1.32, g2b(sx, -0.68, 0.0), m["forged_steel"], verts=16)
        for bz in (-0.15, 0.15):
            b.add_hex_bolt(f"CeilBolt_{int(sx*100)}_{int(bz*100)}", 0.015, 0.028, g2b(sx, -0.045, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    span_segs = 12
    for iz in (-0.28, 0.28):
        pts = []
        for si in range(span_segs + 1):
            t = si / float(span_segs)
            px = -2.90 + t * 5.80
            py = -1.10 - math.sin(t * math.pi) * 0.42
            pts.append(g2b(px, py, iz))
        b.add_swept_tube(f"TrussChord_{int(iz*100)}", pts, 0.036, m["cast_iron"], sides=10)
    for ri in range(13):
        t = ri / 12.0
        px = -2.80 + t * 5.60
        py = -1.10 - math.sin(t * math.pi) * 0.42
        b.add_box(f"LadderRung_{ri}", (0.044, 0.032, 0.60), g2b(px, py, 0.0), m["forged_steel"], bevel=0.002)
        for rz_b in (-0.28, 0.28):
            b.add_hex_bolt(f"RungBolt_{ri}_{int(rz_b*100)}", 0.009, 0.014, g2b(px, py + 0.020, rz_b), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_cyl(f"PipeClampCollar_{ri}", 0.044, 0.08, g2b(px, py + 0.09, 0.14), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
        b.add_cyl(f"CableTieCollar_{ri}", 0.052, 0.024, g2b(px, py - 0.08, -0.08), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
        if ri < 12:
            t_mid = (ri + 0.5) / 12.0
            mx = -2.80 + t_mid * 5.60
            my = -1.10 - math.sin(t_mid * math.pi) * 0.42
            b.add_box(f"DiagBrace_{ri}", (0.48, 0.022, 0.022), g2b(mx, my, 0.0), m["cast_iron"], rot=rot_g2b(0.0, 48.0 if ri % 2 == 0 else -48.0, 0.0), bevel=0.001)

    for ci, (cz, sag_extra, rad) in enumerate(((-0.20, 0.22, 0.042), (-0.08, 0.34, 0.034), (0.04, 0.44, 0.046), (0.18, 0.28, 0.032))):
        cpts = []
        for si in range(span_segs + 1):
            t = si / float(span_segs)
            px = -3.00 + t * 6.00
            py = -1.08 - math.sin(t * math.pi) * (0.42 + sag_extra)
            cpts.append(g2b(px, py, cz))
        b.add_swept_tube(f"DrapedCableBundle_{ci}", cpts, rad, m["copper_bus"] if ci == 1 else m["cable_jacket"], sides=10)

    for pz, pmat in ((-0.16, m["enamel_olive"]), (0.16, m["copper_bus"])):
        p_pts = []
        for si in range(span_segs + 1):
            t = si / float(span_segs)
            px = -2.90 + t * 5.80
            py = -0.96 - math.sin(t * math.pi) * 0.28
            p_pts.append(g2b(px, py, pz))
        b.add_swept_tube(f"OverheadPipe_{int(pz*100)}", p_pts, 0.056, pmat, sides=16)
        for f_x in (-1.90, 0.0, 1.90):
            ft = (f_x + 2.90) / 5.80
            fy = -0.96 - math.sin(ft * math.pi) * 0.28
            b.add_cyl(f"PipeFlange_{int(pz*100)}_{int(f_x*100)}", 0.082, 0.028, g2b(f_x, fy, pz), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)

    for k_i in range(4):
        kx = -1.80 + k_i * 1.20
        b.add_cyl(f"CenterJunctionBox_{k_i}", 0.09, 0.16, g2b(kx, -1.42, 0.0), m["alarm_red"] if k_i == 1 else m["cast_iron"], verts=16)
        b.add_cyl(f"JunctionBeacon_{k_i}", 0.024, 0.040, g2b(kx, -1.52, 0.0), m["led_amber"] if k_i % 2 == 0 else m["led_green"], verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_cable_nest_arch.glb"), "CableArch", cube_size=0.60)


# ==============================================================================
# 5. komrad_cryo_chiller_unit.glb
#    Heavy Twin-Vessel Freon Cryo-Chiller Skid (2.20W x 2.86H x 1.28D)
# ==============================================================================
def build_cryo_chiller_unit():
    b = CADBuilder("KomradCryoChillerUnit")
    m = server_mats(b)

    b.add_box("SkidBase", (2.20, 0.20, 1.28), g2b(0.0, 0.10, 0.0), m["cast_iron"], bevel=0.004)
    for sx in (-0.98, -0.32, 0.32, 0.98):
        for sz in (-0.54, 0.54):
            b.add_hex_bolt(f"SkidBolt_{int(sx*100)}_{int(sz*100)}", 0.022, 0.036, g2b(sx, 0.215, sz), m["brass"], rot=(0.0, 0.0, 0.0))

    for vx in (-0.58, 0.58):
        b.add_turned_lathe(
            f"CryoVesselBody_{int(vx*100)}",
            [(0.0, 0.20), (0.39, 0.20), (0.41, 0.28), (0.41, 2.15), (0.38, 2.34), (0.28, 2.48), (0.14, 2.55), (0.0, 2.57)],
            g2b(vx, 0.0, 0.0),
            m["enamel_olive"],
            segs=32,
        )
        for ry in (0.44, 1.28, 2.12):
            b.add_cyl(f"VesselCollar_{int(vx*100)}_{int(ry*100)}", 0.435, 0.085, g2b(vx, ry, 0.0), m["forged_steel"], verts=28)
            for bi in range(8):
                ba = 2.0 * math.pi * bi / 8.0
                b.add_hex_bolt(
                    f"CollarBolt_{int(vx*100)}_{int(ry*100)}_{bi}",
                    0.012,
                    0.020,
                    g2b(vx + math.cos(ba) * 0.442, ry, math.sin(ba) * 0.442),
                    m["brass"],
                    rot=(0.0, -ba + math.pi * 0.5, 0.0),
                )
        b.add_cyl(f"TopHeaderNeck_{int(vx*100)}", 0.11, 0.28, g2b(vx, 2.68, 0.0), m["brass"], verts=20)
        b.add_handwheel(f"CryoValve_{int(vx*100)}", (vx, 1.44, 0.48), 0.15, 5, m["alarm_red"], m["brass"], rot_euler=(math.pi * 0.5, 0.0, 0.0))
        b.add_cyl(f"CryoGaugePod_{int(vx*100)}", 0.080, 0.056, g2b(vx, 1.88, 0.44), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
        b.add_cyl(f"CryoGaugeFace_{int(vx*100)}", 0.064, 0.012, g2b(vx, 1.88, 0.470), m["ceramic_white"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)

    b.add_box("CondenserFrame", (0.56, 1.80, 0.88), g2b(0.0, 1.14, 0.0), m["cast_iron"], bevel=0.003)
    for fi in range(14):
        fy = 0.44 + fi * 0.105
        b.add_box(f"CopperFin_{fi}", (0.48, 0.016, 0.78), g2b(0.0, fy, 0.0), m["copper_bus"], bevel=0.001)
    b.add_swept_tube("CryoBridgePipe", [g2b(-0.58, 2.74, 0.0), g2b(-0.30, 2.86, 0.0), g2b(0.30, 2.86, 0.0), g2b(0.58, 2.74, 0.0)], 0.072, m["forged_steel"], sides=18)
    b.add_cyl("CryoCenterRiser", 0.095, 0.24, g2b(0.0, 2.88, 0.0), m["brass"], verts=20)
    b.add_cyl("CryoStatusLamp", 0.036, 0.055, g2b(0.0, 2.18, 0.46), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_cryo_chiller_unit.glb"), "CryoChiller", cube_size=0.55)


# ==============================================================================
# 6. komrad_suspended_monitor_rig.glb
#    Ceiling-Hung 3-Screen CRT Gimbal Rig (Y=0..-2.35m from ceiling mount)
# ==============================================================================
def build_suspended_monitor_rig():
    b = CADBuilder("KomradSuspendedMonitorRig")
    m = server_mats(b)

    b.add_cyl("CeilFlange", 0.34, 0.08, g2b(0.0, -0.04, 0.0), m["cast_iron"], verts=24)
    for bi in range(8):
        ba = 2.0 * math.pi * bi / 8.0
        b.add_hex_bolt(f"CeilFlangeBolt_{bi}", 0.015, 0.026, g2b(math.cos(ba) * 0.27, -0.09, math.sin(ba) * 0.27), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_cyl("UpperBoomMast", 0.082, 1.72, g2b(0.0, -0.90, 0.0), m["forged_steel"], verts=20)
    b.add_torus("GimbalRing", 0.46, 0.034, g2b(0.0, -1.78, 0.0), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=12)

    for ci in range(4):
        ca = 2.0 * math.pi * ci / 4.0 + 0.35
        b.add_swept_tube(
            f"DropCable_{ci}",
            [g2b(math.cos(ca) * 0.14, -0.08, math.sin(ca) * 0.14), g2b(math.cos(ca) * 0.22, -0.88, math.sin(ca) * 0.22), g2b(math.cos(ca) * 0.16, -1.78, math.sin(ca) * 0.16)],
            0.022,
            m["cable_jacket"],
            sides=8,
        )

    arm_specs = [
        ("RigCRT_L", -28.0, (-0.62, -0.40, 0.06)),
        ("RigCRT_C", 0.0, (0.0, -0.40, 0.15)),
        ("RigCRT_R", 28.0, (0.62, -0.40, 0.06)),
    ]
    for rname, yaw_d, pos in arm_specs:
        arm_piv = b.make_pivot(f"{rname}_ArmPivot", g2b(0.0, -1.78, 0.0), rot_g2b(0.0, yaw_d, 0.0))
        b.add_swept_tube(
            f"{rname}_Bracket",
            [g2b(0.0, 0.0, 0.0), g2b(pos[0] * 0.65, -0.14, pos[2] * 0.65), g2b(pos[0], pos[1] + 0.14, pos[2] - 0.16)],
            0.030,
            m["forged_steel"],
            sides=10,
            parent=arm_piv,
        )
        crt_piv = b.make_pivot(f"{rname}_CRTPivot", g2b(*pos), rot_g2b(16.0, 0.0, 0.0), parent=arm_piv)
        add_open_crt_shroud(b, rname, 0.54, 0.36, 0.32, m, crt_piv, brass_bolts=True)

    for ti in range(32):
        ang = 2.0 * math.pi * ti / 32.0
        b.add_hex_bolt(f"GimbalPin_{ti}", 0.008, 0.014, g2b(math.cos(ang) * 0.46, -1.78, math.sin(ang) * 0.46), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))
    for si in range(12):
        sy = -0.24 - si * 0.12
        b.add_torus(f"MastClampRing_{si}", 0.092, 0.010, g2b(0.0, sy, 0.0), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=18, minor_segs=6)
        b.add_cyl(f"MastClampBolt_{si}", 0.008, 0.022, g2b(0.10, sy, 0.0), m["brass"], rot=(0.0, 0.0, math.pi * 0.5), verts=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_suspended_monitor_rig.glb"), "SuspRig", cube_size=0.45)


def main():
    results = [
        build_mainframe_core_tower(),
        build_tape_drive_rack(),
        build_crt_terminal_cluster(),
        build_cable_nest_arch(),
        build_cryo_chiller_unit(),
        build_suspended_monitor_rig(),
    ]
    print("[FORGE-SERVER-CORE] Complete:", json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
