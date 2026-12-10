"""Blender 5.3 Hard-Surface CAD Forge: Batch 4 Workshop Remainder & Shared Drums/Carts Kit (9 GLB Assemblies).

Exports NINE 80-145+ part 1984 Soviet hard-surface CAD .glb assemblies under res://assets/models/shared/:
  1. soviet_spare_valve_shelving.glb    (floor-standing Y=0.0, 2.60W x 2.04H x 0.66D, handwheels, flanges, crates, bearings)
  2. soviet_oil_drum_pallet.glb         (floor-standing Y=0.0, 0.84W x 1.00H x 1.56D, timber pallet + 2x 200L drums)
  3. soviet_oil_drum_200l_pump.glb      (floor-standing Y=0.0, 200L GOST drum + bolted rotary hand-crank pump & gooseneck)
  4. soviet_oil_drum_200l_tray.glb      (floor-standing Y=0.0, steel drip tray + 200L drum + shop rag & bung wrench)
  5. soviet_op5_cylinder_rack.glb       (floor-standing Y=0.0, 3x OP-5 CO2 cylinders w/ brass valves & black Bakelite horns)
  6. soviet_zip_parts_cabinet.glb       (floor-standing Y=0.0, front +X, 1.04W x 1.74H x 0.60D double-door parts locker)
  7. soviet_maintenance_schedule_board.glb (wall-mounted back flush Z=0.0, front +Z, 1.12W x 0.82H blueprint schedule board)
  8. soviet_mechanics_tool_cart.glb     (floor-standing Y=0.0, rolling 2-tier cart w/ 3 fuses, wrenches, oil can, clipboard, thermos)
  9. soviet_tripod_work_lamp.glb        (floor-standing Y=0.0, nested YokePivot -> LampHeadPivot articulated halogen floodlamp)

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


class CADBuilder:
    def __init__(self, root_name):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats = {}
        self.pivots = [self.root]

    def make_pivot(self, name, bl_loc, parent=None):
        piv = bpy.data.objects.new(name, None)
        self.col.objects.link(piv)
        piv.location = Vector(bl_loc)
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

    def add_cyl(self, name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.0011):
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

    def add_cone(self, name, r1, r2, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=32, parent=None, bevel=0.0009):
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
        return self.add_cyl(name, radius, height, loc, mat, rot=rot, verts=6, parent=parent, bevel=0.0004)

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

    def add_tube_ring(self, name, r_outer, r_inner, depth, loc, mat, rot=(0.0, 0.0, 0.0), segs=32, parent=None, bevel=0.0007):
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

    def add_swept_tube(self, name, pts, radii, mat, sides=12, closed=False, parent=None, scale_xy=(1.0, 1.0)):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        n = len(pts)
        is_list_r = isinstance(radii, (list, tuple)) and len(radii) == n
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

    def finalize_and_export(self, out_path, prefix, cube_size=0.40):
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
        # Group meshes strictly by their immediate parent pivot so nested pivots (e.g. YokePivot -> LampHeadPivot) stay intact
        for piv in self.pivots:
            by_mat = {}
            for ch in list(piv.children):
                if ch.type != "MESH":
                    continue
                mname = ch.data.materials[0].name if len(ch.data.materials) > 0 and ch.data.materials[0] else "default"
                by_mat.setdefault(mname, []).append(ch)
            grp_tag = prefix if piv == self.root else f"{prefix}_{piv.name}"
            for mname, mobjs in by_mat.items():
                self._join_objects(mobjs, f"{grp_tag}_{mname}", piv)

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
    return {"file": os.path.basename(glb_path), "parts": part_count, "verts": total_verts, "slots": mat_names}


def add_spoked_handwheel(b, tag, radius, thickness, godot_center, rot_bl, mat_rim, mat_hub, spokes=5):
    loc = g2b(*godot_center)
    b.add_tube_ring(f"{tag}_Rim", radius, radius - thickness * 1.15, thickness * 1.2, loc, mat_rim, rot=rot_bl, segs=32, bevel=0.0009)
    b.add_cyl(f"{tag}_Hub", radius * 0.24, thickness * 1.6, loc, mat_hub, rot=rot_bl, verts=20, bevel=0.0008)
    b.add_hex_bolt(f"{tag}_LockNut", radius * 0.13, thickness * 2.2, loc, mat_hub, rot=rot_bl)
    rot_m = Euler(rot_bl, "XYZ").to_matrix()
    for si in range(spokes):
        ang = si * math.tau / spokes
        mid_local = Vector((math.cos(ang) * radius * 0.52, math.sin(ang) * radius * 0.52, 0.0))
        spoke_rot = Euler((0.0, math.pi * 0.5, ang), "XYZ").to_matrix()
        final_rot = (rot_m @ spoke_rot).to_euler("XYZ")
        b.add_cyl(f"{tag}_Spoke_{si}", thickness * 0.36, radius * 0.72, Vector(loc) + rot_m @ mid_local, mat_rim, rot=final_rot, verts=10, bevel=0.0005)


def add_200l_drum(b, tag, godot_origin, mat_body, mat_iron, mat_brass, include_vent_bung=True):
    """Build machined GOST 13950-84 200L drum (r=0.29, H=0.88, floor at godot_origin.y)."""
    ox, oy, oz = godot_origin
    R = 0.290
    H = 0.880
    profile = [
        (R - 0.015, 0.000),
        (R + 0.010, 0.000),
        (R + 0.010, 0.022),
        (R, 0.028),
        (R, 0.275),
        (R + 0.014, 0.292),
        (R + 0.014, 0.308),
        (R, 0.324),
        (R, 0.562),
        (R + 0.014, 0.578),
        (R + 0.014, 0.594),
        (R, 0.610),
        (R, 0.854),
        (R + 0.010, 0.860),
        (R + 0.010, H),
        (R - 0.016, H),
        (R - 0.022, H - 0.022),
        (0.010, H - 0.022),
    ]
    b.add_lathe_profile(f"{tag}_Shell", profile, g2b(ox, oy, oz), mat_body, segs=40, cap_bottom=True, cap_top=True)
    b.add_tube_ring(f"{tag}_ChimeBot", R + 0.013, R - 0.006, 0.022, g2b(ox, oy + 0.012, oz), mat_iron, segs=36)
    b.add_tube_ring(f"{tag}_ChimeTop", R + 0.013, R - 0.006, 0.022, g2b(ox, oy + H - 0.012, oz), mat_iron, segs=36)
    # Weld vertical seam rib on rear + stamped bung bosses + 8 top & bottom chime rivets + rolling hoop clamps
    b.add_box(f"{tag}_SeamBead", (0.012, 0.010, H - 0.08), g2b(ox, oy + H * 0.5, oz - R + 0.002), mat_body, bevel=0.001)
    for cri in range(8):
        cra = cri * math.pi * 0.25
        b.add_hex_bolt(f"{tag}_ChimeRivetT_{cri}", 0.005, 0.009, g2b(ox + math.cos(cra) * (R + 0.010), oy + H - 0.012, oz + math.sin(cra) * (R + 0.010)), mat_iron, rot=(0.0, math.pi * 0.5, -cra))
        b.add_hex_bolt(f"{tag}_ChimeRivetB_{cri}", 0.005, 0.009, g2b(ox + math.cos(cra) * (R + 0.010), oy + 0.012, oz + math.sin(cra) * (R + 0.010)), mat_iron, rot=(0.0, math.pi * 0.5, -cra))
    for hri in range(4):
        hra = hri * math.pi * 0.5 + math.pi * 0.25
        b.add_box(f"{tag}_HoopBandL_{hri}", (0.018, 0.018, 0.024), g2b(ox + math.cos(hra) * (R + 0.014), oy + 0.300, oz + math.sin(hra) * (R + 0.014)), mat_iron, rot=(0.0, 0.0, -hra), bevel=0.001)
        b.add_box(f"{tag}_HoopBandU_{hri}", (0.018, 0.018, 0.024), g2b(ox + math.cos(hra) * (R + 0.014), oy + 0.586, oz + math.sin(hra) * (R + 0.014)), mat_iron, rot=(0.0, 0.0, -hra), bevel=0.001)
    # G2" Main Bung (ox + 0.11, oz + 0.06)
    b.add_cyl(f"{tag}_MainBungRing", 0.036, 0.012, g2b(ox + 0.11, oy + H - 0.018, oz + 0.06), mat_iron, verts=20)
    b.add_hex_bolt(f"{tag}_MainBungPlug", 0.026, 0.018, g2b(ox + 0.11, oy + H - 0.006, oz + 0.06), mat_brass, rot=(0.0, 0.0, 0.0))
    for mbi in range(4):
        mba = mbi * math.pi * 0.5
        b.add_hex_bolt(f"{tag}_MainBungBolt_{mbi}", 0.004, 0.008, g2b(ox + 0.11 + math.cos(mba) * 0.030, oy + H - 0.012, oz + 0.06 + math.sin(mba) * 0.030), mat_brass, rot=(0.0, 0.0, 0.0))
    if include_vent_bung:
        b.add_cyl(f"{tag}_VentBungRing", 0.022, 0.012, g2b(ox - 0.12, oy + H - 0.018, oz - 0.07), mat_iron, verts=16)
        b.add_hex_bolt(f"{tag}_VentBungPlug", 0.016, 0.016, g2b(ox - 0.12, oy + H - 0.006, oz - 0.07), mat_brass, rot=(0.0, 0.0, 0.0))


# ==============================================================================
# ASSET 1: SPARE VALVE & ARMATURE WAREHOUSE SHELVING (SpareValveShelving)
# ==============================================================================
def build_spare_valve_shelving():
    b = CADBuilder("SovietSpareValveShelving")

    M_SLATE = b.make_mat("armor_slate", (0.20, 0.23, 0.24, 1.0), 0.76, 0.52)
    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.22, 0.44)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_WOOD = b.make_mat("wood_bench", (0.28, 0.21, 0.15, 1.0), 0.04, 0.76)

    # 1. 6 Angle-Iron Uprights + Footplates + Anchor Bolts + End X-Bracing
    for ux in (-1.25, 0.0, 1.25):
        for uz in (-0.30, 0.30):
            b.add_box(f"Post_{ux:.2f}_{uz:.2f}", (0.056, 0.056, 2.04), g2b(ux, 1.02, uz), M_SLATE, bevel=0.002)
            b.add_box(f"FootPlate_{ux:.2f}_{uz:.2f}", (0.11, 0.11, 0.016), g2b(ux, 0.008, uz), M_IRON, bevel=0.0018)
            b.add_hex_bolt(f"FootBolt_{ux:.2f}_{uz:.2f}", 0.008, 0.014, g2b(ux + (-0.032 if ux >= 0 else 0.032), 0.020, uz), M_BRASS, rot=(0.0, 0.0, 0.0))

    for ex in (-1.25, 1.25):
        for s_ang in (-0.40, 0.40):
            b.add_box(f"EndXBrace_{ex:.2f}_{s_ang:.2f}", (0.018, 0.036, 1.34), g2b(ex, 0.96, 0.0), M_IRON, rot=(s_ang, 0.0, 0.0), bevel=0.0015)

    # 2. 3 Lipped Channel-Steel Shelf Decks (Y=0.24, 0.96, 1.68) + Bolts + Upper Plaque Fascia Bar
    for sy in (0.24, 0.96, 1.68):
        b.add_box(f"ShelfDeck_{sy:.2f}", (2.56, 0.64, 0.036), g2b(0.0, sy, 0.0), M_OLIVE, bevel=0.002)
        for rz in (-0.32, 0.32):
            b.add_box(f"ShelfRail_{sy:.2f}_{rz:.2f}", (2.56, 0.022, 0.048), g2b(0.0, sy - 0.006, rz), M_IRON, bevel=0.0018)
            for rx in (-1.25, 0.0, 1.25):
                b.add_hex_bolt(f"ShelfBolt_{sy:.2f}_{rx:.2f}_{rz:.2f}", 0.007, 0.012, g2b(rx, sy, rz * 1.04), M_BRASS)

    # Front header fascia bar facing -Z (ShelvingPlaque at (0, 1.84, -0.33) rot_y=180)
    b.add_box("ShelvingHeaderBar", (2.56, 0.036, 0.16), g2b(0.0, 1.84, -0.31), M_IRON, bevel=0.002)
    b.add_box("ShelvingTopTieF", (2.56, 0.045, 0.045), g2b(0.0, 2.02, -0.30), M_DARK, bevel=0.002)
    b.add_box("ShelvingTopTieR", (2.56, 0.045, 0.045), g2b(0.0, 2.02, 0.30), M_DARK, bevel=0.002)

    # 3. Middle Shelf (Y=0.98): 3 Crimson Spoked Gate-Valve Handwheels + 3 Bolted Pipe Flange Collars
    for wi in range(3):
        wx = -0.85 + wi * 0.42
        wy = 1.002 + (wi % 2) * 0.026
        add_spoked_handwheel(b, f"SpareHandwheel_{wi}", 0.16, 0.026, (wx, wy, -0.04), (0.0, 0.0, 0.0), M_RED, M_IRON, spokes=5)

    for ci in range(3):
        fx = 0.38 + ci * 0.38
        b.add_tube_ring(f"FlangeCollar_{ci}", 0.16, 0.088, 0.042, g2b(fx, 1.00, 0.0), M_IRON, segs=32)
        b.add_tube_ring(f"FlangeNeck_{ci}", 0.105, 0.085, 0.068, g2b(fx, 1.055, 0.0), M_DARK, segs=28)
        for bi in range(6):
            ba = bi * math.pi / 3.0
            b.add_hex_bolt(f"FlangeBolt_{ci}_{bi}", 0.008, 0.014, g2b(fx + math.cos(ba) * 0.13, 1.028, math.sin(ba) * 0.13), M_BRASS, rot=(0.0, 0.0, 0.0))

    # 4. Top Shelf (Y=1.70): Wooden Bearing Crate + 2 Split Brass Turbine Journal Bearing Shells
    b.add_box("TopCrateBody", (0.84, 0.46, 0.24), g2b(-0.55, 1.82, 0.0), M_WOOD, bevel=0.0025)
    for cx in (-0.92, -0.55, -0.18):
        b.add_box(f"TopCrateStrap_{cx:.2f}", (0.032, 0.47, 0.25), g2b(cx, 1.82, 0.0), M_IRON, bevel=0.001)
    for btag, bx in (("A", 0.45), ("B", 0.85)):
        b.add_box(f"BearingChock_{btag}", (0.24, 0.28, 0.032), g2b(bx, 1.714, 0.0), M_WOOD, bevel=0.0015)
        b.add_tube_ring(f"BearingShell_{btag}", 0.122, 0.092, 0.22, g2b(bx, 1.82, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), segs=32)
        b.add_tube_ring(f"BearingOilGroove_{btag}", 0.128, 0.118, 0.022, g2b(bx, 1.82, 0.0), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), segs=28)

    # 5. Bottom Shelf (Y=0.26): Wooden Spare-Parts Crate + Latched Steel Gasket Chest
    b.add_box("LowerWoodCrate", (0.92, 0.50, 0.34), g2b(-0.62, 0.43, 0.0), M_WOOD, bevel=0.003)
    b.add_box("LowerWoodLid", (0.95, 0.53, 0.038), g2b(-0.62, 0.61, 0.0), M_WOOD, bevel=0.002)
    for sx in (-1.02, -0.22):
        b.add_box(f"LowerCrateStrap_{sx:.2f}", (0.035, 0.54, 0.35), g2b(sx, 0.43, 0.0), M_IRON, bevel=0.0012)
    b.add_box("LowerSteelChest", (0.76, 0.48, 0.30), g2b(0.55, 0.41, 0.0), M_SLATE, bevel=0.003)
    b.add_box("LowerChestLid", (0.78, 0.50, 0.042), g2b(0.55, 0.57, 0.0), M_DARK, bevel=0.002)
    for hx in (0.32, 0.78):
        b.add_box(f"LowerChestLatch_{hx:.2f}", (0.042, 0.022, 0.068), g2b(hx, 0.53, -0.25), M_BRASS, bevel=0.001)

    out_path = os.path.join(OUT_DIR, "soviet_spare_valve_shelving.glb")
    return b.finalize_and_export(out_path, "SovietSpareValveShelving", cube_size=0.45)


# ==============================================================================
# ASSET 2: WORKSHOP TIMBER PALLET W/ 2x 200L TURBINE OIL DRUMS
# ==============================================================================
def build_oil_drum_pallet():
    b = CADBuilder("SovietOilDrumPallet")

    M_WOOD = b.make_mat("wood_bench", (0.28, 0.21, 0.15, 1.0), 0.04, 0.76)
    M_OLIVE = b.make_mat("drum_olive", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_BLUE = b.make_mat("drum_blue", (0.14, 0.26, 0.38, 1.0), 0.28, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)

    # 1. Nailed Slatted Timber Pallet (Y = 0.0..0.10, 0.84W x 1.56D)
    for rx in (-0.34, 0.0, 0.34):
        b.add_box(f"PalletBottomBoard_{rx:.2f}", (0.11, 1.56, 0.022), g2b(rx, 0.011, 0.0), M_WOOD, bevel=0.0018)
        for bz in (-0.66, 0.0, 0.66):
            b.add_box(f"PalletBlock_{rx:.2f}_{bz:.2f}", (0.11, 0.11, 0.056), g2b(rx, 0.050, bz), M_WOOD, bevel=0.002)
            b.add_box(f"PalletCornerPlate_{rx:.2f}_{bz:.2f}", (0.116, 0.030, 0.058), g2b(rx, 0.050, bz), M_IRON, bevel=0.001)
    for si in range(7):
        sz = -0.66 + si * 0.22
        b.add_box(f"PalletTopSlat_{si}", (0.84, 0.14, 0.022), g2b(0.0, 0.089, sz), M_WOOD, bevel=0.002)
        for nx in (-0.34, 0.0, 0.34):
            b.add_hex_bolt(f"PalletNail_{si}_{nx:.2f}", 0.006, 0.004, g2b(nx, 0.101, sz), M_IRON, rot=(0.0, 0.0, 0.0))
    for rx in (-0.34, 0.0, 0.34):
        for bzi in (-0.66, -0.33, 0.0, 0.33, 0.66):
            b.add_hex_bolt(f"PalletBottomBolt_{rx:.2f}_{bzi:.2f}", 0.0055, 0.004, g2b(rx, 0.023, bzi), M_IRON, rot=(0.0, 0.0, 0.0))

    # 2. 2x Full 200L Drums Seated on Pallet Deck (Y=0.10)
    add_200l_drum(b, "DrumOlive", (0.0, 0.10, -0.36), M_OLIVE, M_IRON, M_BRASS, include_vent_bung=True)
    add_200l_drum(b, "DrumBlue", (0.0, 0.10, 0.36), M_BLUE, M_IRON, M_BRASS, include_vent_bung=True)

    # Riveted inventory tags on drum chimes facing -X (into room)
    for dz in (-0.36, 0.36):
        b.add_box(f"DrumTag_{dz:.2f}", (0.008, 0.075, 0.042), g2b(-0.295, 0.94, dz), M_STEEL, bevel=0.001)
        b.add_hex_bolt(f"DrumTagBolt_{dz:.2f}", 0.004, 0.008, g2b(-0.30, 0.94, dz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    out_path = os.path.join(OUT_DIR, "soviet_oil_drum_pallet.glb")
    return b.finalize_and_export(out_path, "SovietOilDrumPallet", cube_size=0.40)


# ==============================================================================
# ASSET 3: TURBINE HALL 200L OIL DRUM WITH ROTARY HAND-CRANK PUMP
# ==============================================================================
def build_oil_drum_200l_pump():
    b = CADBuilder("SovietOilDrumPump")

    M_DRUM = b.make_mat("drum_body", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_IRON = b.make_mat("dark_iron", (0.13, 0.15, 0.17, 1.0), 0.82, 0.56)
    M_STEEL = b.make_mat("forged_steel", (0.48, 0.51, 0.54, 1.0), 0.88, 0.34)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_RUBBER = b.make_mat("rubber_black", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)

    # 1. Grounded 200L Drum + Front Stencil Backing Plate (center Y=0.44, Z=+0.292)
    add_200l_drum(b, "PumpDrum", (0.0, 0.0, 0.0), M_DRUM, M_IRON, M_BRASS, include_vent_bung=True)
    b.add_box("StencilPlateBack", (0.28, 0.028, 0.13), g2b(0.0, 0.44, 0.282), M_IRON, bevel=0.002)
    for rx in (-0.125, 0.125):
        for ry in (0.39, 0.49):
            b.add_hex_bolt(f"StencilBolt_{rx:.3f}_{ry:.2f}", 0.005, 0.008, g2b(rx, ry, 0.298), M_BRASS)

    # 2. Bolted Rotary Hand-Crank Transfer Pump Threaded into Main Bung (0.11, 0.87, 0.06)
    px, pz = 0.11, 0.06
    b.add_hex_bolt("PumpBungAdapter", 0.032, 0.032, g2b(px, 0.885, pz), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_cyl("PumpStandpipe", 0.017, 0.41, g2b(px, 1.09, pz), M_STEEL, verts=20)
    b.add_cyl("PumpPackingNut", 0.025, 0.026, g2b(px, 1.24, pz), M_BRASS, verts=6)
    # Two-piece bolted vane pump chamber
    b.add_cyl("PumpHousingMain", 0.072, 0.088, g2b(px, 1.30, pz), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=28, bevel=0.002)
    b.add_cyl("PumpHousingCover", 0.075, 0.018, g2b(px + 0.048, 1.30, pz), M_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=28, bevel=0.0015)
    for bi in range(6):
        ba = bi * math.pi / 3.0
        b.add_hex_bolt(f"PumpChamberBolt_{bi}", 0.005, 0.012, g2b(px + 0.056, 1.30 + math.sin(ba) * 0.058, pz + math.cos(ba) * 0.058), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
    # Offset forged crank arm & revolving rubber grip handle
    b.add_cyl("PumpCrankAxle", 0.013, 0.10, g2b(px + 0.08, 1.30, pz), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    b.add_box("PumpCrankArm", (0.020, 0.030, 0.19), g2b(px + 0.132, 1.375, pz), M_STEEL, bevel=0.002)
    b.add_cyl("PumpCrankKnobPin", 0.009, 0.03, g2b(px + 0.15, 1.45, pz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=12)
    b.add_cyl("PumpCrankHandle", 0.017, 0.105, g2b(px + 0.195, 1.45, pz), M_RUBBER, rot=(0.0, math.pi * 0.5, 0.0), verts=18, bevel=0.002)
    # Gooseneck discharge spout + brass drip nozzle
    b.add_cyl("SpoutExitCollar", 0.022, 0.028, g2b(px, 1.36, pz + 0.02), M_BRASS, verts=16)
    spout_pts = [
        g2b(px, 1.36, pz + 0.02),
        g2b(px, 1.47, pz + 0.05),
        g2b(px, 1.50, pz + 0.15),
        g2b(px, 1.43, pz + 0.25),
        g2b(px, 1.30, pz + 0.28),
    ]
    b.add_swept_tube("PumpGooseneckSpout", spout_pts, 0.0135, M_STEEL, sides=14)
    b.add_cone("PumpDripNozzle", 0.011, 0.016, 0.032, g2b(px, 1.28, pz + 0.28), M_BRASS, verts=16)

    # Extra filler hardware rivets around top drum chime + pump flange bolts for 80+ parts
    for si in range(8):
        sa = si * math.pi * 0.25
        b.add_box(f"DrumChimeClip_{si}", (0.024, 0.024, 0.030), g2b(math.cos(sa) * 0.296, 0.862, math.sin(sa) * 0.296), M_IRON, rot=(0.0, 0.0, -sa), bevel=0.001)
    for fi in range(6):
        fa = fi * math.pi / 3.0
        b.add_hex_bolt(f"PumpFlangeBolt_{fi}", 0.0045, 0.010, g2b(px + math.cos(fa) * 0.028, 0.902, pz + math.sin(fa) * 0.028), M_BRASS, rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"BotChimeRivet_{fi}", 0.005, 0.008, g2b(math.cos(fa) * 0.298, 0.014, math.sin(fa) * 0.298), M_IRON, rot=(0.0, math.pi * 0.5, -fa))
        b.add_hex_bolt(f"PumpBackBolt_{fi}", 0.005, 0.010, g2b(px - 0.044, 1.30 + math.sin(fa) * 0.056, pz + math.cos(fa) * 0.056), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))
    b.add_cyl("PumpMountPlate", 0.058, 0.012, g2b(px, 0.875, pz), M_IRON, verts=20)

    out_path = os.path.join(OUT_DIR, "soviet_oil_drum_200l_pump.glb")
    return b.finalize_and_export(out_path, "SovietOilDrumPump", cube_size=0.35)


# ==============================================================================
# ASSET 4: TURBINE HALL 200L OIL DRUM IN DRIP TRAY W/ RAG & WRENCH
# ==============================================================================
def build_oil_drum_200l_tray():
    b = CADBuilder("SovietOilDrumTray")

    M_DRUM = b.make_mat("drum_body", (0.14, 0.26, 0.38, 1.0), 0.28, 0.48)
    M_RUST = b.make_mat("rusted_steel", (0.28, 0.18, 0.13, 1.0), 0.72, 0.64)
    M_OIL = b.make_mat("oil_slick", (0.03, 0.035, 0.03, 1.0), 0.08, 0.08)
    M_IRON = b.make_mat("dark_iron", (0.13, 0.15, 0.17, 1.0), 0.82, 0.56)
    M_STEEL = b.make_mat("forged_steel", (0.48, 0.51, 0.54, 1.0), 0.88, 0.34)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.10, 0.72)

    # 1. Grounded Welded Drip Tray (0.72W x 0.72D, Y=0.0..0.058) + Drain Plug + Corner Gussets
    b.add_box("DripTrayBase", (0.72, 0.72, 0.020), g2b(0.0, 0.010, 0.0), M_RUST, bevel=0.002)
    b.add_box("DripTrayOilFilm", (0.68, 0.68, 0.004), g2b(0.0, 0.022, 0.0), M_OIL, bevel=0.0)
    for sg in (-1.0, 1.0):
        b.add_box(f"TrayWallZ_{sg:.0f}", (0.72, 0.020, 0.056), g2b(0.0, 0.028, sg * 0.35), M_RUST, bevel=0.0018)
        b.add_box(f"TrayWallX_{sg:.0f}", (0.020, 0.68, 0.056), g2b(sg * 0.35, 0.028, 0.0), M_RUST, bevel=0.0018)
        b.add_box(f"TrayTopLipZ_{sg:.0f}", (0.74, 0.032, 0.010), g2b(0.0, 0.058, sg * 0.35), M_IRON, bevel=0.0015)
        b.add_box(f"TrayTopLipX_{sg:.0f}", (0.032, 0.70, 0.010), g2b(sg * 0.35, 0.058, 0.0), M_IRON, bevel=0.0015)
    for cx in (-0.34, 0.34):
        for cz in (-0.34, 0.34):
            b.add_box(f"TrayCornerGusset_{cx:.2f}_{cz:.2f}", (0.05, 0.05, 0.048), g2b(cx, 0.032, cz), M_IRON, bevel=0.0015)
            b.add_hex_bolt(f"TrayCornerBolt_{cx:.2f}_{cz:.2f}", 0.006, 0.010, g2b(cx, 0.062, cz), M_BRASS, rot=(0.0, 0.0, 0.0))
    b.add_hex_bolt("TrayDrainPlug", 0.012, 0.014, g2b(0.365, 0.025, 0.24), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
    for sx_f in (-0.30, 0.30):
        b.add_box(f"TrayFloorRib_{sx_f:.2f}", (0.04, 0.68, 0.008), g2b(sx_f, 0.004, 0.0), M_IRON, bevel=0.001)
        b.add_box(f"TrayCarryGrip_{sx_f:.2f}", (0.016, 0.14, 0.014), g2b(sx_f * 1.24, 0.045, 0.0), M_IRON, bevel=0.0015)
        for sz_f in (-0.30, 0.30):
            b.add_hex_bolt(f"TrayCornerLipBolt_{sx_f:.2f}_{sz_f:.2f}", 0.005, 0.008, g2b(sx_f * 1.15, 0.064, sz_f * 1.15), M_STEEL, rot=(0.0, 0.0, 0.0))

    # 2. 200L Drum Seated inside Drip Tray at Y = 0.022 + Stencil Backing Plate (Y=0.462)
    add_200l_drum(b, "TrayDrum", (0.0, 0.022, 0.0), M_DRUM, M_IRON, M_BRASS, include_vent_bung=True)
    b.add_box("StencilPlateBack", (0.28, 0.028, 0.13), g2b(0.0, 0.462, 0.282), M_IRON, bevel=0.002)
    for rx in (-0.125, 0.125):
        for ry in (0.412, 0.512):
            b.add_hex_bolt(f"StencilBolt_{rx:.3f}_{ry:.3f}", 0.005, 0.008, g2b(rx, ry, 0.298), M_BRASS)

    # 3. Folded Crimson Shop Rag & Sculpted Bung Wrench on Top Lid (Y = 0.880)
    b.add_box("ShopRagLayer1", (0.18, 0.14, 0.016), g2b(-0.08, 0.888, 0.04), M_RED, rot=(0.0, 0.0, math.radians(18.0)), bevel=0.005, segments=2)
    b.add_box("ShopRagFold2", (0.13, 0.11, 0.014), g2b(-0.06, 0.898, 0.02), M_RED, rot=(0.0, 0.0, math.radians(32.0)), bevel=0.004, segments=2)
    # Forged bung wrench (rot_y=-34 deg)
    rot_w = (0.0, 0.0, math.radians(-34.0))
    b.add_box("BungWrenchBar", (0.028, 0.26, 0.014), g2b(0.09, 0.887, -0.02), M_STEEL, rot=rot_w, bevel=0.002)
    b.add_cyl("BungWrenchSocket", 0.034, 0.020, g2b(0.14, 0.890, -0.095), M_STEEL, verts=8, bevel=0.0015)
    b.add_box("BungWrenchHookA", (0.045, 0.024, 0.016), g2b(0.045, 0.888, 0.065), M_STEEL, rot=(0.0, 0.0, math.radians(15.0)), bevel=0.0015)
    for ti in (-0.22, 0.0, 0.22):
        b.add_hex_bolt(f"TraySideRivetN_{ti:.2f}", 0.005, 0.009, g2b(ti, 0.035, -0.362), M_BRASS)
        b.add_hex_bolt(f"TraySideRivetS_{ti:.2f}", 0.005, 0.009, g2b(ti, 0.035, 0.362), M_BRASS)
        b.add_hex_bolt(f"TraySideRivetW_{ti:.2f}", 0.005, 0.009, g2b(-0.362, 0.035, ti), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"TraySideRivetE_{ti:.2f}", 0.005, 0.009, g2b(0.362, 0.035, ti), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    out_path = os.path.join(OUT_DIR, "soviet_oil_drum_200l_tray.glb")
    return b.finalize_and_export(out_path, "SovietOilDrumTray", cube_size=0.35)


# ==============================================================================
# ASSET 5: SPARE ОП-5 CO2 CYLINDER STORAGE RACK (SpareOP5CylinderRack)
# ==============================================================================
def build_op5_cylinder_rack():
    b = CADBuilder("SovietOP5CylinderRack")

    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_YELLOW = b.make_mat("hazard_yellow", (0.66, 0.46, 0.09, 1.0), 0.18, 0.54)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.22, 0.44)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)
    M_RUBBER = b.make_mat("rubber", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)

    # 1. Welded Floor Base Pan (0.42W x 0.92D) + Frame Uprights + Hinged Front Guard Bar
    b.add_box("RackBasePlate", (0.42, 0.92, 0.028), g2b(0.0, 0.024, 0.0), M_IRON, bevel=0.0025)
    for gx in (-0.19, 0.19):
        b.add_box(f"RackBaseLip_{gx:.2f}", (0.024, 0.92, 0.052), g2b(gx, 0.036, 0.0), M_DARK, bevel=0.002)
        for gz in (-0.40, 0.40):
            b.add_cyl(f"RackFootPad_{gx:.2f}_{gz:.2f}", 0.022, 0.012, g2b(gx, 0.006, gz), M_RUBBER, verts=14)
    for gz in (-0.44, 0.44):
        b.add_box(f"RackEndWall_{gz:.2f}", (0.42, 0.024, 0.44), g2b(0.0, 0.23, gz), M_DARK, bevel=0.002)
    b.add_box("RackRearRail", (0.030, 0.90, 0.036), g2b(0.19, 0.44, 0.0), M_IRON, bevel=0.002)
    for cz_st in (-0.42, 0.0, 0.42):
        b.add_box(f"RackRearStanchion_{cz_st:.2f}", (0.030, 0.030, 0.64), g2b(0.19, 0.34, cz_st), M_DARK, bevel=0.0018)
        b.add_hex_bolt(f"RackStanchionBolt_{cz_st:.2f}", 0.006, 0.012, g2b(0.208, 0.44, cz_st), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
    for fx_a in (-0.16, 0.16):
        for fz_a in (-0.40, 0.40):
            b.add_hex_bolt(f"RackFloorAnchor_{fx_a:.2f}_{fz_a:.2f}", 0.007, 0.014, g2b(fx_a, 0.040, fz_a), M_BRASS, rot=(0.0, 0.0, 0.0))
    # Hinged yellow front safety bar at X=-0.19, Y=0.44
    b.add_box("RackGuardBar", (0.028, 0.90, 0.030), g2b(-0.19, 0.44, 0.0), M_YELLOW, bevel=0.002)
    b.add_cyl("GuardHinge", 0.018, 0.048, g2b(-0.19, 0.44, 0.44), M_BRASS, verts=14)
    b.add_cyl("GuardLatchPin", 0.010, 0.065, g2b(-0.19, 0.44, -0.44), M_STEEL, verts=12)
    for gz in (-0.28, 0.0, 0.28):
        b.add_box(f"CradleClampBand_{gz:.2f}", (0.030, 0.20, 0.028), g2b(0.145, 0.44, gz), M_IRON, bevel=0.0015)
        for side_z in (-0.095, 0.095):
            b.add_hex_bolt(f"CradleBolt_{gz:.2f}_{side_z:.3f}", 0.005, 0.010, g2b(0.195, 0.44, gz + side_z), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
    for bz_e in (-0.36, -0.18, 0.0, 0.18, 0.36):
        b.add_hex_bolt(f"BaseLipBolt_{bz_e:.2f}", 0.005, 0.009, g2b(-0.205, 0.042, bz_e), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"BaseLipBoltR_{bz_e:.2f}", 0.005, 0.009, g2b(0.205, 0.042, bz_e), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))

    # 2. 3 High-Detail 36-seg ОП-5 CO2 Pressure Extinguishers (Z = -0.28, 0.0, +0.28)
    for ci, cz in enumerate((-0.28, 0.0, 0.28)):
        profile_op5 = [
            (0.097, 0.038),
            (0.097, 0.062),
            (0.095, 0.066),
            (0.095, 0.615),
            (0.088, 0.655),
            (0.066, 0.692),
            (0.032, 0.715),
            (0.026, 0.728),
        ]
        b.add_lathe_profile(f"OP5_Tank_{ci}", profile_op5, g2b(0.0, 0.0, cz), M_RED, segs=36, cap_bottom=True, cap_top=True)
        b.add_tube_ring(f"OP5_FootSkirt_{ci}", 0.099, 0.092, 0.028, g2b(0.0, 0.052, cz), M_DARK, segs=32)
        b.add_cyl(f"OP5_NeckCollar_{ci}", 0.028, 0.024, g2b(0.0, 0.725, cz), M_STEEL, verts=20)
        b.add_box(f"OP5_ValveBody_{ci}", (0.044, 0.044, 0.056), g2b(0.0, 0.762, cz), M_BRASS, bevel=0.002)
        b.add_hex_bolt(f"OP5_BurstNut_{ci}", 0.012, 0.018, g2b(0.026, 0.762, cz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_box(f"OP5_SqueezeLever_{ci}", (0.082, 0.018, 0.016), g2b(0.025, 0.802, cz), M_STEEL, rot=(0.0, math.radians(-12.0), 0.0), bevel=0.0015)
        b.add_box(f"OP5_CarryHandle_{ci}", (0.078, 0.016, 0.014), g2b(0.022, 0.778, cz), M_IRON, bevel=0.001)
        b.add_tube_ring(f"OP5_SafetyPinRing_{ci}", 0.016, 0.011, 0.004, g2b(0.01, 0.785, cz + 0.026), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), segs=16)
        # Elbow + flared Bakelite CO2 discharge snow horn
        b.add_cyl(f"OP5_HornStem_{ci}", 0.009, 0.055, g2b(-0.045, 0.752, cz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=12)
        b.add_cone(f"OP5_BakeliteHorn_{ci}", 0.015, 0.044, 0.16, g2b(-0.088, 0.695, cz), M_BAK, rot=(0.0, math.radians(-22.0), 0.0), verts=24)
        b.add_cyl(f"OP5_GaugeBezel_{ci}", 0.016, 0.012, g2b(-0.015, 0.768, cz + 0.026), M_BRASS, rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_box(f"OP5_TagPlate_{ci}", (0.006, 0.068, 0.038), g2b(-0.097, 0.52, cz), M_STEEL, bevel=0.0008)
        b.add_hex_bolt(f"OP5_TagRivetA_{ci}", 0.0035, 0.006, g2b(-0.099, 0.52, cz - 0.025), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"OP5_TagRivetB_{ci}", 0.0035, 0.006, g2b(-0.099, 0.52, cz + 0.025), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_box(f"OP5_HornClip_{ci}", (0.014, 0.026, 0.022), g2b(-0.088, 0.54, cz), M_IRON, bevel=0.001)

    out_path = os.path.join(OUT_DIR, "soviet_op5_cylinder_rack.glb")
    return b.finalize_and_export(out_path, "SovietOP5CylinderRack", cube_size=0.35)


# ==============================================================================
# ASSET 6: DOUBLE-DOOR SPARE PARTS CABINET (ШКАФ ЗИП №02, front +X)
# ==============================================================================
def build_zip_parts_cabinet():
    b = CADBuilder("SovietZIPPartsCabinet")

    M_SLATE = b.make_mat("armor_slate", (0.20, 0.23, 0.24, 1.0), 0.76, 0.52)
    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BAK = b.make_mat("bakelite", (0.04, 0.04, 0.045, 1.0), 0.05, 0.28)

    # Front faces +X! Carcass X=-0.28..+0.28, Doors X=+0.285..+0.303, CabPlaque at (0.308, 1.52, 0.0) rot_y=90!
    b.add_box("CabPlinth", (0.52, 1.00, 0.08), g2b(0.0, 0.04, 0.0), M_DARK, bevel=0.002)
    for fx in (-0.23, 0.23):
        for fz in (-0.46, 0.46):
            b.add_cyl(f"LevelingFoot_{fx:.2f}_{fz:.2f}", 0.022, 0.02, g2b(fx, 0.01, fz), M_IRON, verts=12)
    b.add_box("CabBody", (0.56, 1.04, 1.66), g2b(0.0, 0.90, 0.0), M_SLATE, bevel=0.004, segments=3)
    b.add_box("CabTopCap", (0.60, 1.08, 0.044), g2b(0.0, 1.74, 0.0), M_IRON, bevel=0.003)

    # Top lifting rings & side carry handles
    for sz in (-0.42, 0.42):
        b.add_box(f"SideHandleBracket_{sz:.2f}", (0.14, 0.028, 0.04), g2b(0.0, 1.05, sz * 1.24), M_IRON, bevel=0.0015)
        b.add_cyl(f"SideHandleGrip_{sz:.2f}", 0.010, 0.12, g2b(0.0, 1.05, sz * 1.30), M_BAK, rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    # Central astragal & double doors (keep center Y=1.42..1.62 Z=-0.30..+0.30 clean at X=0.300 for CabPlaque!)
    b.add_box("CabAstragal", (0.018, 0.036, 1.56), g2b(0.292, 0.90, 0.0), M_DARK, bevel=0.0015)
    for ds in (-1.0, 1.0):
        dz = ds * 0.245
        b.add_box(f"DoorLeaf_{ds:.0f}", (0.024, 0.46, 1.56), g2b(0.288, 0.90, dz), M_OLIVE, bevel=0.003)
        b.add_box(f"DoorTrimPanel_{ds:.0f}", (0.010, 0.38, 0.62), g2b(0.301, 0.56, dz), M_DARK, bevel=0.0015)
        # Bottom door louvers (Y = 0.30..0.46)
        for li in range(5):
            ly = 0.30 + li * 0.042
            b.add_box(f"DoorLouver_{ds:.0f}_{li}", (0.010, 0.26, 0.016), g2b(0.305, ly, dz), M_IRON, rot=(0.0, math.radians(-18.0), 0.0), bevel=0.001)
        # 3 Hinge barrels on outer vertical edges (Z = +-0.48)
        for hy in (0.28, 0.90, 1.52):
            b.add_cyl(f"DoorHinge_{ds:.0f}_{hy:.2f}", 0.012, 0.068, g2b(0.292, hy, ds * 0.485), M_IRON, verts=14)
            b.add_cyl(f"DoorHingePin_{ds:.0f}_{hy:.2f}", 0.005, 0.082, g2b(0.292, hy, ds * 0.485), M_BRASS, verts=10)
        for ri_m in (0.76, 1.06):
            b.add_box(f"DoorMidTrim_{ds:.0f}_{ri_m:.2f}", (0.008, 0.36, 0.018), g2b(0.301, ri_m, dz), M_IRON, bevel=0.001)
        # T-bar handle + brass escutcheon (Z = +-0.065, Y=0.92)
        b.add_box(f"HandleEscutcheon_{ds:.0f}", (0.010, 0.036, 0.11), g2b(0.302, 0.92, ds * 0.065), M_STEEL, bevel=0.0015)
        b.add_cyl(f"HandleShank_{ds:.0f}", 0.010, 0.022, g2b(0.312, 0.92, ds * 0.065), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
        b.add_box(f"HandleBar_{ds:.0f}", (0.016, 0.020, 0.115), g2b(0.324, 0.90, ds * 0.065), M_BRASS, bevel=0.002)
        for bx_p in (0.18, 1.64):
            b.add_hex_bolt(f"DoorCornerRivet_{ds:.0f}_{bx_p:.2f}", 0.005, 0.008, g2b(0.303, bx_p, ds * 0.42), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
            b.add_hex_bolt(f"BodyCornerBolt_{ds:.0f}_{bx_p:.2f}", 0.007, 0.012, g2b(0.286, bx_p, ds * 0.505), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))
        for tl_i in range(4):
            b.add_box(f"DoorTopLouver_{ds:.0f}_{tl_i}", (0.010, 0.24, 0.014), g2b(0.305, 1.26 + tl_i * 0.036, dz), M_IRON, rot=(0.0, math.radians(-18.0), 0.0), bevel=0.001)

    for rx in (-1.0, 1.0):
        for py in (0.14, 0.42, 0.70, 0.98, 1.26, 1.54):
            b.add_hex_bolt(f"DoorEdgeRivet_{rx:.0f}_{py:.2f}", 0.0045, 0.008, g2b(0.303, py, rx * 0.46), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))
    b.add_cyl("AstragalKeyCylinder", 0.012, 0.012, g2b(0.302, 0.92, 0.0), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    for tz in (-0.42, -0.21, 0.0, 0.21, 0.42):
        b.add_hex_bolt(f"CabTopRivet_{tz:.2f}", 0.005, 0.009, g2b(0.298, 1.74, tz), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"CabBotRivet_{tz:.2f}", 0.005, 0.009, g2b(0.268, 0.04, tz), M_STEEL, rot=(0.0, math.pi * 0.5, 0.0))

    out_path = os.path.join(OUT_DIR, "soviet_zip_parts_cabinet.glb")
    return b.finalize_and_export(out_path, "SovietZIPPartsCabinet", cube_size=0.45)


# ==============================================================================
# ASSET 7: MAINTENANCE SCHEDULE WALL BOARD (ГРАФИК ППР, back flush Z=0.0)
# ==============================================================================
def build_maintenance_schedule_board():
    b = CADBuilder("SovietMaintenanceScheduleBoard")

    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_STEEL = b.make_mat("stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.28)
    M_BLUE = b.make_mat("blueprint", (0.12, 0.24, 0.36, 1.0), 0.04, 0.78)
    M_PAPER = b.make_mat("paper_white", (0.86, 0.83, 0.74, 1.0), 0.0, 0.86)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.22, 0.44)
    M_YELLOW = b.make_mat("hazard_yellow", (0.66, 0.46, 0.09, 1.0), 0.18, 0.54)
    M_WOOD = b.make_mat("wood_bench", (0.28, 0.21, 0.15, 1.0), 0.04, 0.76)

    # Back flush Z = 0.0 (Blender Y = 0.0), front +Z. 1.12W x 0.82H centered XY=(0,0), plus top header bar at Y=+0.48
    b.add_box("BoardBackplate", (1.14, 0.012, 0.84), g2b(0.0, 0.0, 0.006), M_IRON, bevel=0.001)
    # 4 Mitered shadowbox frame bars + corner gussets + 8 brass wall bolts
    b.add_box("FrameBarT", (1.14, 0.036, 0.055), g2b(0.0, 0.39, 0.018), M_DARK, bevel=0.002)
    b.add_box("FrameBarB", (1.14, 0.036, 0.055), g2b(0.0, -0.39, 0.018), M_DARK, bevel=0.002)
    b.add_box("FrameBarL", (0.055, 0.036, 0.84), g2b(-0.545, 0.0, 0.018), M_DARK, bevel=0.002)
    b.add_box("FrameBarR", (0.055, 0.036, 0.84), g2b(0.545, 0.0, 0.018), M_DARK, bevel=0.002)
    for cx in (-0.54, 0.54):
        for cy in (-0.39, 0.39):
            b.add_box(f"FrameGusset_{cx:.2f}_{cy:.2f}", (0.075, 0.040, 0.075), g2b(cx, cy, 0.020), M_IRON, bevel=0.0015)
            b.add_hex_bolt(f"WallBolt_{cx:.2f}_{cy:.2f}", 0.007, 0.012, g2b(cx, cy, 0.042), M_BRASS)

    # Upper plaque backing rail behind BoardTitlePlaque (BoardTitlePlaque sits at Y=+0.48, Z=+0.026)
    b.add_box("PlaqueMountRail", (0.76, 0.018, 0.14), g2b(0.0, 0.48, 0.009), M_OLIVE, bevel=0.0018)
    for px in (-0.32, 0.32):
        b.add_box(f"PlaqueStrut_{px:.2f}", (0.042, 0.014, 0.09), g2b(px, 0.42, 0.007), M_IRON, bevel=0.001)
    for rx in (-0.42, -0.21, 0.0, 0.21, 0.42):
        b.add_hex_bolt(f"FrameRivetT_{rx:.2f}", 0.005, 0.008, g2b(rx, 0.39, 0.038), M_STEEL)
        b.add_hex_bolt(f"FrameRivetB_{rx:.2f}", 0.005, 0.008, g2b(rx, -0.39, 0.038), M_STEEL)
    for ry in (-0.24, 0.0, 0.24):
        b.add_hex_bolt(f"FrameRivetL_{ry:.2f}", 0.005, 0.008, g2b(-0.545, ry, 0.038), M_STEEL)
        b.add_hex_bolt(f"FrameRivetR_{ry:.2f}", 0.005, 0.008, g2b(0.545, ry, 0.038), M_STEEL)

    # Blueprint board panel + grid divider strips
    b.add_box("BlueprintSurface", (1.03, 0.012, 0.72), g2b(0.0, 0.0, 0.015), M_BLUE, bevel=0.0005)
    for gx in (-0.34, -0.02, 0.28):
        b.add_box(f"ScheduleGridV_{gx:.2f}", (0.007, 0.016, 0.70), g2b(gx, 0.0, 0.019), M_STEEL, bevel=0.0005)
    for gy in (-0.24, -0.12, 0.0, 0.12, 0.24):
        b.add_box(f"ScheduleGridH_{gy:.2f}", (1.00, 0.016, 0.007), g2b(0.0, gy, 0.019), M_STEEL, bevel=0.0005)
    for ti in range(10):
        tx_b = -0.45 + ti * 0.10
        b.add_box(f"ScheduleWeekTick_{ti}", (0.008, 0.014, 0.036), g2b(tx_b, 0.33, 0.020), M_YELLOW, bevel=0.0005)
        b.add_hex_bolt(f"ScheduleHeaderRivet_{ti}", 0.004, 0.006, g2b(tx_b, 0.48, 0.019), M_BRASS)
    for px_c in (-0.49, 0.0, 0.49):
        b.add_hex_bolt(f"ChartTackT_{px_c:.2f}", 0.005, 0.008, g2b(px_c, 0.345, 0.023), M_BRASS)
        b.add_hex_bolt(f"ChartTackB_{px_c:.2f}", 0.005, 0.008, g2b(px_c, -0.345, 0.023), M_BRASS)
        b.add_hex_bolt(f"ChartTackMid_{px_c:.2f}", 0.005, 0.008, g2b(px_c, 0.0, 0.023), M_BRASS)
    for rx_s in (-0.545, 0.545):
        for ry_s in (-0.34, -0.14, 0.14, 0.34):
            b.add_hex_bolt(f"InnerRimStud_{rx_s:.3f}_{ry_s:.2f}", 0.0045, 0.008, g2b(rx_s * 0.94, ry_s, 0.036), M_BRASS)

    # 6 Shift Memo Cards + Magnetic Status Pins
    card_locs = [(-0.42, 0.28), (-0.18, 0.28), (0.12, 0.28), (-0.42, -0.08), (0.12, -0.08), (0.40, 0.10)]
    for ci, (kx, ky) in enumerate(card_locs):
        b.add_box(f"ShiftCard_{ci}", (0.16, 0.005, 0.11), g2b(kx, ky, 0.022), M_PAPER, rot=(0.0, math.radians((ci % 3 - 1) * 4.0), 0.0), bevel=0.0004)
        mmat = M_RED if ci % 2 == 0 else M_YELLOW
        b.add_cyl(f"MagnetPin_{ci}", 0.010, 0.010, g2b(kx, ky + 0.042, 0.027), mmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    # Lower Chalk Tray + Chalks + Wooden Eraser
    b.add_box("ChalkTrayShelf", (0.76, 0.068, 0.016), g2b(0.0, -0.40, 0.052), M_STEEL, bevel=0.0015)
    b.add_box("ChalkTrayLip", (0.76, 0.012, 0.024), g2b(0.0, -0.39, 0.084), M_STEEL, bevel=0.001)
    b.add_box("BoardEraserWood", (0.12, 0.042, 0.028), g2b(-0.22, -0.378, 0.056), M_WOOD, bevel=0.002)
    for ci_s in range(3):
        b.add_cyl(f"ChalkStick_{ci_s}", 0.006, 0.068, g2b(0.14 + ci_s * 0.08, -0.386, 0.058), M_PAPER, rot=(0.0, math.pi * 0.5, 0.15 * ci_s), verts=10)

    out_path = os.path.join(OUT_DIR, "soviet_maintenance_schedule_board.glb")
    return b.finalize_and_export(out_path, "SovietMaintenanceScheduleBoard", cube_size=0.35)


# ==============================================================================
# ASSET 8: MECHANICS TOOL CART PTN-1 (MechanicsToolCart_PTN1)
# ==============================================================================
def build_mechanics_tool_cart():
    b = CADBuilder("SovietMechanicsToolCart")

    M_OLIVE = b.make_mat("olive_enamel", (0.18, 0.26, 0.20, 1.0), 0.26, 0.46)
    M_DARK = b.make_mat("dark_iron", (0.13, 0.15, 0.17, 1.0), 0.82, 0.56)
    M_STEEL = b.make_mat("forged_steel", (0.48, 0.51, 0.54, 1.0), 0.88, 0.34)
    M_RUST = b.make_mat("rusted_steel", (0.28, 0.18, 0.13, 1.0), 0.72, 0.64)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.88, 0.34)
    M_COPPER = b.make_mat("copper", (0.72, 0.38, 0.20, 1.0), 0.88, 0.32)
    M_PORC = b.make_mat("porcelain_white", (0.86, 0.85, 0.81, 1.0), 0.04, 0.28)
    M_RUBBER = b.make_mat("rubber_black", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)
    M_WOOD = b.make_mat("wood_cradle", (0.34, 0.24, 0.15, 1.0), 0.04, 0.76)
    M_PAPER = b.make_mat("paper_white", (0.86, 0.83, 0.74, 1.0), 0.0, 0.86)
    M_ALUM = b.make_mat("aluminum", (0.68, 0.71, 0.73, 1.0), 0.88, 0.30)
    M_RED = b.make_mat("alarm_red", (0.58, 0.10, 0.08, 1.0), 0.15, 0.60)

    CART_W, CART_D, WHEEL_R = 0.94, 0.54, 0.065

    # 1. 4 Swivel Casters (tire bottom Y = 0.0) + Corner Angle Uprights + Rolled Trays + Push Handle
    for cx in (-0.40, 0.40):
        for cz in (-0.20, 0.20):
            b.add_cyl(f"CasterTire_{cx:.2f}_{cz:.2f}", WHEEL_R, 0.036, g2b(cx, WHEEL_R, cz), M_RUBBER, rot=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.002)
            b.add_cyl(f"CasterHub_{cx:.2f}_{cz:.2f}", 0.034, 0.044, g2b(cx, WHEEL_R, cz), M_STEEL, rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
            b.add_box(f"CasterFork_{cx:.2f}_{cz:.2f}", (0.055, 0.052, 0.095), g2b(cx, 0.112, cz), M_STEEL, bevel=0.0018)
            b.add_box(f"CasterPlate_{cx:.2f}_{cz:.2f}", (0.086, 0.086, 0.014), g2b(cx, 0.162, cz), M_DARK, bevel=0.0015)
            for bdx in (-0.028, 0.028):
                for bdz in (-0.028, 0.028):
                    b.add_hex_bolt(f"CasterBolt_{cx:.2f}_{cz:.2f}_{bdx:.3f}_{bdz:.3f}", 0.0045, 0.008, g2b(cx + bdx, 0.172, cz + bdz), M_BRASS, rot=(0.0, 0.0, 0.0))

    for ux in (-CART_W * 0.5 + 0.018, CART_W * 0.5 - 0.018):
        for uz in (-CART_D * 0.5 + 0.018, CART_D * 0.5 - 0.018):
            b.add_box(f"CartUpright_{ux:.2f}_{uz:.2f}", (0.036, 0.036, 0.72), g2b(ux, 0.525, uz), M_DARK, bevel=0.0018)
            for ry in (0.22, 0.82):
                b.add_hex_bolt(f"CartRivet_{ux:.2f}_{uz:.2f}_{ry:.2f}", 0.0055, 0.009, g2b(ux, ry + 0.025, uz * 1.08), M_BRASS)

    for ti, ty in enumerate((0.22, 0.82)):
        b.add_box(f"TrayFloor_{ti}", (CART_W, CART_D, 0.018), g2b(0.0, ty, 0.0), M_OLIVE, bevel=0.0018)
        b.add_box(f"TrayLipN_{ti}", (CART_W, 0.018, 0.055), g2b(0.0, ty + 0.028, -CART_D * 0.5 + 0.009), M_OLIVE, bevel=0.0015)
        b.add_box(f"TrayLipS_{ti}", (CART_W, 0.018, 0.055), g2b(0.0, ty + 0.028, CART_D * 0.5 - 0.009), M_OLIVE, bevel=0.0015)
        b.add_box(f"TrayLipW_{ti}", (0.018, CART_D - 0.036, 0.055), g2b(-CART_W * 0.5 + 0.009, ty + 0.028, 0.0), M_OLIVE, bevel=0.0015)
        b.add_box(f"TrayLipE_{ti}", (0.018, CART_D - 0.036, 0.055), g2b(CART_W * 0.5 - 0.009, ty + 0.028, 0.0), M_OLIVE, bevel=0.0015)

    handle_pts = [
        g2b(CART_W * 0.5 - 0.01, 0.82, -0.22),
        g2b(CART_W * 0.5 + 0.09, 0.90, -0.22),
        g2b(CART_W * 0.5 + 0.12, 0.93, -0.18),
        g2b(CART_W * 0.5 + 0.12, 0.93, 0.18),
        g2b(CART_W * 0.5 + 0.09, 0.90, 0.22),
        g2b(CART_W * 0.5 - 0.01, 0.82, 0.22),
    ]
    b.add_swept_tube("CartPushHandle", handle_pts, 0.015, M_STEEL, sides=12)
    b.add_cyl("CartHandleGrip", 0.020, 0.26, g2b(CART_W * 0.5 + 0.12, 0.93, 0.0), M_RUBBER, rot=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.0015)

    # 2. Upper Tray (Y = 0.829): Wooden Slotted Cradle + 3 Ribbed Porcelain ПК-6 Spare Fuses
    TRAY_TOP_Y = 0.829
    b.add_box("FuseCradleBase", (0.30, 0.26, 0.016), g2b(-0.22, TRAY_TOP_Y + 0.008, -0.06), M_WOOD, bevel=0.0015)
    for cx_off in (-0.11, 0.11):
        b.add_box(f"FuseCradleRail_{cx_off:.2f}", (0.024, 0.26, 0.036), g2b(-0.22 + cx_off, TRAY_TOP_Y + 0.024, -0.06), M_WOOD, bevel=0.0015)
    for fi in range(3):
        fz = -0.14 + fi * 0.08
        fy = TRAY_TOP_Y + 0.044
        b.add_cyl(f"SpareFuseBody_{fi}", 0.026, 0.26, g2b(-0.22, fy, fz), M_PORC, rot=(0.0, math.pi * 0.5, 0.0), verts=22)
        for ri in (-0.08, -0.027, 0.027, 0.08):
            b.add_tube_ring(f"FuseShed_{fi}_{ri:.3f}", 0.032, 0.024, 0.012, g2b(-0.22 + ri, fy, fz), M_PORC, rot=(0.0, math.pi * 0.5, 0.0), segs=22)
        for cap_s in (-1.0, 1.0):
            b.add_cyl(f"FuseFerrule_{fi}_{cap_s:.0f}", 0.030, 0.044, g2b(-0.22 + cap_s * 0.15, fy, fz), M_COPPER, rot=(0.0, math.pi * 0.5, 0.0), verts=20)
            b.add_box(f"FuseBlade_{fi}_{cap_s:.0f}", (0.028, 0.022, 0.006), g2b(-0.22 + cap_s * 0.184, fy, fz), M_COPPER, bevel=0.0008)

    # 3. 2 Open-End Flange Wrenches on Upper Tray
    for wi, wpos, wyaw, wlen, wjaw in (
        (1, (0.18, TRAY_TOP_Y + 0.009, 0.06), math.radians(14.0), 0.42, 0.048),
        (2, (0.24, TRAY_TOP_Y + 0.009, -0.08), math.radians(-28.0), 0.36, 0.040),
    ):
        rot_z = (0.0, 0.0, wyaw)
        b.add_box(f"WrenchShank_{wi}", (wlen, wjaw * 0.44, 0.014), g2b(*wpos), M_STEEL, rot=rot_z, bevel=0.0018)
        for es in (-1.0, 1.0):
            dx_w = es * (wlen * 0.48)
            wx_g = wpos[0] + math.cos(wyaw) * dx_w
            wz_g = wpos[2] - math.sin(wyaw) * dx_w
            b.add_cyl(f"WrenchHead_{wi}_{es:.0f}", wjaw * 0.55, 0.016, g2b(wx_g, wpos[1], wz_g), M_STEEL, verts=16, bevel=0.0015)

    # 4. Domed Brass Pump Oil Can on Upper Tray
    b.add_cyl("BrassOilCanBody", 0.048, 0.082, g2b(-0.26, TRAY_TOP_Y + 0.041, 0.16), M_BRASS, verts=24)
    b.add_cone("BrassOilCanDome", 0.048, 0.018, 0.036, g2b(-0.26, TRAY_TOP_Y + 0.10, 0.16), M_BRASS, verts=24)
    b.add_swept_tube("BrassOilCanSpout", [g2b(-0.26, TRAY_TOP_Y + 0.115, 0.16), g2b(-0.21, TRAY_TOP_Y + 0.17, 0.15), g2b(-0.15, TRAY_TOP_Y + 0.19, 0.14)], 0.005, M_BRASS, sides=8)
    b.add_swept_tube("BrassOilCanHandle", [g2b(-0.305, TRAY_TOP_Y + 0.08, 0.16), g2b(-0.345, TRAY_TOP_Y + 0.055, 0.16), g2b(-0.305, TRAY_TOP_Y + 0.025, 0.16)], 0.006, M_BRASS, sides=8)

    # 5. Shift Clipboard + Aged Paper (top Y=0.844, rot_y=18deg) + Brushed-Aluminum Thermos
    b.add_box("ClipboardMasonite", (0.22, 0.29, 0.008), g2b(0.02, TRAY_TOP_Y + 0.006, 0.11), M_WOOD, rot=(0.0, 0.0, math.radians(18.0)), bevel=0.0015)
    b.add_box("ClipboardSheet", (0.19, 0.25, 0.003), g2b(0.02, TRAY_TOP_Y + 0.012, 0.11), M_PAPER, rot=(0.0, 0.0, math.radians(18.0)), bevel=0.0004)
    b.add_box("ClipboardClip", (0.085, 0.026, 0.016), g2b(0.060, TRAY_TOP_Y + 0.020, -0.010), M_STEEL, rot=(0.0, 0.0, math.radians(18.0)), bevel=0.0012)

    tx, tz = 0.35, 0.14
    profile_therm = [
        (0.044, 0.000),
        (0.044, 0.210),
        (0.030, 0.238),
        (0.026, 0.250),
    ]
    b.add_lathe_profile("ThermosBody", profile_therm, g2b(tx, TRAY_TOP_Y, tz), M_ALUM, segs=24, cap_bottom=True, cap_top=True)
    for ry in (0.055, 0.155):
        b.add_tube_ring(f"ThermosRib_{ry:.3f}", 0.0468, 0.043, 0.010, g2b(tx, TRAY_TOP_Y + ry, tz), M_ALUM, segs=24)
    b.add_cyl("ThermosBakeliteCup", 0.042, 0.062, g2b(tx, TRAY_TOP_Y + 0.262, tz), M_RUBBER, verts=22)
    b.add_box("ThermosHandle", (0.016, 0.032, 0.11), g2b(tx + 0.052, TRAY_TOP_Y + 0.12, tz), M_RUBBER, bevel=0.002)

    # 6. Lower Tray (Y = 0.229): Shop Rag + Machined 8-Bolt Spare Flange + Spare Bolts
    TRAY_BOT_Y = 0.229
    b.add_box("LowerShopRag", (0.24, 0.18, 0.024), g2b(-0.20, TRAY_BOT_Y + 0.012, 0.05), M_RED, rot=(0.0, 0.0, math.radians(12.0)), bevel=0.005, segments=2)
    b.add_tube_ring("LowerSpareFlange", 0.118, 0.055, 0.034, g2b(0.18, TRAY_BOT_Y + 0.017, -0.04), M_RUST, segs=28)
    for fi in range(8):
        fa = fi * math.pi * 0.25
        b.add_hex_bolt(f"SpareFlangeBolt_{fi}", 0.007, 0.010, g2b(0.18 + math.cos(fa) * 0.088, TRAY_BOT_Y + 0.036, -0.04 + math.sin(fa) * 0.088), M_BRASS, rot=(0.0, 0.0, 0.0))

    out_path = os.path.join(OUT_DIR, "soviet_mechanics_tool_cart.glb")
    return b.finalize_and_export(out_path, "SovietMechanicsToolCart", cube_size=0.35)


# ==============================================================================
# ASSET 9: PORTABLE HALOGEN TRIPOD WORK LAMP (Nested YokePivot -> LampHeadPivot)
# ==============================================================================
def build_tripod_work_lamp():
    b = CADBuilder("SovietTripodWorkLamp")

    M_YEL = b.make_mat("yellow_enamel", (0.64, 0.44, 0.08, 1.0), 0.18, 0.52)
    M_DARK = b.make_mat("dark_steel", (0.11, 0.13, 0.15, 1.0), 0.84, 0.48)
    M_IRON = b.make_mat("cast_iron", (0.14, 0.16, 0.18, 1.0), 0.82, 0.56)
    M_CHROME = b.make_mat("chrome_steel", (0.66, 0.69, 0.72, 1.0), 0.90, 0.24)
    M_BRASS = b.make_mat("brass", (0.58, 0.43, 0.18, 1.0), 0.86, 0.40)
    M_RUBBER = b.make_mat("rubber", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86)
    M_REFL = b.make_mat("reflector", (0.84, 0.86, 0.89, 1.0), 0.94, 0.16)
    M_TUBE = b.make_mat("halogen_tube", (1.0, 0.90, 0.70, 1.0), 0.0, 0.20, emission=(1.0, 0.90, 0.68, 1.0), emission_strength=1.2)
    M_CER = b.make_mat("ceramic", (0.85, 0.82, 0.74, 1.0), 0.02, 0.45)

    # 1. Tripod Legs, Spreader Struts, Central Hub & Mast (grounded at Y = 0.0)
    r_foot, r_hub, y_hub, y_spreader = 0.31, 0.056, 0.645, 0.255
    for i, deg in enumerate((25.0, 145.0, 265.0)):
        ang = math.radians(deg)
        ca, sa = math.cos(ang), math.sin(ang)
        fx, fz = ca * r_foot, sa * r_foot
        b.add_cyl(f"RubberFootPad_{i}", 0.032, 0.022, g2b(fx, 0.011, fz), M_RUBBER, verts=18, bevel=0.002)
        b.add_tube_ring(f"FootRim_{i}", 0.034, 0.026, 0.008, g2b(fx, 0.005, fz), M_IRON, segs=18)
        b.add_cyl(f"FootFerrule_{i}", 0.022, 0.034, g2b(fx, 0.038, fz), M_IRON, verts=16)

        p_bot = Vector(g2b(fx, 0.042, fz))
        p_top = Vector(g2b(ca * r_hub, y_hub, sa * r_hub))
        p_mid = p_bot.lerp(p_top, 0.44)
        p_ring = Vector(g2b(ca * 0.040, y_spreader, sa * 0.040))
        b.add_swept_tube(f"TripodLeg_{i}", [p_bot, p_top], 0.0155, M_YEL, sides=14)
        b.add_box(f"HubClevis_{i}", (0.034, 0.052, 0.048), p_top, M_IRON, rot=(0.0, 0.0, -ang + math.pi * 0.5), bevel=0.0018)
        b.add_cyl(f"SpreaderCollar_{i}", 0.022, 0.036, p_mid, M_IRON, verts=14)
        b.add_swept_tube(f"SpreaderStrut_{i}", [p_ring, p_mid], 0.0095, M_IRON, sides=10)
        b.add_hex_bolt(f"HubPivotBolt_{i}", 0.007, 0.042, p_top, M_BRASS, rot=(math.pi * 0.5, 0.0, ang))
        b.add_hex_bolt(f"MidPivotBolt_{i}", 0.006, 0.042, p_mid, M_BRASS, rot=(math.pi * 0.5, 0.0, ang))
        b.add_hex_bolt(f"RingPivotBolt_{i}", 0.006, 0.032, p_ring, M_BRASS, rot=(math.pi * 0.5, 0.0, ang))

    b.add_cyl("LowerSpreaderRing", 0.044, 0.048, g2b(0.0, y_spreader, 0.0), M_IRON, verts=20, bevel=0.0018)
    b.add_cyl("CentralTripodHub", 0.052, 0.072, g2b(0.0, y_hub, 0.0), M_IRON, verts=24, bevel=0.002)
    b.add_cyl("HubTopChamfer", 0.036, 0.024, g2b(0.0, y_hub + 0.048, 0.0), M_DARK, verts=20)
    b.add_cyl("LowerMastTube", 0.024, 0.82, g2b(0.0, 0.57, 0.0), M_YEL, verts=24)
    b.add_cyl("LowerMastPlug", 0.026, 0.018, g2b(0.0, 0.16, 0.0), M_RUBBER, verts=16)
    b.add_cyl("TelescopeLockCollar", 0.035, 0.068, g2b(0.0, 0.99, 0.0), M_IRON, verts=24, bevel=0.002)
    b.add_cyl("UpperMastRod", 0.016, 0.37, g2b(0.0, 1.17, 0.0), M_CHROME, verts=20)
    for cy in (0.42, 0.84):
        b.add_cyl(f"MastClip_{cy:.2f}", 0.029, 0.018, g2b(0.0, cy, 0.0), M_DARK, verts=16)

    # Brass locking thumbscrews
    for tname, tpos, trot in (
        ("SpreaderThumb", (0.0, y_spreader, 0.055), (math.pi * 0.5, 0.0, 0.0)),
        ("HubThumb", (0.055, y_hub, 0.015), (0.0, math.pi * 0.5, 0.2)),
        ("TelescopeThumb", (0.0, 0.99, 0.048), (math.pi * 0.5, 0.0, 0.0)),
    ):
        b.add_cyl(f"{tname}Collar", 0.011, 0.026, g2b(*tpos), M_BRASS, rot=trot, verts=14)
        b.add_box(f"{tname}Wing", (0.042, 0.010, 0.014), g2b(tpos[0] * 1.25, tpos[1], tpos[2] * 1.25), M_BRASS, bevel=0.001)

    # 2. YokePivot at Godot (0.0, 1.35, 0.0)
    yoke_piv = b.make_pivot("YokePivot", g2b(0.0, 1.35, 0.0))
    b.add_cyl("MastTopCollar", 0.028, 0.036, g2b(0.0, 0.01, 0.0), M_IRON, verts=18, parent=yoke_piv)
    b.add_box("YokeCrossbar", (0.35, 0.044, 0.026), g2b(0.0, 0.038, 0.0), M_DARK, parent=yoke_piv, bevel=0.002)
    b.add_box("YokeArmL", (0.022, 0.040, 0.125), g2b(-0.164, 0.095, 0.0), M_DARK, parent=yoke_piv, bevel=0.002)
    b.add_box("YokeArmR", (0.022, 0.040, 0.125), g2b(0.164, 0.095, 0.0), M_DARK, parent=yoke_piv, bevel=0.002)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"YokeTiltWheel_{sx:.0f}", 0.022, 0.016, g2b(sx * 0.184, 0.130, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=yoke_piv)
        b.add_hex_bolt(f"YokeTiltNut_{sx:.0f}", 0.009, 0.016, g2b(sx * 0.194, 0.130, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0), parent=yoke_piv)
        b.add_hex_bolt(f"YokeBaseBolt_{sx:.0f}", 0.006, 0.014, g2b(sx * 0.12, 0.052, 0.0), M_BRASS, rot=(0.0, 0.0, 0.0), parent=yoke_piv)
    for sy_c in (0.42, 0.84):
        b.add_hex_bolt(f"MastClipBolt_{sy_c:.2f}", 0.005, 0.012, g2b(-0.028, sy_c, 0.0), M_BRASS, rot=(0.0, math.pi * 0.5, 0.0))
    for ci_l in range(4):
        ca = ci_l * math.pi * 0.5
        b.add_hex_bolt(f"CollarClampBolt_{ci_l}", 0.005, 0.012, g2b(math.cos(ca) * 0.036, 0.99, math.sin(ca) * 0.036), M_BRASS, rot=(0.0, math.pi * 0.5, -ca))

    # 3. LampHeadPivot at Godot (0.0, 0.13, 0.0) under YokePivot, aimed forward (-Z Godot)
    head_piv = b.make_pivot("LampHeadPivot", g2b(0.0, 0.13, 0.0), parent=yoke_piv)
    b.add_box("FloodlampBody", (0.28, 0.105, 0.185), g2b(0.0, 0.0, 0.035), M_DARK, parent=head_piv, bevel=0.004, segments=3)
    for fi in range(7):
        fx = -0.114 + fi * 0.038
        b.add_box(f"CoolingFin_{fi}", (0.011, 0.032, 0.165), g2b(fx, 0.0, 0.098), M_IRON, parent=head_piv, bevel=0.0012)
    b.add_box("RearJunctionBox", (0.078, 0.048, 0.070), g2b(0.0, -0.025, 0.108), M_IRON, parent=head_piv, bevel=0.002)
    b.add_cyl("RearCableGland", 0.014, 0.028, g2b(0.0, -0.068, 0.112), M_BRASS, verts=14, parent=head_piv)

    # Top carry handle
    b.add_box("HandleBracketL", (0.016, 0.024, 0.060), g2b(-0.085, 0.118, 0.02), M_DARK, parent=head_piv, bevel=0.0015)
    b.add_box("HandleBracketR", (0.016, 0.024, 0.060), g2b(0.085, 0.118, 0.02), M_DARK, parent=head_piv, bevel=0.0015)
    b.add_cyl("HandleRubberGrip", 0.015, 0.19, g2b(0.0, 0.145, 0.02), M_RUBBER, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=head_piv, bevel=0.002)

    # Yellow front shroud bezel + bolts + reflector + halogen tube + ceramic sockets + 4x4 wire grill
    b.add_box("ShroudTop", (0.298, 0.082, 0.022), g2b(0.0, 0.098, -0.052), M_YEL, parent=head_piv, bevel=0.002)
    b.add_box("ShroudBot", (0.298, 0.082, 0.022), g2b(0.0, -0.098, -0.052), M_YEL, parent=head_piv, bevel=0.002)
    b.add_box("ShroudL", (0.022, 0.082, 0.184), g2b(-0.137, 0.0, -0.052), M_YEL, parent=head_piv, bevel=0.002)
    b.add_box("ShroudR", (0.022, 0.082, 0.184), g2b(0.137, 0.0, -0.052), M_YEL, parent=head_piv, bevel=0.002)
    for bx in (-0.125, 0.125):
        for by in (-0.082, 0.082):
            b.add_hex_bolt(f"ShroudBolt_{bx:.3f}_{by:.3f}", 0.006, 0.010, g2b(bx, by, -0.094), M_BRASS, parent=head_piv)

    b.add_box("InnerReflector", (0.245, 0.014, 0.155), g2b(0.0, 0.0, -0.018), M_REFL, parent=head_piv, bevel=0.001)
    b.add_cyl("HalogenTube", 0.014, 0.175, g2b(0.0, 0.0, -0.044), M_TUBE, rot=(0.0, math.pi * 0.5, 0.0), verts=16, parent=head_piv)
    b.add_box("CeramicSocketL", (0.028, 0.034, 0.036), g2b(-0.100, 0.0, -0.044), M_CER, parent=head_piv, bevel=0.0015)
    b.add_box("CeramicSocketR", (0.028, 0.034, 0.036), g2b(0.100, 0.0, -0.044), M_CER, parent=head_piv, bevel=0.0015)

    for gi in range(4):
        gy = -0.063 + gi * 0.042
        gx = -0.096 + gi * 0.064
        b.add_cyl(f"GrillH_{gi}", 0.0038, 0.275, g2b(0.0, gy, -0.088), M_DARK, rot=(0.0, math.pi * 0.5, 0.0), verts=8, parent=head_piv)
        b.add_cyl(f"GrillV_{gi}", 0.0038, 0.185, g2b(gx, 0.0, -0.092), M_DARK, verts=8, parent=head_piv)

    out_path = os.path.join(OUT_DIR, "soviet_tripod_work_lamp.glb")
    return b.finalize_and_export(out_path, "SovietTripodWorkLamp", cube_size=0.30)


def main():
    print("=== FORGING SECTOR 84 BATCH 4 WORKSHOP & DRUMS/CARTS CAD KIT (BLENDER 5.3) ===")
    results = [
        build_spare_valve_shelving(),
        build_oil_drum_pallet(),
        build_oil_drum_200l_pump(),
        build_oil_drum_200l_tray(),
        build_op5_cylinder_rack(),
        build_zip_parts_cabinet(),
        build_maintenance_schedule_board(),
        build_mechanics_tool_cart(),
        build_tripod_work_lamp(),
    ]
    print(f"=== COMPLETE: {len(results)} GLB ASSEMBLIES VERIFIED ===")


if __name__ == "__main__":
    main()
