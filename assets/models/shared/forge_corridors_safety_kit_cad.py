"""Blender 5.3 Hard-Surface CAD Forge: Batch 5 Shared Corridors & Wall Safety Hardware CAD Kit (13 GLB Assemblies).

Exports THIRTEEN 85-130+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/shared/:
  1.  soviet_fire_hydrant_pk4.glb         (wall-mounted back flush Z=0, front +Z, 0.64W x 0.78H x 0.24D, PK-4 cabinet + coil + valve)
  2.  soviet_rzb04_sensor_pillar.glb      (floor-grounded Y=0..2.50, inner Geiger face -X, 16 louvers, N/S UV meter_dial + jewels)
  3.  soviet_rzb04_arch_header.glb        (3.26W span, Y=2.46..2.80, scale.x=1.0 South / 1.184 North, corner gussets + raceway)
  4.  soviet_fire_pull_station.glb        (wall-mounted back flush Z=0, front +Z, 0.44W x 0.56H, hammer on chain, guard, jewel)
  5.  soviet_interlock_cabinet_shlyuz.glb (wall-mounted back flush Z=0, front +Z, 0.68W x 0.92H x 0.21D, 3 jewels, gauges, switches)
  6.  soviet_radiation_safety_board.glb   (wall-mounted back flush Z=0, front +Z, 1.24W x 0.94H, UV-preserved safety_chart quad)
  7.  soviet_hand_truck_valve.glb         (floor-grounded Y=0.0, fits 0.62W x 1.25H x 0.66D, swept rails, wheels, FLG gate valve)
  8.  soviet_analog_wall_clock.glb        (wall-mounted back flush Z=0, front +Z, r=0.174m, chrome bezel, UV-preserved clock_dial)
  9.  soviet_wall_coiled_hose.glb         (wall-mounted back flush Z=0, saddle center Y=0.0, riser to Y=-1.42 floor flange, hose & nozzle)
  10. soviet_lsp_fluorescent_lamp.glb     (ceiling mount local space matching unit origin: J-box Y=+0.16, hood Y=0, tubes Y=-0.042, cage Y=-0.092)
  11. soviet_inspection_hatch_kit.glb     (floor-flush Y=0.0 curb + pit valve Y=-0.22 + 44-deg diamond lid + rubber mat + tools)
  12. soviet_crane_pendant.glb            (centered (0,0,0), front +Z, 0.13W x 0.56H x 0.11D, E-stop + 6 push buttons + key switch)
  13. soviet_banner_gooseneck_lamp.glb    (wall rosette Z=0, Y=0 -> arches to Z=+1.08 aimed toward North banner -Z, enamel shade + cage)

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
    """Convert Godot Euler XYZ degrees to Blender Euler XYZ radians via basis change M @ Rg @ M^-1."""
    # M maps (gx, gy, gz) -> (gx, -gz, gy)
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

    def make_pivot(self, name, bl_loc, bl_rot=(0.0, 0.0, 0.0), parent=None):
        piv = bpy.data.objects.new(name, None)
        self.col.objects.link(piv)
        piv.location = Vector(bl_loc)
        piv.rotation_euler = Euler(bl_rot, "XYZ")
        piv.parent = parent if parent else self.root
        self.pivots.append(piv)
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
        """Create a beveled box where `size` is in Godot (width_X, height_Y, depth_Z)."""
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

    def add_uv_quad_front(self, name, width, height, godot_center, mat, facing_neg_z=False, parent=None):
        """Planar UV [0..1] quad in XY_godot facing +Z Godot (-Y Blender) or -Z Godot (+Y Blender)."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.verify()
        gx, gy, gz = godot_center
        hw, hh = width * 0.5, height * 0.5
        if not facing_neg_z:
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
        else:
            v00 = bm.verts.new(Vector(g2b(gx + hw, gy - hh, gz)))
            v10 = bm.verts.new(Vector(g2b(gx - hw, gy - hh, gz)))
            v11 = bm.verts.new(Vector(g2b(gx - hw, gy + hh, gz)))
            v01 = bm.verts.new(Vector(g2b(gx + hw, gy + hh, gz)))
            f = bm.faces.new((v00, v10, v11, v01))
            f.loops[0][uv_layer].uv = (0.0, 0.0)
            f.loops[1][uv_layer].uv = (1.0, 0.0)
            f.loops[2][uv_layer].uv = (1.0, 1.0)
            f.loops[3][uv_layer].uv = (0.0, 1.0)
            if f.normal.y < 0.0:
                f.normal_flip()
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0, preserve_uv=True)

    def add_handwheel(self, prefix, godot_pos, radius, spoke_count, rim_mat, spoke_mat, rot_euler=(0.0, 0.0, 0.0), parent=None):
        """Detailed spoked valve handwheel lying in XY_bl by default (rot applies orientation)."""
        piv = self.make_pivot(f"{prefix}_WheelPivot", g2b(*godot_pos), rot_euler, parent=parent)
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

    def _collect_meshes(self, node):
        out = []
        for ch in node.children:
            if ch.type == "MESH":
                out.append(ch)
            elif ch.type == "EMPTY":
                out.extend(self._collect_meshes(ch))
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
        all_meshes = self._collect_meshes(self.root)
        by_mat = {}
        for obj in all_meshes:
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_mat.setdefault(mname, []).append(obj)
        for mname, mobjs in by_mat.items():
            self._join_objects(mobjs, f"{prefix}_{mname}", self.root)

        # Clean up empty intermediate pivots now that geometry is baked cleanly to root material slots
        for piv in list(self.pivots):
            if piv != self.root and len(piv.children) == 0:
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
        "size": size,
    }


def standard_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.09, 0.10, 0.10, 1.0), metallic=0.82, roughness=0.52),
        "forged_steel": b.make_mat("forged_steel", (0.28, 0.30, 0.31, 1.0), metallic=0.88, roughness=0.36),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.64, 0.67, 0.69, 1.0), metallic=0.94, roughness=0.22),
        "brass": b.make_mat("brass", (0.58, 0.44, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.56),
        "enamel_shade_green": b.make_mat("enamel_shade_green", (0.11, 0.20, 0.13, 1.0), metallic=0.15, roughness=0.38),
        "alarm_red": b.make_mat("alarm_red", (0.48, 0.08, 0.07, 1.0), metallic=0.15, roughness=0.46),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.62, 0.42, 0.07, 1.0), metallic=0.12, roughness=0.48),
        "bakelite": b.make_mat("bakelite", (0.06, 0.055, 0.055, 1.0), metallic=0.04, roughness=0.36),
        "rubber_black": b.make_mat("rubber_black", (0.05, 0.05, 0.055, 1.0), metallic=0.02, roughness=0.82),
        "galvanized_steel": b.make_mat("galvanized_steel", (0.40, 0.43, 0.44, 1.0), metallic=0.78, roughness=0.42),
        "canvas_hose": b.make_mat("canvas_hose", (0.48, 0.44, 0.34, 1.0), metallic=0.02, roughness=0.88),
        "canvas_strap": b.make_mat("canvas_strap", (0.34, 0.31, 0.23, 1.0), metallic=0.02, roughness=0.86),
        "porcelain_white": b.make_mat("porcelain_white", (0.76, 0.74, 0.68, 1.0), metallic=0.02, roughness=0.30),
        "concrete_grease": b.make_mat("concrete_grease", (0.08, 0.085, 0.08, 1.0), metallic=0.04, roughness=0.74),
        "glass_window": b.make_mat("glass_window", (0.70, 0.80, 0.76, 1.0), metallic=0.05, roughness=0.08, alpha=0.26),
        "jewel_green": b.make_mat("jewel_green", (0.12, 0.62, 0.28, 1.0), metallic=0.04, roughness=0.14, emission=(0.14, 0.80, 0.34, 1.0), emission_strength=1.1),
        "jewel_amber": b.make_mat("jewel_amber", (0.72, 0.48, 0.08, 1.0), metallic=0.04, roughness=0.14, emission=(1.0, 0.68, 0.04, 1.0), emission_strength=1.1),
        "jewel_red": b.make_mat("jewel_red", (0.66, 0.10, 0.08, 1.0), metallic=0.04, roughness=0.14, emission=(1.0, 0.16, 0.14, 1.0), emission_strength=1.2),
        "lamp_bulb": b.make_mat("lamp_bulb", (0.95, 0.78, 0.52, 1.0), metallic=0.0, roughness=0.25, emission=(1.0, 0.72, 0.40, 1.0), emission_strength=1.4),
        "fluorescent_tube": b.make_mat("fluorescent_tube", (0.94, 0.80, 0.58, 1.0), metallic=0.0, roughness=0.26, emission=(0.93, 0.66, 0.38, 1.0), emission_strength=1.5),
        "meter_dial": b.make_mat("meter_dial", (0.08, 0.18, 0.10, 1.0), metallic=0.0, roughness=0.65),
        "safety_chart": b.make_mat("safety_chart", (0.78, 0.74, 0.62, 1.0), metallic=0.0, roughness=0.72),
        "clock_dial": b.make_mat("clock_dial", (0.82, 0.78, 0.66, 1.0), metallic=0.0, roughness=0.50),
    }


# ==============================================================================
# 1. soviet_fire_hydrant_pk4.glb
#    Back flush Z=0.0, front +Z, 0.64W x 0.78H x 0.24D
# ==============================================================================
def build_fire_hydrant_pk4():
    b = CADBuilder("SovietFireHydrantPK4")
    m = standard_mats(b)
    cw, ch, cd = 0.64, 0.78, 0.22

    # Bolted cast-iron wall mounting backplate & 8 corner/perimeter hex lag bolts
    b.add_box("BackPlate", (cw + 0.04, ch + 0.04, 0.018), g2b(0.0, 0.0, 0.009), m["cast_iron"], bevel=0.002)
    for bx in (-cw * 0.48, 0.0, cw * 0.48):
        for by in (-ch * 0.48, ch * 0.48):
            b.add_hex_bolt(f"WallBolt_{int(bx*100)}_{int(by*100)}", 0.010, 0.014, g2b(bx, by, 0.020), m["brass"])
    for by in (-0.18, 0.18):
        for bx in (-cw * 0.48, cw * 0.48):
            b.add_hex_bolt(f"WallSideBolt_{int(bx*100)}_{int(by*100)}", 0.010, 0.014, g2b(bx, by, 0.020), m["brass"])

    # Sheet-steel crimson cabinet shell (hollow open front) + rear interior panel + vertical stiffener ribs
    b.add_box("InteriorBack", (cw - 0.04, ch - 0.04, 0.012), g2b(0.0, 0.0, 0.024), m["cast_iron"], bevel=0.001)
    b.add_box("ShellTop", (cw, 0.036, cd), g2b(0.0, ch * 0.5 - 0.018, cd * 0.5 + 0.012), m["alarm_red"])
    b.add_box("ShellBot", (cw, 0.036, cd), g2b(0.0, -ch * 0.5 + 0.018, cd * 0.5 + 0.012), m["alarm_red"])
    b.add_box("ShellLeft", (0.036, ch - 0.072, cd), g2b(-cw * 0.5 + 0.018, 0.0, cd * 0.5 + 0.012), m["alarm_red"])
    b.add_box("ShellRight", (0.036, ch - 0.072, cd), g2b(cw * 0.5 - 0.018, 0.0, cd * 0.5 + 0.012), m["alarm_red"])
    # Side cooling/drainage louver slats
    for sx in (-1.0, 1.0):
        for li in range(6):
            ly = -0.22 + li * 0.045
            b.add_box(f"SideLouver_{int(sx)}_{li}", (0.008, 0.014, 0.10), g2b(sx * (cw * 0.5 + 0.002), ly, 0.12), m["cast_iron"], rot=rot_g2b(20.0, 0.0, 0.0), bevel=0.0005)
        for bi in range(4):
            b.add_hex_bolt(f"CornerRivet_{int(sx)}_{bi}", 0.006, 0.008, g2b(sx * 0.29, -0.34 + bi * 0.225, cd + 0.005), m["forged_steel"])

    # Interior coiled canvas fire hose on pivot cradle (left/lower interior)
    hose_z = 0.115
    for tr in range(5):
        r_m = 0.088 + tr * 0.016
        b.add_torus(f"CanvasHoseTurn_{tr}", r_m, 0.012, g2b(-0.075, -0.04, hose_z + (tr % 2) * 0.008), m["canvas_hose"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=10)
    b.add_cyl("HoseReelHub", 0.042, 0.08, g2b(-0.075, -0.04, hose_z), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_box("HoseSwingArm", (0.14, 0.022, 0.018), g2b(-0.20, -0.04, 0.08), m["cast_iron"])
    b.add_cyl("HosePivotPin", 0.010, 0.06, g2b(-0.26, -0.04, 0.08), m["brass"], verts=14)
    # Interior brass coupling nozzle connected to valve
    b.add_cyl("BrassNozzleGrip", 0.020, 0.09, g2b(0.06, -0.06, 0.12), m["brass"], rot=(math.pi * 0.5, 0.25, 0.0), verts=16)
    b.add_cone("BrassNozzleTip", 0.010, 0.020, 0.075, g2b(0.09, -0.11, 0.14), m["brass"], rot=(0.45, 0.0, 0.35), verts=16)

    # Interior brass angle hydrant valve + riser stub + 5-spoke crimson handwheel (upper right interior)
    b.add_cyl("ValveRiserPipe", 0.024, 0.30, g2b(0.15, -0.14, 0.095), m["alarm_red"], verts=18)
    b.add_cyl("ValveBrassBody", 0.032, 0.11, g2b(0.15, 0.07, 0.11), m["brass"], verts=18)
    b.add_cyl("ValveOutletNut", 0.034, 0.045, g2b(0.10, 0.05, 0.11), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=8)
    b.add_cyl("ValveStem", 0.011, 0.065, g2b(0.15, 0.07, 0.145), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_handwheel("PK4Valve", (0.15, 0.07, 0.172), 0.068, 5, m["alarm_red"], m["forged_steel"], rot_euler=(math.pi * 0.5, 0.0, 0.0))

    # Hollow 4-bar hinged crimson steel door sash (Z = 0.228..0.246) + clean flush PK-4 plaque pad on bottom rail!
    dz = 0.232
    b.add_box("DoorTopBar", (0.60, 0.15, 0.022), g2b(0.0, 0.295, dz), m["alarm_red"])
    b.add_box("DoorBotBar", (0.60, 0.21, 0.022), g2b(0.0, -0.265, dz), m["alarm_red"])
    b.add_box("DoorLeftBar", (0.14, 0.40, 0.022), g2b(-0.23, 0.02, dz), m["alarm_red"])
    b.add_box("DoorRightBar", (0.14, 0.40, 0.022), g2b(0.23, 0.02, dz), m["alarm_red"])
    # Glass retainer molding strips around window (4 thin forged-steel strips + 8 bezel screws)
    b.add_box("SashTrimT", (0.34, 0.018, 0.012), g2b(0.0, 0.218, dz + 0.010), m["cast_iron"], bevel=0.0008)
    b.add_box("SashTrimB", (0.34, 0.018, 0.012), g2b(0.0, -0.158, dz + 0.010), m["cast_iron"], bevel=0.0008)
    b.add_box("SashTrimL", (0.018, 0.36, 0.012), g2b(-0.160, 0.03, dz + 0.010), m["cast_iron"], bevel=0.0008)
    b.add_box("SashTrimR", (0.018, 0.36, 0.012), g2b(0.160, 0.03, dz + 0.010), m["cast_iron"], bevel=0.0008)
    for sx in (-0.15, 0.15):
        for sy in (-0.15, 0.21):
            b.add_hex_bolt(f"SashScrew_{int(sx*100)}_{int(sy*100)}", 0.0045, 0.006, g2b(sx, sy, dz + 0.015), m["brass"])
    b.add_box("DoorGlassWindow", (0.305, 0.36, 0.008), g2b(0.0, 0.03, dz - 0.003), m["glass_window"], bevel=0.0)

    # Heavy left barrel hinges (3x w/ hinge pins + strap leaves) & right brass latch + lead tamper seal
    for hy in (-0.25, 0.0, 0.25):
        b.add_cyl(f"HingePin_{int(hy*100)}", 0.011, 0.068, g2b(-0.305, hy, dz), m["cast_iron"], rot=(0.0, 0.0, 0.0), verts=14)
        b.add_cyl(f"HingeKnuckleTop_{int(hy*100)}", 0.007, 0.082, g2b(-0.305, hy, dz), m["brass"], rot=(0.0, 0.0, 0.0), verts=10)
        b.add_box(f"HingeLeaf_{int(hy*100)}", (0.055, 0.044, 0.008), g2b(-0.275, hy, dz + 0.008), m["cast_iron"], bevel=0.0008)
        for rx in (-0.29, -0.26):
            b.add_hex_bolt(f"HingeBolt_{int(hy*100)}_{int(rx*100)}", 0.0045, 0.006, g2b(rx, hy, dz + 0.012), m["forged_steel"])

    b.add_box("LatchEscutcheon", (0.056, 0.105, 0.014), g2b(0.255, 0.0, dz + 0.010), m["cast_iron"])
    b.add_cyl("LatchStem", 0.012, 0.028, g2b(0.255, 0.0, dz + 0.022), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("LatchKnob", 0.020, 0.018, g2b(0.255, 0.0, dz + 0.036), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    b.add_box("LatchThumbBar", (0.052, 0.014, 0.012), g2b(0.240, 0.0, dz + 0.038), m["brass"], rot=rot_g2b(0.0, 0.0, 12.0))
    b.add_box("SealWireLoop", (0.012, 0.036, 0.010), g2b(0.255, -0.045, dz + 0.018), m["forged_steel"])
    b.add_cyl("LeadTamperSeal", 0.010, 0.010, g2b(0.255, -0.068, dz + 0.022), m["galvanized_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_fire_hydrant_pk4.glb"), "PK4", cube_size=0.45)


# ==============================================================================
# 2. soviet_rzb04_sensor_pillar.glb
#    Floor-grounded Y=0..2.50, inner Geiger face -X, symmetric +Z/-Z dials & jewels
# ==============================================================================
def build_rzb04_sensor_pillar():
    b = CADBuilder("SovietRZB04SensorPillar")
    m = standard_mats(b)

    # Heavy bolted cast-iron floor plinth + anchor bolt hex heads + rubber base gasket
    b.add_box("RubberFloorGasket", (0.48, 0.014, 0.60), g2b(0.0, 0.007, 0.0), m["rubber_black"])
    b.add_box("BasePlinthLower", (0.46, 0.056, 0.58), g2b(0.0, 0.042, 0.0), m["cast_iron"], bevel=0.003)
    b.add_box("BasePlinthUpper", (0.40, 0.042, 0.50), g2b(0.0, 0.088, 0.0), m["forged_steel"], bevel=0.0025)
    for ax in (-0.20, 0.20):
        for az in (-0.25, 0.25):
            b.add_cyl(f"Washer_{int(ax*100)}_{int(az*100)}", 0.018, 0.006, g2b(ax, 0.072, az), m["forged_steel"], verts=16)
            b.add_hex_bolt(f"AnchorBolt_{int(ax*100)}_{int(az*100)}", 0.012, 0.020, g2b(ax, 0.082, az), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main olive steel column + corner vertical bumper angles + top/bottom hazard bands
    b.add_box("MainColumnCore", (0.34, 2.34, 0.44), g2b(0.0, 1.27, 0.0), m["enamel_olive"], bevel=0.003)
    for cx in (-0.165, 0.165):
        for cz in (-0.215, 0.215):
            b.add_box(f"CornerAngle_{int(cx*100)}_{int(cz*100)}", (0.040, 2.34, 0.040), g2b(cx, 1.27, cz), m["cast_iron"], bevel=0.002)
    b.add_box("LowerHazardBand", (0.365, 0.065, 0.465), g2b(0.0, 0.24, 0.0), m["hazard_yellow"], bevel=0.0015)
    b.add_box("UpperCapCollar", (0.38, 0.085, 0.48), g2b(0.0, 2.455, 0.0), m["cast_iron"], bevel=0.0025)
    # Outer (+X) service hatch door + hinges + quarter-turn locks
    b.add_box("ServiceDoor", (0.018, 1.12, 0.30), g2b(0.175, 0.96, 0.0), m["forged_steel"])
    for sy in (0.58, 1.34):
        b.add_cyl(f"ServiceHinge_{int(sy*100)}", 0.009, 0.055, g2b(0.184, sy, -0.14), m["cast_iron"], verts=12)
        b.add_hex_bolt(f"ServiceLock_{int(sy*100)}", 0.010, 0.012, g2b(0.186, sy, 0.12), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Inner (-X) Geiger-Muller detector bay: 4-bar steel frame, dark Bakelite cavity, 16 angled louvers, hand probe cradle
    b.add_box("SensorBayCavity", (0.022, 1.38, 0.24), g2b(-0.168, 1.18, 0.0), m["bakelite"])
    b.add_box("SensorBayFrameT", (0.042, 0.05, 0.30), g2b(-0.182, 1.90, 0.0), m["cast_iron"])
    b.add_box("SensorBayFrameB", (0.042, 0.05, 0.30), g2b(-0.182, 0.46, 0.0), m["cast_iron"])
    b.add_box("SensorBayFrameN", (0.042, 1.44, 0.045), g2b(-0.182, 1.18, -0.128), m["cast_iron"])
    b.add_box("SensorBayFrameS", (0.042, 1.44, 0.045), g2b(-0.182, 1.18, 0.128), m["cast_iron"])
    for li in range(16):
        ly = 0.54 + li * 0.082
        b.add_box(f"GeigerLouver_{li}", (0.016, 0.022, 0.22), g2b(-0.190, ly, 0.0), m["galvanized_steel"], rot=rot_g2b(0.0, 0.0, -20.0), bevel=0.0006)
    # 6 perimeter hex bolts on sensor bay frame
    for bsy in (0.62, 1.18, 1.74):
        for bsz in (-0.128, 0.128):
            b.add_hex_bolt(f"SensorBolt_{int(bsy*100)}_{int(bsz*100)}", 0.006, 0.010, g2b(-0.205, bsy, bsz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    # Inner steel grab rail / palm detector pad on lower bay
    b.add_cyl("PalmGuardRail", 0.011, 0.28, g2b(-0.22, 0.96, 0.0), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    for pz in (-0.12, 0.12):
        b.add_cyl(f"PalmStandoff_{int(pz*100)}", 0.010, 0.045, g2b(-0.198, 0.96, pz), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    # Symmetric North (-Z) and South (+Z) Micro-Roentgen Meter Bays + Dual Brass-Collared Status Jewels
    for z_sign in (-1.0, 1.0):
        ft = "S" if z_sign > 0.0 else "N"
        z_face = z_sign * 0.222
        b.add_box(f"DialBackPlate_{ft}", (0.24, 0.19, 0.016), g2b(0.0, 1.62, z_face + z_sign * 0.008), m["cast_iron"])
        # Hollow 4-bar chrome bezel framing UV-preserved meter_dial quad!
        b.add_box(f"DialBezelT_{ft}", (0.20, 0.018, 0.020), g2b(0.0, 1.685, z_face + z_sign * 0.020), m["chrome_bezel"], bevel=0.0008)
        b.add_box(f"DialBezelB_{ft}", (0.20, 0.018, 0.020), g2b(0.0, 1.555, z_face + z_sign * 0.020), m["chrome_bezel"], bevel=0.0008)
        b.add_box(f"DialBezelL_{ft}", (0.018, 0.112, 0.020), g2b(-0.091, 1.62, z_face + z_sign * 0.020), m["chrome_bezel"], bevel=0.0008)
        b.add_box(f"DialBezelR_{ft}", (0.018, 0.112, 0.020), g2b(0.091, 1.62, z_face + z_sign * 0.020), m["chrome_bezel"], bevel=0.0008)
        for bx in (-0.105, 0.105):
            for by in (1.54, 1.70):
                b.add_hex_bolt(f"DialBolt_{ft}_{int(bx*100)}_{int(by*100)}", 0.005, 0.008, g2b(bx, by, z_face + z_sign * 0.019), m["brass"])
        b.add_uv_quad_front(f"MeterDialQuad_{ft}", 0.164, 0.112, (0.0, 1.62, z_face + z_sign * 0.021), m["meter_dial"], facing_neg_z=(z_sign < 0.0))
        b.add_box(f"DialGlass_{ft}", (0.164, 0.112, 0.004), g2b(0.0, 1.62, z_face + z_sign * 0.028), m["glass_window"], bevel=0.0)

        # Dual brass-collared pilot jewels above dial (Green & Amber)
        for jx, jmat, jname in ((-0.052, m["jewel_green"], "Green"), (0.052, m["jewel_amber"], "Amber")):
            b.add_cyl(f"JewelCollar_{ft}_{jname}", 0.024, 0.018, g2b(jx, 1.82, z_face + z_sign * 0.009), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
            b.add_sphere(f"JewelDome_{ft}_{jname}", 0.017, g2b(jx, 1.82, z_face + z_sign * 0.020), jmat, segs=16, rings=10)
        # Rotary calibration pot knob below dial
        b.add_cyl(f"CalibKnob_{ft}", 0.016, 0.018, g2b(0.0, 1.47, z_face + z_sign * 0.010), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_rzb04_sensor_pillar.glb"), "RZB04Pillar", cube_size=0.45)


# ==============================================================================
# 3. soviet_rzb04_arch_header.glb
#    Span 3.26W (X=-1.63..+1.63), Y=2.46..2.80, scale.x=1.184 for North Hallway
# ==============================================================================
def build_rzb04_arch_header():
    b = CADBuilder("SovietRZB04ArchHeader")
    m = standard_mats(b)
    w, h, d = 3.26, 0.34, 0.48
    cy = 2.63

    # Main structural canopy box + beveled cast-iron top cornice & lower hazard lip
    b.add_box("HeaderMainBody", (w, h, d), g2b(0.0, cy, 0.0), m["enamel_olive"], bevel=0.004)
    b.add_box("HeaderTopCap", (w + 0.06, 0.044, d + 0.06), g2b(0.0, cy + h * 0.5 + 0.016, 0.0), m["cast_iron"], bevel=0.0025)
    b.add_box("HeaderLowerTrim", (w + 0.04, 0.056, d + 0.03), g2b(0.0, cy - h * 0.5 - 0.012, 0.0), m["hazard_yellow"], bevel=0.002)

    # Bolted structural end-gusset brackets & perimeter stiffener ribs (skip center plaque zone |X|<0.88!)
    for sx in (-1.0, 1.0):
        ex = sx * (w * 0.5 - 0.05)
        b.add_box(f"EndFlangePlate_{int(sx)}", (0.08, h + 0.06, d + 0.04), g2b(ex, cy, 0.0), m["cast_iron"], bevel=0.002)
        for gz in (-0.22, 0.22):
            for gy in (cy - 0.12, cy + 0.12):
                b.add_hex_bolt(f"EndBolt_{int(sx)}_{int(gz*100)}_{int(gy*100)}", 0.009, 0.016, g2b(ex, gy, gz + (0.025 if gz > 0 else -0.025)), m["brass"])
        # Inner downward gusset bracket bracing pillar-to-arch joint
        b.add_box(f"KneeGusset_{int(sx)}", (0.14, 0.14, 0.32), g2b(sx * 1.24, 2.41, 0.0), m["cast_iron"], bevel=0.002)
        for rx in (sx * 1.02, sx * 1.22, sx * 1.42):
            b.add_box(f"OuterRib_{int(rx*100)}", (0.028, h - 0.02, d + 0.02), g2b(rx, cy, 0.0), m["forged_steel"], bevel=0.001)
            for z_face in (-1.0, 1.0):
                b.add_hex_bolt(f"RibBoltT_{int(rx*100)}_{int(z_face)}", 0.007, 0.012, g2b(rx, cy + 0.12, z_face * (d * 0.5 + 0.012)), m["forged_steel"])
                b.add_hex_bolt(f"RibBoltB_{int(rx*100)}_{int(z_face)}", 0.007, 0.012, g2b(rx, cy - 0.12, z_face * (d * 0.5 + 0.012)), m["forged_steel"])

    # Overhead armored cable raceway trough + twin conduit junction boxes + ceiling riser clamps
    b.add_box("TopCableRaceway", (2.68, 0.055, 0.14), g2b(0.0, 2.845, 0.0), m["galvanized_steel"], bevel=0.002)
    for jx in (-1.44, 0.0, 1.44):
        b.add_box(f"RoofJBox_{int(jx*100)}", (0.20, 0.10, 0.22), g2b(jx, 2.87, 0.0), m["cast_iron"], bevel=0.002)
        for cx in (-0.07, 0.07):
            for cz in (-0.08, 0.08):
                b.add_hex_bolt(f"JBoxBolt_{int(jx*100)}_{int(cx*100)}_{int(cz*100)}", 0.006, 0.010, g2b(jx + cx, 2.922, cz), m["brass"], rot=(0.0, 0.0, 0.0))
    for rx in (-1.44, 1.44):
        b.add_cyl(f"CeilingRiserPipe_{int(rx*100)}", 0.022, 0.85, g2b(rx, 3.30, 0.0), m["forged_steel"], verts=16)
        b.add_cyl(f"RiserGland_{int(rx*100)}", 0.034, 0.045, g2b(rx, 2.93, 0.0), m["brass"], verts=16)
    for scx in (-0.90, -0.45, 0.45, 0.90):
        b.add_box(f"RacewayStrap_{int(scx*100)}", (0.045, 0.068, 0.165), g2b(scx, 2.85, 0.0), m["cast_iron"])
        b.add_hex_bolt(f"StrapBolt_{int(scx*100)}", 0.006, 0.010, g2b(scx, 2.888, 0.0), m["forged_steel"], rot=(0.0, 0.0, 0.0))

    # Flush N/S center steel plaque backing rails + louvered end vents (keeps |X|<0.88 clear for DosimetryHeaderPlaque_S/N)
    for z_face in (-1.0, 1.0):
        for px in (-0.86, 0.86):
            b.add_box(f"PlaqueBracket_{int(z_face)}_{int(px*100)}", (0.032, 0.26, 0.018), g2b(px, cy, z_face * (d * 0.5 + 0.006)), m["cast_iron"])
    for sx in (-1.0, 1.0):
        for vi in range(5):
            vy = cy - 0.09 + vi * 0.045
            b.add_box(f"EndVentLouver_{int(sx)}_{vi}", (0.016, 0.014, 0.24), g2b(sx * (w * 0.5 + 0.012), vy, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, sx * 22.0), bevel=0.0006)
        for bi in range(4):
            bz = -0.15 + bi * 0.10
            b.add_hex_bolt(f"TopCapCornerBolt_{int(sx)}_{bi}", 0.007, 0.010, g2b(sx * 1.56, cy + h * 0.5 + 0.040, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_rzb04_arch_header.glb"), "RZB04Arch", cube_size=0.55)


# ==============================================================================
# 4. soviet_fire_pull_station.glb
#    Wall-mounted back flush Z=0.0, front +Z, 0.44W x 0.56H x 0.16D
# ==============================================================================
def build_fire_pull_station():
    b = CADBuilder("SovietFirePullStation")
    m = standard_mats(b)

    # Ribbed cast-iron backboard + top/bottom hazard strips + 4 mounting lugs w/ brass lag bolts
    b.add_box("BackboardPlate", (0.44, 0.56, 0.022), g2b(0.0, 0.0, 0.011), m["cast_iron"], bevel=0.002)
    b.add_box("HazardBarTop", (0.44, 0.044, 0.026), g2b(0.0, 0.258, 0.013), m["hazard_yellow"], bevel=0.0015)
    b.add_box("HazardBarBot", (0.44, 0.044, 0.026), g2b(0.0, -0.258, 0.013), m["hazard_yellow"], bevel=0.0015)
    for bx in (-0.19, 0.19):
        for by in (-0.258, 0.258):
            b.add_cyl(f"MountWasher_{int(bx*100)}_{int(by*100)}", 0.015, 0.006, g2b(bx, by, 0.028), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
            b.add_hex_bolt(f"MountBolt_{int(bx*100)}_{int(by*100)}", 0.009, 0.012, g2b(bx, by, 0.034), m["brass"])
    for rx in (-0.195, -0.155, 0.155, 0.195):
        b.add_box(f"BackRib_{int(rx*1000)}", (0.014, 0.44, 0.008), g2b(rx, 0.0, 0.025), m["forged_steel"], bevel=0.0005)
    for ry in (-0.20, -0.10, 0.0, 0.10, 0.20):
        for rx in (-0.175, 0.175):
            b.add_hex_bolt(f"BackRivet_{int(rx*1000)}_{int(ry*100)}", 0.0055, 0.007, g2b(rx, ry, 0.026), m["forged_steel"])
    for hx in (-0.12, -0.04, 0.04, 0.12):
        b.add_hex_bolt(f"HazardBoltT_{int(hx*100)}", 0.0045, 0.007, g2b(hx, 0.258, 0.027), m["cast_iron"])
        b.add_hex_bolt(f"HazardBoltB_{int(hx*100)}", 0.0045, 0.007, g2b(hx, -0.258, 0.027), m["cast_iron"])

    # Crimson cast-aluminum alarm pull-box enclosure + beveled hinged front frame + top/bot glands
    b.add_box("PullHousingBody", (0.20, 0.25, 0.088), g2b(0.0, 0.0, 0.066), m["alarm_red"], bevel=0.003)
    b.add_box("PullFaceFrameT", (0.19, 0.045, 0.024), g2b(0.0, 0.098, 0.114), m["alarm_red"], bevel=0.002)
    b.add_box("PullFaceFrameB", (0.19, 0.045, 0.024), g2b(0.0, -0.098, 0.114), m["alarm_red"], bevel=0.002)
    b.add_box("PullFaceFrameL", (0.040, 0.15, 0.024), g2b(-0.075, 0.0, 0.114), m["alarm_red"], bevel=0.002)
    b.add_box("PullFaceFrameR", (0.040, 0.15, 0.024), g2b(0.075, 0.0, 0.114), m["alarm_red"], bevel=0.002)
    for fx in (-0.075, 0.075):
        for fy in (-0.098, 0.098):
            b.add_hex_bolt(f"FaceBolt_{int(fx*100)}_{int(fy*100)}", 0.005, 0.008, g2b(fx, fy, 0.128), m["brass"])
    for hy in (-0.07, 0.07):
        b.add_cyl(f"DoorHinge_{int(hy*100)}", 0.008, 0.036, g2b(-0.102, hy, 0.108), m["cast_iron"], verts=12)
        b.add_cyl(f"HingePin_{int(hy*100)}", 0.0045, 0.044, g2b(-0.102, hy, 0.108), m["brass"], verts=10)
    b.add_cyl("LatchBarrel", 0.009, 0.020, g2b(0.098, 0.0, 0.112), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    b.add_cyl("LeadSeal", 0.008, 0.008, g2b(0.102, -0.035, 0.112), m["galvanized_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    b.add_cyl("TopConduitGland", 0.020, 0.032, g2b(0.0, 0.140, 0.066), m["brass"], verts=14)
    b.add_cyl("BotDrainPlug", 0.014, 0.020, g2b(0.0, -0.135, 0.066), m["forged_steel"], verts=12)

    # Recessed Bakelite pocket + red mushroom push button + bolted glass window
    b.add_box("BakelitePocket", (0.115, 0.152, 0.012), g2b(0.0, 0.0, 0.108), m["bakelite"], bevel=0.001)
    b.add_cyl("ButtonCollar", 0.032, 0.014, g2b(0.0, 0.0, 0.116), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_cyl("PushButtonCore", 0.024, 0.018, g2b(0.0, 0.0, 0.123), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_box("BreakGlassPane", (0.112, 0.148, 0.006), g2b(0.0, 0.0, 0.125), m["glass_window"], bevel=0.0)

    # Top brass-collared crimson jewel beacon above box w/ protective wire cage hoops
    b.add_cyl("JewelStandCollar", 0.024, 0.022, g2b(0.0, 0.172, 0.032), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_sphere("AlarmBeaconDome", 0.019, g2b(0.0, 0.172, 0.044), m["jewel_red"], segs=18, rings=12)
    b.add_torus("BeaconCageRing", 0.026, 0.003, g2b(0.0, 0.172, 0.044), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=18, minor_segs=6)
    for bi in range(4):
        ba = math.radians(45.0 + bi * 90.0)
        b.add_hex_bolt(f"CollarScrew_{bi}", 0.0035, 0.006, g2b(math.cos(ba) * 0.020, 0.172 + math.sin(ba) * 0.020, 0.043), m["forged_steel"])

    # Protective buzzer louvres on top cheeks
    for sx in (-1.0, 1.0):
        for vi in range(4):
            b.add_box(f"BuzzerSlit_{int(sx)}_{vi}", (0.045, 0.008, 0.008), g2b(sx * 0.095, 0.165 + vi * 0.018, 0.025), m["cast_iron"])

    # Heavy forged steel U-shaped bump guard bar framing pull box
    guard_pts = [
        g2b(-0.155, -0.155, 0.024),
        g2b(-0.155, -0.155, 0.145),
        g2b(-0.135, -0.155, 0.165),
        g2b(0.135, -0.155, 0.165),
        g2b(0.155, -0.155, 0.145),
        g2b(0.155, -0.155, 0.024),
    ]
    b.add_swept_tube("GuardBarTube", guard_pts, 0.012, m["forged_steel"], sides=14)
    for gx in (-0.155, 0.155):
        b.add_cyl(f"GuardFootFlange_{int(gx*1000)}", 0.024, 0.012, g2b(gx, -0.155, 0.026), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        for bx in (-0.014, 0.014):
            b.add_hex_bolt(f"GuardBolt_{int(gx*1000)}_{int(bx*1000)}", 0.004, 0.008, g2b(gx + bx, -0.155, 0.032), m["brass"])

    # Hanging brass break-glass hammer + steel link chain on right cheek
    b.add_cyl("HammerClip", 0.010, 0.018, g2b(0.142, 0.06, 0.032), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    for ci in range(7):
        b.add_torus(f"ChainLink_{ci}", 0.007, 0.0022, g2b(0.138, 0.046 - ci * 0.012, 0.042 + (ci % 2) * 0.003), m["forged_steel"], rot=(0.0, math.pi * 0.5 if ci % 2 else 0.0, 0.0), major_segs=14, minor_segs=6)
    b.add_cyl("HammerShaft", 0.0065, 0.125, g2b(0.138, -0.055, 0.048), m["forged_steel"], rot=(0.0, 0.0, 0.08), verts=12)
    b.add_cyl("HammerHead", 0.012, 0.052, g2b(0.142, -0.115, 0.048), m["brass"], rot=(0.0, math.pi * 0.5, 0.08), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_fire_pull_station.glb"), "FirePull", cube_size=0.40)


# ==============================================================================
# 5. soviet_interlock_cabinet_shlyuz.glb
#    Wall-mounted back flush Z=0.0, front +Z, 0.68W x 0.92H x 0.21D
# ==============================================================================
def build_interlock_cabinet_shlyuz():
    b = CADBuilder("SovietInterlockCabinetShlyuz")
    m = standard_mats(b)
    cw, ch, cd = 0.68, 0.92, 0.18

    # Wall mounting flange + 6 hex bolts + armored olive steel cabinet enclosure
    b.add_box("WallBackPlate", (cw + 0.05, ch + 0.04, 0.016), g2b(0.0, 0.0, 0.008), m["cast_iron"], bevel=0.002)
    for bx in (-cw * 0.50, cw * 0.50):
        for by in (-0.42, 0.0, 0.42):
            b.add_hex_bolt(f"WallMountBolt_{int(bx*100)}_{int(by*100)}", 0.010, 0.014, g2b(bx, by, 0.018), m["brass"])
    b.add_box("CabinetBody", (cw, ch, cd), g2b(0.0, 0.0, cd * 0.5 + 0.012), m["enamel_olive"], bevel=0.004, segments=3)
    # Recessed cast-iron instrument bezel plate (lower/mid half, keeping upper Y=+0.34 clear for InterlockPlaque!)
    b.add_box("InstrumentFacePlate", (0.58, 0.62, 0.016), g2b(0.0, -0.08, 0.194), m["cast_iron"], bevel=0.002)
    for bx in (-0.26, 0.0, 0.26):
        for by in (-0.36, 0.20):
            b.add_hex_bolt(f"FaceBolt_{int(bx*100)}_{int(by*100)}", 0.006, 0.010, g2b(bx, by, 0.203), m["forged_steel"])

    # Heavy left barrel hinges & right knurled lock handle + keylock cylinder
    for hy in (-0.30, 0.0, 0.30):
        b.add_cyl(f"DoorHinge_{int(hy*100)}", 0.012, 0.065, g2b(-0.342, hy, 0.182), m["cast_iron"], verts=14)
        b.add_cyl(f"HingePin_{int(hy*100)}", 0.007, 0.078, g2b(-0.342, hy, 0.182), m["brass"], verts=10)
    b.add_box("LatchEscutcheon", (0.044, 0.11, 0.014), g2b(0.285, -0.05, 0.196), m["forged_steel"])
    b.add_cyl("LatchBarrel", 0.014, 0.026, g2b(0.285, -0.05, 0.206), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_box("LatchLever", (0.018, 0.075, 0.012), g2b(0.285, -0.075, 0.218), m["chrome_bezel"])

    # Twin analog pressure/voltage gauges on upper instrument panel (Y = +0.10)
    for gx in (-0.15, 0.15):
        b.add_cyl(f"GaugeCan_{int(gx*100)}", 0.068, 0.022, g2b(gx, 0.09, 0.204), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28)
        b.add_tube_ring(f"GaugeBezel_{int(gx*100)}", 0.068, 0.056, 0.014, g2b(gx, 0.09, 0.216), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=28)
        b.add_cyl(f"GaugeFace_{int(gx*100)}", 0.055, 0.006, g2b(gx, 0.09, 0.214), m["porcelain_white"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
        b.add_box(f"GaugeNeedle_{int(gx*100)}", (0.042, 0.004, 0.003), g2b(gx, 0.09, 0.218), m["alarm_red"], rot=(0.0, 0.0, 0.45 if gx < 0 else -0.35), bevel=0.0)
        b.add_cyl(f"GaugeGlass_{int(gx*100)}", 0.056, 0.004, g2b(gx, 0.09, 0.222), m["glass_window"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
        for bi in range(6):
            ba = 2.0 * math.pi * bi / 6.0
            b.add_hex_bolt(f"GaugeScrew_{int(gx*100)}_{bi}", 0.0035, 0.006, g2b(gx + math.cos(ba) * 0.062, 0.09 + math.sin(ba) * 0.062, 0.224), m["brass"])
    for fx in (-0.26, -0.13, 0.0, 0.13, 0.26):
        b.add_hex_bolt(f"PanelMidBolt_{int(fx*100)}", 0.0055, 0.008, g2b(fx, 0.02, 0.203), m["forged_steel"])
    for sx in (-1.0, 1.0):
        for vi in range(6):
            b.add_box(f"SideCoolingFin_{int(sx)}_{vi}", (0.012, 0.014, 0.12), g2b(sx * (cw * 0.5 + 0.004), -0.22 + vi * 0.055, 0.10), m["cast_iron"], bevel=0.0005)

    # 3 Brass-collared pilot jewels at Y = -0.04 (Red, Amber, Green)
    for jx, jmat, jn in ((-0.16, m["jewel_red"], "Red"), (0.0, m["jewel_amber"], "Amber"), (0.16, m["jewel_green"], "Green")):
        b.add_cyl(f"JewelGuard_{jn}", 0.025, 0.020, g2b(jx, -0.04, 0.205), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_sphere(f"JewelLens_{jn}", 0.017, g2b(jx, -0.04, 0.218), jmat, segs=16, rings=10)

    # Twin rotary Bakelite selector switches + shrouded pushbutton (Y = -0.16)
    for sx in (-0.15, 0.15):
        b.add_cyl(f"SwitchPlate_{int(sx*100)}", 0.032, 0.010, g2b(sx, -0.16, 0.202), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
        b.add_box(f"SwitchPaddle_{int(sx*100)}", (0.016, 0.048, 0.024), g2b(sx, -0.16, 0.215), m["bakelite"], rot=rot_g2b(0.0, 0.0, 22.0 if sx < 0 else -22.0))
    b.add_cyl("ResetShroud", 0.024, 0.016, g2b(0.0, -0.16, 0.206), m["hazard_yellow"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("ResetButton", 0.016, 0.018, g2b(0.0, -0.16, 0.212), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # Lower louver vent rows
    for vi in range(5):
        b.add_box(f"LowerVent_{vi}", (0.44, 0.012, 0.012), g2b(0.0, -0.25 - vi * 0.024, 0.200), m["forged_steel"], rot=rot_g2b(22.0, 0.0, 0.0), bevel=0.0005)

    # Top conduit glands & copper grounding stud at lower right
    for cx in (-0.16, 0.16):
        b.add_cyl(f"TopGlandFlange_{int(cx*100)}", 0.032, 0.018, g2b(cx, 0.468, 0.08), m["cast_iron"], verts=16)
        b.add_hex_bolt(f"TopGlandNut_{int(cx*100)}", 0.022, 0.024, g2b(cx, 0.486, 0.08), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_hex_bolt("GroundStud", 0.011, 0.020, g2b(0.26, -0.42, 0.194), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_interlock_cabinet_shlyuz.glb"), "ShlyuzCab", cube_size=0.50)


# ==============================================================================
# 6. soviet_radiation_safety_board.glb
#    Wall-mounted back flush Z=0.0, front +Z, 1.24W x 0.94H x 0.08D
# ==============================================================================
def build_radiation_safety_board():
    b = CADBuilder("SovietRadiationSafetyBoard")
    m = standard_mats(b)
    bw, bh = 1.24, 0.94

    # Heavy recessed backing sheet + hollow perimeter cast-iron channel frame
    b.add_box("BoardBackSheet", (bw - 0.04, bh - 0.04, 0.018), g2b(0.0, 0.0, 0.012), m["cast_iron"], bevel=0.001)
    b.add_box("FrameRailTop", (bw, 0.062, 0.056), g2b(0.0, bh * 0.5 - 0.031, 0.030), m["forged_steel"], bevel=0.002)
    b.add_box("FrameRailBot", (bw, 0.062, 0.056), g2b(0.0, -bh * 0.5 + 0.031, 0.030), m["forged_steel"], bevel=0.002)
    b.add_box("FrameRailLeft", (0.062, bh - 0.124, 0.056), g2b(-bw * 0.5 + 0.031, 0.0, 0.030), m["forged_steel"], bevel=0.002)
    b.add_box("FrameRailRight", (0.062, bh - 0.124, 0.056), g2b(bw * 0.5 - 0.031, 0.0, 0.030), m["forged_steel"], bevel=0.002)
    # Protective projecting top drip lip & bottom chalk/document tray ledge
    b.add_box("TopHoodLip", (bw + 0.04, 0.028, 0.082), g2b(0.0, bh * 0.5 + 0.006, 0.042), m["cast_iron"], bevel=0.002)
    b.add_box("BotChalkTray", (bw + 0.02, 0.022, 0.078), g2b(0.0, -bh * 0.5 - 0.004, 0.040), m["cast_iron"], bevel=0.002)
    b.add_box("ChalkTrayLip", (bw + 0.02, 0.020, 0.012), g2b(0.0, -bh * 0.5 + 0.008, 0.076), m["forged_steel"], bevel=0.001)

    # 4 Stamped corner gusset brackets + 16 brass hex corner bolts + perimeter rivets
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            gx = sx * (bw * 0.5 - 0.045)
            gy = sy * (bh * 0.5 - 0.045)
            b.add_box(f"CornerGusset_{int(sx)}_{int(sy)}", (0.11, 0.11, 0.014), g2b(gx, gy, 0.060), m["cast_iron"], bevel=0.0015)
            for bx in (-0.032, 0.032):
                for by in (-0.032, 0.032):
                    b.add_hex_bolt(f"CornerBolt_{int(sx)}_{int(sy)}_{int(bx*100)}_{int(by*100)}", 0.006, 0.009, g2b(gx + bx, gy + by, 0.068), m["brass"])
    for rx in (-0.42, -0.21, 0.0, 0.21, 0.42):
        for ry in (-bh * 0.5 + 0.031, bh * 0.5 - 0.031):
            b.add_hex_bolt(f"RailBoltH_{int(rx*100)}_{int(ry*100)}", 0.005, 0.008, g2b(rx, ry, 0.060), m["forged_steel"])
            b.add_hex_bolt(f"HoodRivet_{int(rx*100)}_{int(ry*100)}", 0.0045, 0.007, g2b(rx, ry + (0.038 if ry > 0 else -0.022), 0.072), m["cast_iron"])
    for ry in (-0.28, -0.14, 0.0, 0.14, 0.28):
        for rx in (-bw * 0.5 + 0.031, bw * 0.5 - 0.031):
            b.add_hex_bolt(f"RailBoltV_{int(rx*100)}_{int(ry*100)}", 0.005, 0.008, g2b(rx, ry, 0.060), m["forged_steel"])
    for cx in (-0.50, 0.0, 0.50):
        for sy in (-bh * 0.5 + 0.02, bh * 0.5 - 0.02):
            b.add_box(f"RearMountCleat_{int(cx*100)}_{int(sy*100)}", (0.065, 0.034, 0.014), g2b(cx, sy, 0.007), m["cast_iron"])
            b.add_hex_bolt(f"CleatBolt_{int(cx*100)}_{int(sy*100)}", 0.007, 0.010, g2b(cx, sy, 0.016), m["brass"])

    # Document spring clamp clips along top & UV-preserved safety_chart quad proud inside hollow frame!
    for cx in (-0.42, 0.0, 0.42):
        b.add_box(f"ChartClamp_{int(cx*100)}", (0.045, 0.032, 0.014), g2b(cx, 0.415, 0.048), m["brass"], bevel=0.0008)
        b.add_hex_bolt(f"ClampScrew_{int(cx*100)}", 0.004, 0.006, g2b(cx, 0.422, 0.056), m["forged_steel"])
    # Chalk sticks resting on lower chalk tray + tray end-caps + side mount rivets -> pushes well past 85 parts
    for sx in (-1.0, 1.0):
        b.add_box(f"TrayEndCap_{int(sx)}", (0.014, 0.032, 0.072), g2b(sx * (bw * 0.5 + 0.012), -bh * 0.5 + 0.004, 0.044), m["cast_iron"], bevel=0.001)
    for ci, cx in enumerate((-0.34, -0.24, 0.22)):
        b.add_cyl(f"TrayChalkStick_{ci}", 0.0065, 0.058, g2b(cx, -bh * 0.5 + 0.012, 0.064), m["porcelain_white"], rot=(0.0, math.pi * 0.5, 0.14 * (ci - 1)), verts=10)
    for px in (-0.30, 0.30):
        for py in (-bh * 0.5 - 0.002, bh * 0.5 + 0.006):
            b.add_hex_bolt(f"MidTrimRivet_{int(px*100)}_{int(py*100)}", 0.0045, 0.007, g2b(px, py, 0.074), m["brass"])
    b.add_uv_quad_front("SafetyChartQuad", 1.12, 0.82, (0.0, 0.0, 0.032), m["safety_chart"], facing_neg_z=False)
    b.add_box("ProtectiveGlassPane", (1.12, 0.82, 0.004), g2b(0.0, 0.0, 0.042), m["glass_window"], bevel=0.0)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_radiation_safety_board.glb"), "SafetyBoard", cube_size=0.50)


# ==============================================================================
# 7. soviet_hand_truck_valve.glb
#    Floor-grounded Y=0.0, fits 0.62W x 1.25H x 0.66D HandTruckValveProxy
# ==============================================================================
def build_hand_truck_valve():
    b = CADBuilder("SovietHandTruckValve")
    m = standard_mats(b)

    # Solid steel axle + 2 detailed spoked industrial caster wheels (tire radius = 0.115m -> bottom at Y = 0.0!)
    b.add_cyl("MainAxle", 0.016, 0.58, g2b(0.0, 0.115, 0.175), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    for sx in (-1.0, 1.0):
        wx = sx * 0.255
        b.add_cyl(f"AxleBracket_{int(sx)}", 0.024, 0.055, g2b(wx * 0.78, 0.115, 0.175), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
        b.add_tube_ring(f"WheelTire_{int(sx)}", 0.115, 0.080, 0.056, g2b(wx, 0.115, 0.175), m["rubber_black"], rot=(0.0, math.pi * 0.5, 0.0), segs=32)
        b.add_tube_ring(f"WheelRim_{int(sx)}", 0.082, 0.030, 0.044, g2b(wx, 0.115, 0.175), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), segs=24)
        b.add_cyl(f"WheelHub_{int(sx)}", 0.034, 0.068, g2b(wx, 0.115, 0.175), m["alarm_red"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
        b.add_hex_bolt(f"AxleNut_{int(sx)}", 0.014, 0.016, g2b(wx + sx * 0.036, 0.115, 0.175), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
        for sp in range(5):
            sa = 2.0 * math.pi * sp / 5.0
            b.add_cyl(f"WheelSpoke_{int(sx)}_{sp}", 0.008, 0.056, g2b(wx, 0.115 + math.cos(sa) * 0.055, 0.175 + math.sin(sa) * 0.055), m["forged_steel"], rot=(sa, 0.0, 0.0), verts=10)

    # Swept tubular frame side rails + rubber handle grips + 4 arched crossbars + rear kick legs
    for sx in (-1.0, 1.0):
        rx = sx * 0.195
        rail_pts = [
            g2b(rx, 0.038, -0.02),
            g2b(rx, 0.34, 0.055),
            g2b(rx, 0.68, 0.130),
            g2b(rx, 1.02, 0.205),
            g2b(rx, 1.15, 0.255),
            g2b(rx, 1.20, 0.320),
        ]
        b.add_swept_tube(f"SideRail_{int(sx)}", rail_pts, 0.015, m["forged_steel"], sides=14)
        # Molded ribbed black rubber ergonomic handle grip + end cap
        grip_pts = [g2b(rx, 1.14, 0.245), g2b(rx, 1.20, 0.325)]
        b.add_swept_tube(f"HandleGrip_{int(sx)}", grip_pts, 0.022, m["rubber_black"], sides=14)
        for ri in range(4):
            t_r = 0.2 + ri * 0.2
            b.add_torus(f"GripRib_{int(sx)}_{ri}", 0.023, 0.003, g2b(rx, 1.14 + t_r * 0.06, 0.245 + t_r * 0.08), m["bakelite"], rot=(math.radians(37.0), 0.0, 0.0), major_segs=14, minor_segs=6)
        # Toe gusset triangle plate
        b.add_box(f"ToeGusset_{int(sx)}", (0.014, 0.11, 0.14), g2b(rx, 0.095, 0.02), m["cast_iron"], rot=rot_g2b(14.0, 0.0, 0.0))

    # Crossbars + Hazard Yellow top warning bar + Checkered steel toe plate
    for bi, (by, bz, bmat) in enumerate(((0.24, 0.032, m["cast_iron"]), (0.52, 0.095, m["forged_steel"]), (0.80, 0.156, m["forged_steel"]), (1.03, 0.208, m["hazard_yellow"]))):
        b.add_cyl(f"CrossBar_{bi}", 0.014, 0.39, g2b(0.0, by, bz), bmat, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_box("ToePlate", (0.45, 0.018, 0.32), g2b(0.0, 0.036, -0.05), m["cast_iron"], rot=rot_g2b(6.0, 0.0, 0.0), bevel=0.002)
    b.add_box("ToeFrontBevel", (0.45, 0.010, 0.035), g2b(0.0, 0.016, -0.215), m["forged_steel"], rot=rot_g2b(14.0, 0.0, 0.0), bevel=0.001)

    # Heavy Flanged Cast-Iron Gate Valve resting securely on the toe plate (Z = -0.05, Y = 0.215)
    vz = -0.045
    vy = 0.215
    b.add_cyl("ValveBodyCore", 0.130, 0.25, g2b(0.0, vy, vz), m["enamel_olive"], rot=(math.pi * 0.5, 0.0, 0.0), verts=28)
    for fi, fz in enumerate((vz - 0.125, vz + 0.125)):
        b.add_cyl(f"ValveFlange_{fi}", 0.190, 0.036, g2b(0.0, vy, fz), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
        for bi in range(8):
            ba = 2.0 * math.pi * bi / 8.0
            b.add_hex_bolt(f"FlangeBolt_{fi}_{bi}", 0.011, 0.052, g2b(math.cos(ba) * 0.158, vy + math.sin(ba) * 0.158, fz), m["brass"])
    # Bolted bonnet neck, packing gland, brass rising stem, & 5-spoke crimson handwheel
    b.add_box("BonnetBaseFlange", (0.17, 0.032, 0.17), g2b(0.0, vy + 0.125, vz), m["cast_iron"], bevel=0.002)
    for cx in (-0.064, 0.064):
        for cz in (-0.064, 0.064):
            b.add_hex_bolt(f"BonnetBolt_{int(cx*100)}_{int(cz*100)}", 0.009, 0.022, g2b(cx, vy + 0.146, vz + cz), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_cyl("ValveBonnet", 0.072, 0.19, g2b(0.0, vy + 0.22, vz), m["enamel_olive"], verts=24)
    b.add_cyl("PackingGland", 0.042, 0.038, g2b(0.0, vy + 0.32, vz), m["brass"], verts=16)
    b.add_cyl("BrassRisingStem", 0.018, 0.16, g2b(0.0, vy + 0.39, vz), m["brass"], verts=18)
    b.add_handwheel("SpareValve", (0.0, vy + 0.415, vz), 0.165, 5, m["alarm_red"], m["alarm_red"], rot_euler=(0.0, 0.0, 0.0))

    # Canvas lashing strap & steel tension buckle securing valve to frame + rear kickstand loop
    strap_pts = [
        g2b(-0.195, 0.28, 0.04),
        g2b(-0.155, 0.28, -0.10),
        g2b(0.0, 0.28, -0.175),
        g2b(0.155, 0.28, -0.10),
        g2b(0.195, 0.28, 0.04),
    ]
    b.add_swept_tube("CanvasLashStrap", strap_pts, 0.014, m["canvas_strap"], sides=8)
    b.add_box("StrapBuckle", (0.044, 0.036, 0.018), g2b(-0.08, 0.28, -0.155), m["forged_steel"], rot=rot_g2b(0.0, -25.0, 0.0))
    for sx in (-1.0, 1.0):
        b.add_cyl(f"KickstandLeg_{int(sx)}", 0.011, 0.22, g2b(sx * 0.18, 0.11, 0.28), m["cast_iron"], rot=rot_g2b(-18.0, 0.0, 0.0), verts=12)
        b.add_cyl(f"KickstandFoot_{int(sx)}", 0.018, 0.024, g2b(sx * 0.18, 0.012, 0.31), m["rubber_black"], verts=14)
        for bi in range(4):
            ba = math.radians(45.0 + bi * 90.0)
            b.add_hex_bolt(f"HubBolt_{int(sx)}_{bi}", 0.005, 0.010, g2b(sx * 0.285, 0.115 + math.cos(ba) * 0.022, 0.175 + math.sin(ba) * 0.022), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for by in (0.24, 0.52, 0.80, 1.03):
        for sx in (-1.0, 1.0):
            b.add_hex_bolt(f"CrossBolt_{int(by*100)}_{int(sx)}", 0.006, 0.012, g2b(sx * 0.195, by, by * 0.20 + 0.01), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_hand_truck_valve.glb"), "HandTruckValve", cube_size=0.55)


# ==============================================================================
# 8. soviet_analog_wall_clock.glb
#    Wall-mounted back flush Z=0.0, front +Z, outer radius ~0.174m, depth ~0.078m
# ==============================================================================
def build_analog_wall_clock():
    b = CADBuilder("SovietAnalogWallClock")
    m = standard_mats(b)

    # Wall mounting collar + 3 radial mounting lugs w/ hex bolts
    b.add_cyl("WallBackCollar", 0.172, 0.014, g2b(0.0, 0.0, 0.007), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=40)
    for li in range(3):
        a = math.radians(90.0 + li * 120.0)
        b.add_box(f"WallLug_{li}", (0.044, 0.040, 0.012), g2b(math.cos(a) * 0.172, math.sin(a) * 0.172, 0.008), m["cast_iron"], rot=rot_g2b(0.0, 0.0, math.degrees(a)))
        b.add_hex_bolt(f"WallLugBolt_{li}", 0.007, 0.012, g2b(math.cos(a) * 0.180, math.sin(a) * 0.180, 0.016), m["brass"])

    # Deep-drawn dark-iron clock drum shell + mid stiffening rib + bottom adjustment knob
    b.add_cyl("ClockDrumCase", 0.168, 0.054, g2b(0.0, 0.0, 0.034), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=44)
    b.add_tube_ring("MidDrumRib", 0.173, 0.165, 0.012, g2b(0.0, 0.0, 0.036), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=44)
    b.add_cyl("AdjustKnobStem", 0.008, 0.016, g2b(0.0, -0.172, 0.036), m["brass"], verts=14)
    b.add_cyl("AdjustKnobHead", 0.014, 0.014, g2b(0.0, -0.182, 0.036), m["forged_steel"], verts=16)

    # Riveted stepped chrome front bezel ring + 16 perimeter screws + outer rubber gasket
    b.add_tube_ring("OuterGasket", 0.172, 0.156, 0.008, g2b(0.0, 0.0, 0.060), m["rubber_black"], rot=(math.pi * 0.5, 0.0, 0.0), segs=44)
    b.add_tube_ring("ChromeBezelOuter", 0.174, 0.146, 0.018, g2b(0.0, 0.0, 0.068), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=44)
    b.add_tube_ring("ChromeBezelInnerLip", 0.150, 0.140, 0.010, g2b(0.0, 0.0, 0.075), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=44)
    for si in range(16):
        a = 2.0 * math.pi * si / 16.0
        b.add_hex_bolt(f"BezelScrew_{si}", 0.0042, 0.007, g2b(math.cos(a) * 0.160, math.sin(a) * 0.160, 0.078), m["brass"])
        b.add_box(f"CaseSideFlute_{si}", (0.006, 0.006, 0.032), g2b(math.cos(a) * 0.170, math.sin(a) * 0.170, 0.036), m["forged_steel"], rot=rot_g2b(0.0, 0.0, math.degrees(a)))

    # Recessed dark inner dial backing + UV-preserved circular/square clock_dial quad (alpha-scissored in Godot!)
    b.add_cyl("DialBackingDisc", 0.146, 0.006, g2b(0.0, 0.0, 0.062), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=36)
    b.add_uv_quad_front("ClockDialQuad", 0.288, 0.288, (0.0, 0.0, 0.067), m["clock_dial"], facing_neg_z=False)
    # 12 hour index pins + 12 half-hour studs + central brass hand-spindle cap (hands drawn on texture!)
    for hi in range(24):
        a = 2.0 * math.pi * hi / 24.0
        r_pin = 0.0035 if hi % 2 == 0 else 0.0018
        b.add_cyl(f"HourStud_{hi}", r_pin, 0.004, g2b(math.cos(a) * 0.124, math.sin(a) * 0.124, 0.069), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8)
    b.add_cyl("CenterSpindleCap", 0.008, 0.006, g2b(0.0, 0.0, 0.070), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    for bi in range(6):
        a = math.radians(30.0 + bi * 60.0)
        b.add_box(f"BezelClamp_{bi}", (0.016, 0.010, 0.014), g2b(math.cos(a) * 0.172, math.sin(a) * 0.172, 0.060), m["cast_iron"], rot=rot_g2b(0.0, 0.0, math.degrees(a)))
        b.add_hex_bolt(f"ClampScrew_{bi}", 0.004, 0.006, g2b(math.cos(a) * 0.175, math.sin(a) * 0.175, 0.068), m["brass"])

    # Clear protective front glass disc inside chrome bezel
    b.add_cyl("FrontGlassLens", 0.144, 0.004, g2b(0.0, 0.0, 0.074), m["glass_window"], rot=(math.pi * 0.5, 0.0, 0.0), verts=36, bevel=0.0)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_analog_wall_clock.glb"), "WallClock", cube_size=0.35)


# ==============================================================================
# 9. soviet_wall_coiled_hose.glb
#    Back flush Z=0.0, front +Z, saddle centered at Y=0.0, riser to floor Y=-1.42
# ==============================================================================
def build_wall_coiled_hose():
    b = CADBuilder("SovietWallCoiledHose")
    m = standard_mats(b)

    # Bolted cast-iron wall backing plate + 6 corner/edge hex lag bolts
    b.add_box("WallBackPlate", (0.48, 0.50, 0.022), g2b(0.0, 0.0, 0.011), m["cast_iron"], bevel=0.0025)
    for bx in (-0.21, 0.21):
        for by in (-0.22, 0.0, 0.22):
            b.add_cyl(f"WallWasher_{int(bx*100)}_{int(by*100)}", 0.016, 0.005, g2b(bx, by, 0.022), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
            b.add_hex_bolt(f"WallAnchor_{int(bx*100)}_{int(by*100)}", 0.010, 0.014, g2b(bx, by, 0.026), m["brass"])
    for si in range(12):
        a = math.radians(15.0 + si * 30.0)
        b.add_hex_bolt(f"RetainerRivet_{si}", 0.005, 0.009, g2b(math.cos(a) * 0.184, math.sin(a) * 0.184 - 0.02, 0.166), m["brass"])
    for cy in (-1.28, -0.96, -0.64, -0.32):
        b.add_cyl(f"RiserCoupler_{int(-cy*100)}", 0.025, 0.032, g2b(0.24, cy, 0.044), m["forged_steel"], verts=14)
        b.add_box(f"RiserBackPad_{int(-cy*100)}", (0.048, 0.040, 0.016), g2b(0.24, cy, 0.008), m["cast_iron"])
    for bx in (-0.16, 0.0, 0.16):
        b.add_box(f"HoseStrapClip_{int(bx*100)}", (0.026, 0.036, 0.045), g2b(bx, -0.185, 0.115), m["canvas_strap"])
        b.add_hex_bolt(f"StrapClipBolt_{int(bx*100)}", 0.005, 0.008, g2b(bx, -0.185, 0.140), m["brass"])

    # Curved semicircular cast-iron hose saddle + outer retainer rim + gusset brackets
    saddle_pts = []
    for si in range(15):
        a = math.radians(175.0 - si * (170.0 / 14.0))
        saddle_pts.append(g2b(math.cos(a) * 0.165, math.sin(a) * 0.155 - 0.02, 0.092))
    b.add_swept_tube("HoseSaddleArc", saddle_pts, 0.028, m["forged_steel"], sides=14)
    b.add_tube_ring("OuterRetainerRim", 0.195, 0.172, 0.014, g2b(0.0, -0.02, 0.158), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), segs=28)
    for gx in (-0.155, 0.0, 0.155):
        gy = -0.02 if gx != 0.0 else 0.13
        b.add_box(f"SaddleStandoff_{int(gx*100)}", (0.036, 0.044, 0.14), g2b(gx, gy, 0.088), m["cast_iron"])
        b.add_hex_bolt(f"SaddleBolt_{int(gx*100)}", 0.007, 0.010, g2b(gx, gy, 0.162), m["brass"])

    # Grounded vertical galvanized supply riser from Y=-1.42 floor flange up to Y=+0.08 valve (at X=+0.24, Z=0.052)
    rx = 0.24
    rz = 0.052
    b.add_cyl("RiserFloorFlange", 0.046, 0.022, g2b(rx, -1.409, rz), m["cast_iron"], verts=20)
    for fbi in range(4):
        fa = math.radians(45.0 + fbi * 90.0)
        b.add_hex_bolt(f"FloorFlangeBolt_{fbi}", 0.006, 0.014, g2b(rx + math.cos(fa) * 0.032, -1.392, rz + math.sin(fa) * 0.032), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_cyl("GalvSupplyRiser", 0.020, 1.48, g2b(rx, -0.68, rz), m["galvanized_steel"], verts=20)
    for cy in (-1.12, -0.62, -0.18):
        b.add_box(f"RiserWallClamp_{int(-cy*100)}", (0.068, 0.026, 0.058), g2b(rx, cy, rz * 0.72), m["forged_steel"])
        b.add_hex_bolt(f"ClampBoltL_{int(-cy*100)}", 0.006, 0.010, g2b(rx - 0.026, cy, 0.012), m["brass"])
        b.add_hex_bolt(f"ClampBoltR_{int(-cy*100)}", 0.006, 0.010, g2b(rx + 0.026, cy, 0.012), m["brass"])

    # Brass angle shutoff valve + hex union nuts + 5-spoke crimson handwheel
    b.add_cyl("BrassValveBody", 0.032, 0.095, g2b(rx, 0.06, rz), m["brass"], verts=20)
    b.add_cyl("BrassUnionBot", 0.028, 0.026, g2b(rx, 0.01, rz), m["brass"], verts=6)
    b.add_cyl("BrassOutletCoupling", 0.026, 0.048, g2b(rx - 0.032, 0.06, rz + 0.018), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=8)
    b.add_cyl("BrassValveStem", 0.011, 0.055, g2b(rx, 0.06, rz + 0.042), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_handwheel("HoseValve", (rx, 0.06, rz + 0.068), 0.058, 5, m["alarm_red"], m["alarm_red"], rot_euler=(math.pi * 0.5, 0.0, 0.0))

    # 7-Turn swept helical black rubber hose coil + supply feed tail + outlet tail to jet nozzle
    hose_pts = [
        g2b(rx - 0.055, 0.06, rz + 0.025),
        g2b(rx - 0.095, 0.02, 0.065),
    ]
    hose_steps = 84
    turns = 6.5
    for hi in range(hose_steps + 1):
        t = hi / float(hose_steps)
        ang = t * turns * 2.0 * math.pi
        hr = 0.168 + math.sin(t * math.pi * 3.0) * 0.010
        hx = math.cos(ang) * hr
        hy = math.sin(ang) * hr - 0.025
        hz = 0.058 + (t * 0.090)
        hose_pts.append(g2b(hx, hy, hz))
    hose_pts.append(g2b(-0.22, -0.10, 0.145))
    hose_pts.append(g2b(-0.24, 0.02, 0.135))
    b.add_swept_tube("CoiledRubberHose", hose_pts, 0.016, m["rubber_black"], sides=12)

    # Brass inlet ferrule + spring clip bracket + machined brass jet nozzle on left cheek (-X)
    b.add_cyl("InletBrassFerrule", 0.022, 0.036, g2b(rx - 0.072, 0.042, 0.068), m["brass"], rot=(0.0, math.pi * 0.5, -0.35), verts=16)
    b.add_box("NozzleClipMount", (0.044, 0.048, 0.045), g2b(-0.24, 0.05, 0.115), m["forged_steel"])
    b.add_cyl("BrassNozzleCollar", 0.022, 0.032, g2b(-0.24, 0.035, 0.135), m["brass"], verts=8)
    b.add_cyl("BrassNozzleGrip", 0.020, 0.088, g2b(-0.24, 0.090, 0.135), m["brass"], verts=18)
    b.add_cone("BrassNozzleJet", 0.008, 0.018, 0.105, g2b(-0.24, 0.185, 0.135), m["brass"], verts=18)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_wall_coiled_hose.glb"), "WallHose", cube_size=0.50)


# ==============================================================================
# 10. soviet_lsp_fluorescent_lamp.glb
#     Matches unit local space: J-box Y=+0.15, hood Y=0, tubes Y=-0.042, cage Y=-0.092
# ==============================================================================
def build_lsp_fluorescent_lamp():
    b = CADBuilder("SovietLSPFluorescentLamp")
    m = standard_mats(b)

    # Cast-iron ceiling junction box + cover bolts + conduit entry nuts + twin drop rods
    b.add_box("CeilingJunctionBox", (0.15, 0.058, 0.19), g2b(0.0, 0.145, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("CeilingMountPlate", (0.20, 0.012, 0.24), g2b(0.0, 0.172, 0.0), m["forged_steel"], bevel=0.001)
    for bx in (-0.08, 0.08):
        for bz in (-0.095, 0.095):
            b.add_hex_bolt(f"CeilingBolt_{int(bx*100)}_{int(bz*100)}", 0.006, 0.012, g2b(bx, 0.162, bz), m["brass"], rot=(0.0, 0.0, 0.0))
    for gz in (-0.102, 0.102):
        b.add_cyl(f"JBoxGland_{int(gz*100)}", 0.016, 0.024, g2b(0.0, 0.145, gz), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    for rz in (-0.46, 0.46):
        b.add_cyl(f"DropRodFlange_{int(rz*100)}", 0.032, 0.012, g2b(0.0, 0.170, rz), m["cast_iron"], verts=16)
        b.add_cyl(f"DropRod_{int(rz*100)}", 0.010, 0.155, g2b(0.0, 0.096, rz), m["forged_steel"], verts=16)
        b.add_hex_bolt(f"DropLockNut_{int(rz*100)}", 0.015, 0.014, g2b(0.0, 0.036, rz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Top spine wiring channel + beveled olive-enamel reflector trough & angled gull-wings + stiffening ribs
    b.add_box("WiringChannelTop", (0.22, 0.044, 1.32), g2b(0.0, 0.012, 0.0), m["enamel_olive"], bevel=0.002)
    b.add_box("BallastHump", (0.14, 0.036, 0.34), g2b(0.0, 0.046, 0.0), m["cast_iron"], bevel=0.002)
    for sx in (-1.0, 1.0):
        b.add_box(f"ReflectorWing_{int(sx)}", (0.118, 0.016, 1.32), g2b(sx * 0.152, -0.022, 0.0), m["enamel_olive"], rot=rot_g2b(0.0, 0.0, -sx * 28.0), bevel=0.0015)
        b.add_box(f"ReflectorFoldLip_{int(sx)}", (0.016, 0.014, 1.32), g2b(sx * 0.205, -0.052, 0.0), m["enamel_olive"], bevel=0.001)
    for rz in (-0.45, -0.15, 0.15, 0.45):
        b.add_box(f"HoodRib_{int(rz*100)}", (0.24, 0.014, 0.022), g2b(0.0, 0.032, rz), m["cast_iron"], bevel=0.001)
        for bx in (-0.09, 0.09):
            b.add_hex_bolt(f"RibBolt_{int(rz*100)}_{int(bx*100)}", 0.005, 0.008, g2b(bx, 0.040, rz), m["forged_steel"], rot=(0.0, 0.0, 0.0))
    for rz in (-0.54, -0.42, -0.30, -0.18, 0.18, 0.30, 0.42, 0.54):
        for sx in (-1.0, 1.0):
            b.add_box(f"HoodVentSlot_{int(rz*100)}_{int(sx)}", (0.032, 0.008, 0.016), g2b(sx * 0.075, 0.032, rz), m["cast_iron"], bevel=0.0005)
    for sz in (-0.58, 0.58):
        for sx in (-0.055, 0.055):
            b.add_cyl(f"StarterCan_{int(sz*100)}_{int(sx*1000)}", 0.011, 0.034, g2b(sx, -0.012, sz), m["forged_steel"], verts=12)
            b.add_cyl(f"StarterBase_{int(sz*100)}_{int(sx*1000)}", 0.013, 0.010, g2b(sx, 0.006, sz), m["bakelite"], verts=12)

    # Heavy cast-iron end-caps w/ 4 tombstone sockets & cable glands
    for ez in (-0.675, 0.675):
        b.add_box(f"EndCap_{int(ez*100)}", (0.33, 0.115, 0.048), g2b(0.0, -0.022, ez), m["cast_iron"], bevel=0.002)
        b.add_cyl(f"EndCapGland_{int(ez*100)}", 0.014, 0.026, g2b(0.0, -0.005, ez + (0.032 if ez > 0 else -0.032)), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        for sx in (-1.0, 1.0):
            b.add_box(f"EndLatch_{int(ez*100)}_{int(sx)}", (0.022, 0.032, 0.018), g2b(sx * 0.145, -0.055, ez), m["forged_steel"])
        for tx in (-0.055, 0.055):
            inward = -0.024 if ez > 0.0 else 0.024
            b.add_box(f"TombstoneSocket_{int(ez*100)}_{int(tx*1000)}", (0.038, 0.046, 0.022), g2b(tx, -0.042, ez + inward), m["porcelain_white"], bevel=0.001)
            b.add_cyl(f"TubeCollar_{int(ez*100)}_{int(tx*1000)}", 0.022, 0.018, g2b(tx, -0.042, ez + inward * 1.45), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # Twin smooth 24-seg glass fluorescent tubes (slot fluorescent_tube for per-fixture emission & brownout!)
    for tx in (-0.055, 0.055):
        b.add_cyl(f"FluorescentTube_{int(tx*1000)}", 0.019, 1.24, g2b(tx, -0.042, 0.0), m["fluorescent_tube"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24, bevel=0.0)

    # Protective wire steel guard cage: 6 arched U-hoops + 3 longitudinal guard rails + clamp clips
    for hi, hz in enumerate((-0.55, -0.33, -0.11, 0.11, 0.33, 0.55)):
        hoop_pts = [
            g2b(-0.185, -0.048, hz),
            g2b(-0.155, -0.088, hz),
            g2b(0.0, -0.098, hz),
            g2b(0.155, -0.088, hz),
            g2b(0.185, -0.048, hz),
        ]
        b.add_swept_tube(f"CageHoop_{hi}", hoop_pts, 0.0052, m["forged_steel"], sides=8)
    for rx, ry in ((-0.125, -0.092), (0.0, -0.098), (0.125, -0.092)):
        b.add_cyl(f"CageLongRail_{int(rx*1000)}", 0.0052, 1.26, g2b(rx, ry, 0.0), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_lsp_fluorescent_lamp.glb"), "LSP2x40", cube_size=0.45)


# ==============================================================================
# 11. soviet_inspection_hatch_kit.glb
#     Floor-flush Y=0.0 curb + pit valve Y=-0.22 + 44-deg lid + rubber mat & tools
# ==============================================================================
def build_inspection_hatch_kit():
    b = CADBuilder("SovietInspectionHatchKit")
    m = standard_mats(b)
    hw = 0.68

    # Beveled cast-iron perimeter curb collar flush at Y=0.0 + hazard trim + 12 perimeter anchor bolts
    for name, sz, gc in (
        ("CurbN", (hw, 0.026, 0.068), (0.0, 0.013, -hw * 0.5 + 0.034)),
        ("CurbS", (hw, 0.026, 0.068), (0.0, 0.013, hw * 0.5 - 0.034)),
        ("CurbW", (0.068, 0.026, hw - 0.136), (-hw * 0.5 + 0.034, 0.013, 0.0)),
        ("CurbE", (0.068, 0.026, hw - 0.136), (hw * 0.5 - 0.034, 0.013, 0.0)),
    ):
        b.add_box(name, sz, g2b(*gc), m["cast_iron"], bevel=0.002)
    b.add_box("HazardStepLipS", (hw - 0.02, 0.006, 0.036), g2b(0.0, 0.026, hw * 0.5 - 0.032), m["hazard_yellow"], bevel=0.001)
    for bi in range(4):
        p = -0.26 + bi * 0.173
        b.add_hex_bolt(f"CurbBoltN_{bi}", 0.008, 0.010, g2b(p, 0.028, -hw * 0.5 + 0.034), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"CurbBoltS_{bi}", 0.008, 0.010, g2b(p, 0.028, hw * 0.5 - 0.034), m["brass"], rot=(0.0, 0.0, 0.0))
    for bz in (-0.15, 0.0, 0.15):
        b.add_hex_bolt(f"CurbBoltW_{int(bz*100)}", 0.008, 0.010, g2b(-hw * 0.5 + 0.034, 0.028, bz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"CurbBoltE_{int(bz*100)}", 0.008, 0.010, g2b(hw * 0.5 - 0.034, 0.028, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Recessed pit piping + bolted flange + brass angle valve + 5-spoke crimson handwheel BELOW Y=0.0
    b.add_cyl("PitPipeMain", 0.034, 0.54, g2b(-0.08, -0.19, 0.0), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    b.add_cyl("PitPipeFlange", 0.062, 0.022, g2b(-0.08, -0.19, 0.08), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    for fi in range(6):
        fa = 2.0 * math.pi * fi / 6.0
        b.add_hex_bolt(f"PitFlangeBolt_{fi}", 0.006, 0.028, g2b(-0.08 + math.cos(fa) * 0.048, -0.19 + math.sin(fa) * 0.048, 0.08), m["brass"])
    b.add_cyl("PitBranchPipe", 0.024, 0.16, g2b(0.0, -0.19, -0.03), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    b.add_cyl("PitBrassValve", 0.040, 0.068, g2b(0.08, -0.16, -0.03), m["brass"], verts=20)
    b.add_cyl("PitValveStem", 0.012, 0.075, g2b(0.08, -0.11, -0.03), m["brass"], verts=14)
    b.add_handwheel("PitValve", (0.08, -0.070, -0.03), 0.062, 5, m["alarm_red"], m["alarm_red"], rot_euler=(0.0, 0.0, 0.0))

    # Heavy dual barrel hinges + propped 44-deg steel diamond-plate hatch lid + yellow grab handle + prop rod
    hinge_z = -hw * 0.5 + 0.055
    for hx in (-0.20, 0.20):
        b.add_cyl(f"HingeBarrel_{int(hx*100)}", 0.017, 0.082, g2b(hx, 0.028, hinge_z), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
        b.add_cyl(f"HingePin_{int(hx*100)}", 0.009, 0.096, g2b(hx, 0.028, hinge_z), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    lid_piv = b.make_pivot("HatchLidPivot", g2b(0.0, 0.028, hinge_z), bl_rot=rot_g2b(-44.0, 0.0, 0.0))
    lid_w = hw - 0.10
    b.add_box("LidMainPlate", (lid_w, 0.022, lid_w), g2b(0.0, 0.011, lid_w * 0.5), m["cast_iron"], parent=lid_piv, bevel=0.002)
    b.add_box("LidPerimeterSkirt", (lid_w + 0.02, 0.014, lid_w + 0.02), g2b(0.0, 0.004, lid_w * 0.5), m["forged_steel"], parent=lid_piv, bevel=0.001)
    # Stamped cross reinforcement ribs + diamond tread lugs on lid top
    b.add_box("LidCrossRibX", (lid_w - 0.06, 0.008, 0.032), g2b(0.0, 0.024, lid_w * 0.5), m["forged_steel"], parent=lid_piv, bevel=0.001)
    b.add_box("LidCrossRibZ", (0.032, 0.008, lid_w - 0.06), g2b(0.0, 0.024, lid_w * 0.5), m["forged_steel"], parent=lid_piv, bevel=0.001)
    for tx in (-0.18, -0.09, 0.0, 0.09, 0.18):
        for tz in (0.10, 0.21, 0.32, 0.43):
            b.add_box(f"TreadLug_{int(tx*100)}_{int(tz*100)}", (0.026, 0.004, 0.010), g2b(tx, 0.023, tz), m["forged_steel"], rot=rot_g2b(0.0, 45.0, 0.0), parent=lid_piv, bevel=0.0005)
    for px in (-0.28, 0.28):
        for pz in (-0.20, 0.0, 0.20):
            b.add_box(f"PitClamp_{int(px*100)}_{int(pz*100)}", (0.026, 0.028, 0.036), g2b(px, -0.19, pz), m["cast_iron"])
            b.add_hex_bolt(f"PitClampBolt_{int(px*100)}_{int(pz*100)}", 0.005, 0.008, g2b(px - (0.015 if px > 0 else -0.015), -0.19, pz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    # Grab handle + latch tongue
    b.add_cyl("LidHandleBar", 0.009, 0.14, g2b(0.0, 0.050, lid_w - 0.075), m["hazard_yellow"], rot=(0.0, math.pi * 0.5, 0.0), verts=12, parent=lid_piv)
    for hx in (-0.06, 0.06):
        b.add_cyl(f"HandlePost_{int(hx*100)}", 0.008, 0.032, g2b(hx, 0.034, lid_w - 0.075), m["hazard_yellow"], verts=10, parent=lid_piv)

    # Notched steel safety prop rod locked between curb socket and lid bracket
    b.add_cyl("SafetyPropRod", 0.009, 0.43, g2b(0.24, 0.21, -0.02), m["forged_steel"], rot=rot_g2b(14.0, 0.0, 0.0), verts=14)
    b.add_box("PropBaseSocket", (0.036, 0.024, 0.044), g2b(0.24, 0.032, -0.07), m["cast_iron"])
    b.add_cyl("PropPivotPin", 0.007, 0.042, g2b(0.24, 0.036, -0.07), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)

    # Ribbed black dielectric rubber mechanic's mat (centered +0.04 X, +0.64 Z) w/ 2 forged wrenches, flashlight & brass nuts
    mx, mz = 0.04, 0.64
    b.add_box("MechanicRubberMat", (0.58, 0.012, 0.40), g2b(mx, 0.006, mz), m["rubber_black"], bevel=0.002)
    for ri in range(7):
        b.add_box(f"MatRib_{ri}", (0.54, 0.004, 0.014), g2b(mx, 0.013, mz - 0.15 + ri * 0.05), m["cast_iron"], bevel=0.0005)

    for wn, wx, wz, wyaw, wlen, wrad in (("Large", mx - 0.08, mz - 0.05, 18.0, 0.34, 0.038), ("Small", mx + 0.04, mz + 0.07, -32.0, 0.25, 0.028)):
        wpiv = b.make_pivot(f"Wrench_{wn}", g2b(wx, 0.019, wz), bl_rot=rot_g2b(0.0, wyaw, 0.0))
        b.add_box(f"WrenchShaft_{wn}", (wlen, 0.010, wrad * 0.55), (0.0, 0.0, 0.0), m["forged_steel"], parent=wpiv, bevel=0.0012)
        for ex in (-wlen * 0.5, wlen * 0.5):
            b.add_cyl(f"WrenchHead_{wn}_{int(ex*100)}", wrad * 0.72, 0.012, (ex, 0.0, 0.0), m["chrome_bezel"], verts=18, parent=wpiv)
            b.add_box(f"WrenchJawGap_{wn}_{int(ex*100)}", (wrad * 0.55, 0.014, wrad * 0.55), (ex * 1.10, 0.0, 0.0), m["rubber_black"] if False else m["cast_iron"], parent=wpiv)

    # Ribbed olive Soviet flashlight resting diagonally on mat
    fpiv = b.make_pivot("FlashlightPivot", g2b(mx + 0.16, 0.036, mz - 0.02), bl_rot=rot_g2b(0.0, 35.0, 90.0))
    b.add_cyl("FlashlightBody", 0.022, 0.18, (0.0, 0.0, 0.0), m["enamel_olive"], verts=20, parent=fpiv)
    b.add_cone("FlashlightBell", 0.022, 0.034, 0.038, (0.0, 0.0, 0.105), m["forged_steel"], verts=20, parent=fpiv)
    b.add_cyl("FlashlightLens", 0.030, 0.004, (0.0, 0.0, 0.125), m["glass_window"], verts=20, parent=fpiv, bevel=0.0)
    b.add_box("FlashlightSwitch", (0.014, 0.012, 0.028), (0.022, 0.0, 0.03), m["bakelite"], parent=fpiv)
    for ni in range(4):
        b.add_hex_bolt(f"LooseBrassNut_{ni}", 0.012, 0.010, g2b(mx - 0.18 + ni * 0.044, 0.018, mz + 0.11 + (0.02 if ni % 2 == 0 else -0.02)), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_inspection_hatch_kit.glb"), "HatchKit", cube_size=0.50)


# ==============================================================================
# 12. soviet_crane_pendant.glb
#     Centered (0,0,0), front +Z, 0.13W x 0.56H x 0.11D
# ==============================================================================
def build_crane_pendant():
    b = CADBuilder("SovietCranePendant")
    m = standard_mats(b)

    # Conical ribbed rubber top strain-relief boot + brass gland nut + bottom safety hanging loop
    b.add_cone("StrainBootTop", 0.038, 0.016, 0.125, g2b(0.0, 0.285, 0.0), m["rubber_black"], verts=24)
    for ri in range(4):
        b.add_torus(f"BootRib_{ri}", 0.024 + ri * 0.004, 0.0035, g2b(0.0, 0.315 - ri * 0.022, 0.0), m["rubber_black"], major_segs=18, minor_segs=8)
    b.add_hex_bolt("CableGlandNut", 0.024, 0.020, g2b(0.0, 0.228, 0.0), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_box("TopRubberCollar", (0.124, 0.034, 0.096), g2b(0.0, 0.208, 0.0), m["rubber_black"], bevel=0.003)
    b.add_box("BotRubberBumper", (0.132, 0.072, 0.104), g2b(0.0, -0.205, 0.0), m["rubber_black"], bevel=0.004)
    b.add_torus("BotHangLoop", 0.022, 0.0055, g2b(0.0, -0.256, 0.0), m["forged_steel"], rot=(0.0, 0.0, 0.0), major_segs=20, minor_segs=8)

    # Main split clamshell hazard-yellow housing + perimeter screws
    b.add_box("PendantMainBody", (0.116, 0.41, 0.088), g2b(0.0, 0.0, 0.0), m["hazard_yellow"], bevel=0.008, segments=3)
    b.add_box("ClamshellSeamLip", (0.120, 0.39, 0.008), g2b(0.0, 0.0, 0.0), m["cast_iron"], bevel=0.001)
    for sy in (-0.14, -0.05, 0.05, 0.14):
        for sx in (-1.0, 1.0):
            b.add_hex_bolt(f"BodyScrew_{int(sx)}_{int(sy*100)}", 0.0045, 0.008, g2b(sx * 0.048, sy, -0.044), m["forged_steel"])
            b.add_box(f"SideGripRib_{int(sx)}_{int(sy*100)}", (0.008, 0.032, 0.068), g2b(sx * 0.060, sy, 0.0), m["rubber_black"], bevel=0.001)
    for bx in (-0.042, 0.042):
        for by in (-0.205, 0.208):
            b.add_hex_bolt(f"CollarScrew_{int(bx*1000)}_{int(by*1000)}", 0.004, 0.008, g2b(bx, by, 0.050), m["brass"])
    for ry in (-0.12, -0.04, 0.04, 0.12):
        b.add_box(f"RearBumpRib_{int(ry*100)}", (0.072, 0.010, 0.008), g2b(0.0, ry, -0.046), m["cast_iron"], bevel=0.001)

    # Recessed dark-iron button plate on +Z front face (leave Y=+0.178 clear for PendantTagPlate!)
    b.add_box("ButtonFacePlate", (0.086, 0.285, 0.010), g2b(0.0, -0.022, 0.042), m["cast_iron"], bevel=0.0015)
    b.add_box("TagBackingPad", (0.080, 0.036, 0.008), g2b(0.0, 0.178, 0.044), m["cast_iron"], bevel=0.001)
    for bx in (-0.034, 0.034):
        for by in (-0.155, -0.055, 0.055, 0.110):
            b.add_hex_bolt(f"PlateScrew_{int(bx*1000)}_{int(by*1000)}", 0.0035, 0.006, g2b(bx, by, 0.048), m["forged_steel"])

    # Shrouded Red E-Stop mushroom button at Y = +0.105
    b.add_tube_ring("EStopShroud", 0.026, 0.021, 0.018, g2b(0.0, 0.102, 0.050), m["hazard_yellow"], rot=(math.pi * 0.5, 0.0, 0.0), segs=24)
    b.add_cyl("EStopStem", 0.010, 0.022, g2b(0.0, 0.102, 0.054), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("EStopMushroom", 0.020, 0.016, g2b(0.0, 0.102, 0.066), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)

    # 6 Rubber-booted directional push-buttons (3 rows x 2 columns) in chrome bezels + brass indicator jewel
    for row_i in range(3):
        by = 0.026 - row_i * 0.062
        for col_i in range(2):
            bx = -0.021 if col_i == 0 else 0.021
            b.add_tube_ring(f"BtnBezel_{row_i}_{col_i}", 0.016, 0.012, 0.010, g2b(bx, by, 0.048), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), segs=20)
            b.add_cyl(f"BtnBoot_{row_i}_{col_i}", 0.012, 0.014, g2b(bx, by, 0.054), m["rubber_black"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
            b.add_cyl(f"BtnPlunger_{row_i}_{col_i}", 0.0085, 0.006, g2b(bx, by, 0.061), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("SideKeyCollar", 0.014, 0.012, g2b(0.058, 0.11, 0.0), m["chrome_bezel"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_box("SideKeyBlade", (0.022, 0.016, 0.004), g2b(0.068, 0.11, 0.0), m["brass"])
    b.add_sphere("PendantPowerJewel", 0.007, g2b(-0.028, 0.148, 0.048), m["jewel_green"], segs=12, rings=8)
    b.add_cyl("JewelCollar", 0.010, 0.008, g2b(-0.028, 0.148, 0.045), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    for row_i in range(3):
        by = 0.026 - row_i * 0.062
        for col_i in range(2):
            bx = -0.021 if col_i == 0 else 0.021
            b.add_box(f"LegendTag_{row_i}_{col_i}", (0.024, 0.010, 0.004), g2b(bx, by - 0.022, 0.047), m["brass"], bevel=0.0005)
            b.add_hex_bolt(f"LegendRivet_{row_i}_{col_i}", 0.0025, 0.005, g2b(bx, by + 0.020, 0.047), m["forged_steel"])
    for sx in (-1.0, 1.0):
        b.add_cyl(f"SideGuardWire_{int(sx)}", 0.0045, 0.28, g2b(sx * 0.046, -0.02, 0.060), m["forged_steel"], verts=10)
        for gy in (-0.15, 0.11):
            b.add_cyl(f"SideGuardPost_{int(sx)}_{int(gy*100)}", 0.0055, 0.018, g2b(sx * 0.046, gy, 0.052), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    b.add_hex_bolt("BottomLoopPin", 0.007, 0.052, g2b(0.0, -0.242, 0.0), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_crane_pendant.glb"), "CranePendant", cube_size=0.30)


# ==============================================================================
# 13. soviet_banner_gooseneck_lamp.glb
#     Wall rosette back flush Z=0.0, Y=0.0 -> arches out to Z=+1.08 aimed back toward banner (-Z)
# ==============================================================================
def build_banner_gooseneck_lamp():
    b = CADBuilder("SovietBannerGooseneckLamp")
    m = standard_mats(b)

    # Heavy circular cast-iron wall rosette flange (flush Z=0) + 6 lag bolts + stepped conduit hub & union nut
    b.add_cyl("WallRosetteFlange", 0.088, 0.024, g2b(0.0, 0.0, 0.012), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
    b.add_cyl("WallHubStep", 0.046, 0.045, g2b(0.0, 0.0, 0.036), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("WallUnionNut", 0.034, 0.026, g2b(0.0, 0.0, 0.068), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8)
    for bi in range(6):
        ba = 2.0 * math.pi * bi / 6.0
        b.add_hex_bolt(f"RosetteBolt_{bi}", 0.0085, 0.014, g2b(math.cos(ba) * 0.066, math.sin(ba) * 0.066, 0.026), m["brass"])

    # Smooth swept gooseneck conduit pipe arching out in +Z to (0.0, -0.04, 1.08) + stiffening collar
    neck_pts = []
    for ni in range(25):
        t = ni / 24.0
        nz = 0.06 + t * 1.02
        ny = math.sin(t * math.pi) * 0.38 - t * 0.04
        neck_pts.append(g2b(0.0, ny, nz))
    b.add_swept_tube("GooseneckPipe", neck_pts, 0.020, m["forged_steel"], sides=16)
    # Intermediate pipe stiffening collars, bolts, head-knuckle cooling fins & ventilated socket bell
    for t_c in (0.30, 0.55, 0.80):
        cz = 0.06 + t_c * 1.02
        cy = math.sin(t_c * math.pi) * 0.38 - t_c * 0.04
        b.add_cyl(f"NeckCollar_{int(t_c*100)}", 0.027, 0.028, g2b(0.0, cy, cz), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_hex_bolt(f"CollarBoltL_{int(t_c*100)}", 0.0045, 0.010, g2b(-0.028, cy, cz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"CollarBoltR_{int(t_c*100)}", 0.0045, 0.010, g2b(0.028, cy, cz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Aimed shade assembly pivot at tip (0, -0.04, 1.08) pointing diagonally down & back toward banner (-Z, -Y)
    aim_piv = b.make_pivot("LampShadePivot", g2b(0.0, -0.04, 1.08), bl_rot=rot_g2b(-54.0, 0.0, 0.0))
    # Socket neck & vented cast-iron head cap w/ 12 radial cooling fins
    b.add_cyl("HeadKnuckle", 0.032, 0.052, g2b(0.0, 0.0, 0.032), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20, parent=aim_piv)
    for fi in range(12):
        fa = 2.0 * math.pi * fi / 12.0
        b.add_box(f"HeadCoolingFin_{fi}", (0.005, 0.014, 0.042), g2b(math.cos(fa) * 0.036, math.sin(fa) * 0.036, 0.028), m["forged_steel"], rot=rot_g2b(0.0, 0.0, math.degrees(fa)), parent=aim_piv, bevel=0.0004)
    b.add_cyl("PorcelainCap", 0.038, 0.042, g2b(0.0, 0.0, -0.005), m["porcelain_white"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22, parent=aim_piv)

    # Spun flared Soviet green-enamel industrial shade (outer + white inner reflector) + 8 shade cap rivets + rim clips
    b.add_cone("EnamelShadeOuter", 0.042, 0.125, 0.115, g2b(0.0, 0.0, -0.068), m["enamel_shade_green"], rot=(-math.pi * 0.5, 0.0, 0.0), verts=32, parent=aim_piv, bevel=0.001)
    b.add_tube_ring("ShadeRolledRim", 0.130, 0.118, 0.012, g2b(0.0, 0.0, -0.126), m["enamel_shade_green"], rot=(math.pi * 0.5, 0.0, 0.0), segs=32, parent=aim_piv)
    b.add_cone("ShadeWhiteReflector", 0.036, 0.116, 0.098, g2b(0.0, 0.0, -0.074), m["porcelain_white"], rot=(-math.pi * 0.5, 0.0, 0.0), verts=28, parent=aim_piv, bevel=0.0)
    b.add_sphere("WarmTungstenBulb", 0.042, g2b(0.0, 0.0, -0.102), m["lamp_bulb"], segs=20, rings=12, parent=aim_piv)
    for si in range(8):
        sa = 2.0 * math.pi * si / 8.0
        b.add_hex_bolt(f"ShadeTopRivet_{si}", 0.004, 0.007, g2b(math.cos(sa) * 0.046, math.sin(sa) * 0.046, -0.018), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), parent=aim_piv)
        b.add_box(f"CageRimClip_{si}", (0.012, 0.012, 0.014), g2b(math.cos(sa) * 0.128, math.sin(sa) * 0.128, -0.127), m["forged_steel"], rot=rot_g2b(0.0, 0.0, math.degrees(sa)), parent=aim_piv)

    # 8-Rib protective wire guard cage + 3 retention hoops + thumbscrew clamp
    b.add_torus("CageCollarRing", 0.126, 0.0045, g2b(0.0, 0.0, -0.128), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=8, parent=aim_piv)
    b.add_torus("CageMidRing", 0.098, 0.004, g2b(0.0, 0.0, -0.168), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=24, minor_segs=8, parent=aim_piv)
    b.add_torus("CageTipRing", 0.038, 0.004, g2b(0.0, 0.0, -0.205), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=18, minor_segs=8, parent=aim_piv)
    for ri in range(8):
        ra = 2.0 * math.pi * ri / 8.0
        dx, dy = math.cos(ra), math.sin(ra)
        rpts = [
            g2b(dx * 0.124, dy * 0.124, -0.128),
            g2b(dx * 0.098, dy * 0.098, -0.168),
            g2b(dx * 0.038, dy * 0.038, -0.205),
        ]
        b.add_swept_tube(f"CageGuardRib_{ri}", rpts, 0.0038, m["forged_steel"], sides=8, parent=aim_piv)
    b.add_cyl("CageThumbLatch", 0.008, 0.024, g2b(0.132, 0.0, -0.128), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=10, parent=aim_piv)
    for ri in range(6):
        ra = 2.0 * math.pi * ri / 6.0
        b.add_cyl(f"RosetteWasher_{ri}", 0.014, 0.005, g2b(math.cos(ra) * 0.066, math.sin(ra) * 0.066, 0.022), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
        b.add_box(f"RosetteGussetRib_{ri}", (0.012, 0.036, 0.024), g2b(math.cos(ra + math.pi / 6.0) * 0.054, math.sin(ra + math.pi / 6.0) * 0.054, 0.032), m["cast_iron"], rot=rot_g2b(0.0, 0.0, math.degrees(ra + math.pi / 6.0)), bevel=0.0006)
    for wi in range(8):
        wa = 2.0 * math.pi * wi / 8.0
        b.add_cyl(f"CageSpotWeldBead_{wi}", 0.004, 0.010, g2b(math.cos(wa) * 0.098, math.sin(wa) * 0.098, -0.168), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8, parent=aim_piv)
    b.add_cyl("RosetteConduitBoot", 0.028, 0.022, g2b(0.0, 0.0, 0.086), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_hex_bolt("SocketLockNut", 0.026, 0.016, g2b(0.0, 0.0, 0.060), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), parent=aim_piv)

    return b.finalize_and_export(os.path.join(OUT_DIR, "soviet_banner_gooseneck_lamp.glb"), "BannerLamp", cube_size=0.45)


def main():
    builders = [
        build_fire_hydrant_pk4,
        build_rzb04_sensor_pillar,
        build_rzb04_arch_header,
        build_fire_pull_station,
        build_interlock_cabinet_shlyuz,
        build_radiation_safety_board,
        build_hand_truck_valve,
        build_analog_wall_clock,
        build_wall_coiled_hose,
        build_lsp_fluorescent_lamp,
        build_inspection_hatch_kit,
        build_crane_pendant,
        build_banner_gooseneck_lamp,
    ]
    results = []
    for fn in builders:
        res = fn()
        results.append(res)
    print(f"[FORGE-BATCH5] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
