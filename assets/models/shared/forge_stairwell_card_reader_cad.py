"""Blender 5.3 Hard-Surface CAD Forge: Stairwell Armored Fire Doorframe & Clearance Card Reader.

Generates 2 beveled, WeightedNormal, TriangulateNgons-verified GLBs:
  1. soviet_stairwell_fire_door_frame.glb
     - 0.56m deep through-wall armored portal (Z = -0.46..+0.10), clear opening 1.44W x 2.38H
     - Preserves exact hinge coordinates (-0.73, 0.40/1.24/2.04, -0.17) for soviet_south_security_door_leaf.glb
  2. soviet_clearance_card_reader.glb
     - 1984 Soviet СКД-84 Clearance Card Reader, wall-flush Z=0, front +Z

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

    def finalize_obj(self, obj, mat, bevel_width=0.0018, segments=2):
        self.part_count += 1
        obj.data.materials.append(mat)
        if bevel_width > 0.0:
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

    def add_torus(self, name, major_r, minor_r, loc, mat, rot=(0.0, 0.0, 0.0), major_segs=28, minor_segs=12, parent=None):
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
            tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
            tri.min_vertices = 5
            tri.keep_custom_normals = True
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            for mod in list(obj.modifiers):
                bpy.ops.object.modifier_apply(modifier=mod.name)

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
        assert ep in node_names, f"Missing expected pivot {ep} in {glb_path}"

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
    assert missing_uv == 0 and missing_tan == 0 and ds_count == 0
    assert part_count >= 80, f"Part count {part_count} below 80 benchmark in {glb_path}"
    return {"file": os.path.basename(glb_path), "parts": part_count, "verts": total_verts}


def standard_mats(b):
    return {
        "cast_iron": b.make_mat("cast_iron", (0.09, 0.10, 0.10, 1.0), metallic=0.82, roughness=0.52),
        "forged_steel": b.make_mat("forged_steel", (0.28, 0.30, 0.31, 1.0), metallic=0.88, roughness=0.36),
        "chrome_bezel": b.make_mat("chrome_bezel", (0.64, 0.67, 0.69, 1.0), metallic=0.94, roughness=0.22),
        "brass": b.make_mat("brass", (0.58, 0.44, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "enamel_olive": b.make_mat("enamel_olive", (0.14, 0.21, 0.17, 1.0), metallic=0.18, roughness=0.56),
        "armor_door": b.make_mat("armor_door", (0.12, 0.15, 0.14, 1.0), metallic=0.42, roughness=0.54),
        "tread_plate": b.make_mat("tread_plate", (0.18, 0.20, 0.21, 1.0), metallic=0.76, roughness=0.46),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.62, 0.42, 0.07, 1.0), metallic=0.12, roughness=0.48),
        "bakelite": b.make_mat("bakelite", (0.06, 0.055, 0.055, 1.0), metallic=0.04, roughness=0.36),
        "rubber_black": b.make_mat("rubber_black", (0.05, 0.05, 0.055, 1.0), metallic=0.02, roughness=0.82),
        "galvanized_steel": b.make_mat("galvanized_steel", (0.40, 0.43, 0.44, 1.0), metallic=0.78, roughness=0.42),
        "jewel_red": b.make_mat("jewel_red", (0.66, 0.10, 0.08, 1.0), metallic=0.04, roughness=0.14, emission=(1.0, 0.16, 0.14, 1.0), emission_strength=1.2),
        "jewel_green": b.make_mat("jewel_green", (0.10, 0.58, 0.20, 1.0), metallic=0.04, roughness=0.14, emission=(0.20, 1.0, 0.40, 1.0), emission_strength=1.1),
    }


# ==============================================================================
# 1. soviet_stairwell_fire_door_frame.glb
#    0.56m through-wall armored portal (Z = -0.46..+0.10), opening 1.44W x 2.38H
#    Hinge barrels at (-0.73, 0.40/1.24/2.04, -0.17) matching DoorLeaf GLB
# ==============================================================================
def build_stairwell_fire_door_frame():
    b = CADBuilder("SovietStairwellFireDoorFrame")
    m = standard_mats(b)

    # Full-depth steel throat liner plates spanning Z = -0.46..+0.10 (center Z = -0.18, depth = 0.56)
    b.add_box("ThroatLinerL", (0.05, 2.40, 0.56), g2b(-0.745, 1.20, -0.18), m["cast_iron"], bevel=0.002)
    b.add_box("ThroatLinerR", (0.05, 2.40, 0.56), g2b(0.745, 1.20, -0.18), m["cast_iron"], bevel=0.002)
    b.add_box("ThroatLinerTop", (1.54, 0.05, 0.56), g2b(0.0, 2.405, -0.18), m["cast_iron"], bevel=0.002)

    # Front (West / Hallway-Alcove face, Z = -0.46) heavy stepped armor architrave
    b.add_box("FrontJambL", (0.16, 2.54, 0.08), g2b(-0.80, 1.27, -0.46), m["forged_steel"], bevel=0.004)
    b.add_box("FrontJambR", (0.16, 2.54, 0.08), g2b(0.80, 1.27, -0.46), m["forged_steel"], bevel=0.004)
    b.add_box("FrontHeader", (1.76, 0.16, 0.09), g2b(0.0, 2.48, -0.46), m["forged_steel"], bevel=0.004)

    # Rear (East / Stairwell interior face, Z = +0.10) armored trim surround
    b.add_box("RearJambL", (0.15, 2.52, 0.06), g2b(-0.795, 1.26, 0.11), m["forged_steel"], bevel=0.003)
    b.add_box("RearJambR", (0.15, 2.52, 0.06), g2b(0.795, 1.26, 0.11), m["forged_steel"], bevel=0.003)
    b.add_box("RearHeader", (1.74, 0.15, 0.07), g2b(0.0, 2.475, 0.11), m["forged_steel"], bevel=0.003)

    # Stepped internal rebate stops & rubber fire gaskets around leaf closing plane (Z = -0.075)
    b.add_box("ArmorRebateL", (0.045, 2.36, 0.08), g2b(-0.71, 1.18, -0.02), m["cast_iron"], bevel=0.002)
    b.add_box("ArmorRebateR", (0.045, 2.36, 0.08), g2b(0.71, 1.18, -0.02), m["cast_iron"], bevel=0.002)
    b.add_box("ArmorRebateTop", (1.46, 0.045, 0.08), g2b(0.0, 2.36, -0.02), m["cast_iron"], bevel=0.002)
    b.add_box("SealGasketL", (0.016, 2.34, 0.022), g2b(-0.695, 1.17, -0.055), m["rubber_black"])
    b.add_box("SealGasketR", (0.016, 2.34, 0.022), g2b(0.695, 1.17, -0.055), m["rubber_black"])
    b.add_box("SealGasketTop", (1.40, 0.016, 0.022), g2b(0.0, 2.335, -0.055), m["rubber_black"])

    # Heavy tread-plate full-depth threshold sill + both-side hazard lips + anti-slip ribs
    b.add_box("ThresholdSillBase", (1.50, 0.032, 0.64), g2b(0.0, 0.016, -0.18), m["tread_plate"], bevel=0.003)
    b.add_box("ThresholdHazardFront", (1.48, 0.016, 0.048), g2b(0.0, 0.009, -0.51), m["hazard_yellow"], bevel=0.0015)
    b.add_box("ThresholdHazardRear", (1.48, 0.016, 0.048), g2b(0.0, 0.009, 0.15), m["hazard_yellow"], bevel=0.0015)
    for ti in range(6):
        b.add_box(f"SillTreadRib_{ti}", (1.38, 0.008, 0.016), g2b(0.0, 0.034, -0.42 + ti * 0.095), m["forged_steel"])

    # Corner gussets (front & rear) + hydraulic closer header shoe
    for sx in (-1.0, 1.0):
        b.add_box(f"FrontTopGusset_{int(sx)}", (0.20, 0.20, 0.024), g2b(sx * 0.78, 2.40, -0.50), m["cast_iron"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.002)
        b.add_box(f"FrontBotGusset_{int(sx)}", (0.18, 0.20, 0.024), g2b(sx * 0.80, 0.12, -0.50), m["cast_iron"], bevel=0.002)
        b.add_box(f"RearTopGusset_{int(sx)}", (0.18, 0.18, 0.022), g2b(sx * 0.78, 2.40, 0.145), m["cast_iron"], rot=rot_g2b(0.0, 0.0, 45.0), bevel=0.002)
        b.add_box(f"RearBotGusset_{int(sx)}", (0.16, 0.18, 0.022), g2b(sx * 0.80, 0.11, 0.145), m["cast_iron"], bevel=0.002)
    b.add_box("CloserHeaderShoe", (0.14, 0.055, 0.045), g2b(0.08, 2.42, -0.47), m["cast_iron"])

    # 3 Heavy barrel hinge pins + brass endcaps + throat hinge brackets matching DoorLeaf GLB
    for hy in (0.40, 1.24, 2.04):
        b.add_cyl(f"BarrelPin_{int(hy*100)}", 0.032, 0.16, g2b(-0.73, hy, -0.17), m["cast_iron"], verts=18)
        b.add_cyl(f"HingeCapT_{int(hy*100)}", 0.024, 0.022, g2b(-0.73, hy + 0.09, -0.17), m["brass"], verts=16)
        b.add_cyl(f"HingeCapB_{int(hy*100)}", 0.024, 0.022, g2b(-0.73, hy - 0.09, -0.17), m["brass"], verts=16)
        b.add_box(f"HingeWallBridge_{int(hy*100)}", (0.08, 0.11, 0.14), g2b(-0.74, hy, -0.24), m["forged_steel"], bevel=0.002)
        b.add_hex_bolt(f"HingeBridgeBolt_{int(hy*100)}", 0.010, 0.016, g2b(-0.70, hy, -0.24), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Perimeter hex bolts (front jambs, rear jambs, headers, threshold)
    for sx in (-1.0, 1.0):
        for hy in (0.18, 0.56, 0.98, 1.40, 1.82, 2.22):
            b.add_hex_bolt(f"FrontJambBolt_{int(sx)}_{int(hy*100)}", 0.011, 0.016, g2b(sx * 0.80, hy, -0.506), m["forged_steel"])
            b.add_hex_bolt(f"RearJambBolt_{int(sx)}_{int(hy*100)}", 0.010, 0.014, g2b(sx * 0.795, hy, 0.146), m["forged_steel"])
    for hx in (-0.52, -0.18, 0.18, 0.52):
        b.add_hex_bolt(f"FrontHdrBolt_{int(hx*100)}", 0.011, 0.016, g2b(hx, 2.48, -0.512), m["forged_steel"])
        b.add_hex_bolt(f"RearHdrBolt_{int(hx*100)}", 0.010, 0.014, g2b(hx, 2.475, 0.150), m["forged_steel"])
    for tx in (-0.54, -0.18, 0.18, 0.54):
        b.add_hex_bolt(f"ThreshAnchorF_{int(tx*100)}", 0.009, 0.012, g2b(tx, 0.036, -0.45), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"ThreshAnchorR_{int(tx*100)}", 0.009, 0.012, g2b(tx, 0.036, 0.09), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(
        os.path.join(OUT_DIR, "soviet_stairwell_fire_door_frame.glb"),
        "StairwellDoorFrame",
        cube_size=0.60,
    )


# ==============================================================================
# 2. soviet_clearance_card_reader.glb
#    Wall-flush Z=0.0, front +Z, 0.30W x 0.46H x 0.13D
# ==============================================================================
def build_clearance_card_reader():
    b = CADBuilder("SovietClearanceCardReader")
    m = standard_mats(b)

    # Cast-iron wall mounting backplate + 4 mounting ears + corner brass bolts + rubber gasket
    b.add_box("MountBackplate", (0.28, 0.44, 0.018), g2b(0.0, 0.0, 0.009), m["cast_iron"], bevel=0.002)
    b.add_box("MountGasket", (0.26, 0.42, 0.008), g2b(0.0, 0.0, 0.020), m["rubber_black"], bevel=0.001)
    for ex in (-0.135, 0.135):
        for ey in (-0.195, 0.195):
            b.add_box(f"MountEar_{int(ex*1000)}_{int(ey*1000)}", (0.044, 0.044, 0.014), g2b(ex, ey, 0.007), m["forged_steel"], bevel=0.0015)
            b.add_hex_bolt(f"MountBolt_{int(ex*1000)}_{int(ey*1000)}", 0.008, 0.014, g2b(ex, ey, 0.018), m["brass"])

    # Main olive steel armored chassis + front stepped bezel + protective rain/dust hood
    b.add_box("MainChassisBody", (0.24, 0.39, 0.088), g2b(0.0, 0.0, 0.066), m["enamel_olive"], bevel=0.004)
    b.add_box("SideFinL", (0.014, 0.34, 0.064), g2b(-0.124, 0.0, 0.066), m["cast_iron"], bevel=0.0015)
    b.add_box("SideFinR", (0.014, 0.34, 0.064), g2b(0.124, 0.0, 0.066), m["cast_iron"], bevel=0.0015)
    b.add_box("TopProtectiveHood", (0.268, 0.022, 0.082), g2b(0.0, 0.202, 0.095), m["forged_steel"], rot=rot_g2b(8.0, 0.0, 0.0), bevel=0.002)
    b.add_box("HoodBracketL", (0.018, 0.056, 0.064), g2b(-0.122, 0.178, 0.084), m["cast_iron"], bevel=0.0015)
    b.add_box("HoodBracketR", (0.018, 0.056, 0.064), g2b(0.122, 0.178, 0.084), m["cast_iron"], bevel=0.0015)
    b.add_box("FrontFaceplate", (0.218, 0.366, 0.012), g2b(0.0, 0.0, 0.112), m["forged_steel"], bevel=0.002)

    # Front bezel retention screws
    for sx in (-0.098, 0.098):
        for sy in (-0.172, -0.020, 0.172):
            b.add_hex_bolt(f"FaceScrew_{int(sx*1000)}_{int(sy*1000)}", 0.0045, 0.008, g2b(sx, sy, 0.120), m["brass"])

    # Upper CRT / Nixie status screen bezel (cavity centered at (0.0, 0.092, 0.118) for live QuadMesh)
    b.add_box("ScreenRecessBack", (0.168, 0.084, 0.006), g2b(0.0, 0.092, 0.116), m["bakelite"], bevel=0.0)
    b.add_box("ScreenFrameT", (0.188, 0.016, 0.018), g2b(0.0, 0.138, 0.123), m["cast_iron"], bevel=0.0015)
    b.add_box("ScreenFrameB", (0.188, 0.016, 0.018), g2b(0.0, 0.046, 0.123), m["cast_iron"], bevel=0.0015)
    b.add_box("ScreenFrameL", (0.016, 0.076, 0.018), g2b(-0.086, 0.092, 0.123), m["cast_iron"], bevel=0.0015)
    b.add_box("ScreenFrameR", (0.016, 0.076, 0.018), g2b(0.086, 0.092, 0.123), m["cast_iron"], bevel=0.0015)

    # Dual caged status lamp bezels above screen (red / green jewels overridden live in GDScript)
    for jx, jtag, jmat in ((-0.056, "Red", m["jewel_red"]), (0.056, "Green", m["jewel_green"])):
        b.add_cyl(f"JewelCollar_{jtag}", 0.017, 0.014, g2b(jx, 0.166, 0.122), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
        b.add_torus(f"JewelGuardRing_{jtag}", 0.018, 0.0032, g2b(jx, 0.166, 0.130), m["chrome_bezel"], major_segs=20, minor_segs=8)
        b.add_sphere(f"JewelLamp_{jtag}", 0.011, g2b(jx, 0.166, 0.127), jmat, segs=14, rings=10)

    # Sculpted 3x4 Bakelite numeric keypad on left-center of faceplate
    b.add_box("KeypadTray", (0.104, 0.128, 0.012), g2b(-0.044, -0.046, 0.118), m["cast_iron"], bevel=0.002)
    for row in range(4):
        for col in range(3):
            kx = -0.076 + col * 0.032
            ky = -0.002 - row * 0.029
            b.add_box(f"KeyBase_{row}_{col}", (0.023, 0.021, 0.008), g2b(kx, ky, 0.125), m["forged_steel"], bevel=0.001)
            kmat = m["brass"] if (row == 3 and col == 2) else m["bakelite"]
            b.add_box(f"KeyCap_{row}_{col}", (0.019, 0.017, 0.009), g2b(kx, ky, 0.131), kmat, bevel=0.0015)

    # Right-side vertical clearance card swipe/insert slot throat + brass guides + wiper lips
    b.add_box("CardReaderBlock", (0.068, 0.138, 0.026), g2b(0.066, -0.046, 0.126), m["cast_iron"], bevel=0.003)
    b.add_box("CardGuideRailL", (0.014, 0.132, 0.014), g2b(0.048, -0.046, 0.141), m["brass"], bevel=0.0015)
    b.add_box("CardGuideRailR", (0.014, 0.132, 0.014), g2b(0.084, -0.046, 0.141), m["brass"], bevel=0.0015)
    b.add_box("CardSlotThroat", (0.016, 0.122, 0.016), g2b(0.066, -0.046, 0.140), m["bakelite"], bevel=0.001)
    b.add_box("CardWiperLipL", (0.005, 0.116, 0.010), g2b(0.056, -0.046, 0.145), m["rubber_black"])
    b.add_box("CardWiperLipR", (0.005, 0.116, 0.010), g2b(0.076, -0.046, 0.145), m["rubber_black"])
    for cy in (-0.104, -0.046, 0.012):
        b.add_hex_bolt(f"CardGuideBolt_{int(cy*1000)}", 0.004, 0.008, g2b(0.092, cy, 0.140), m["chrome_bezel"])

    # Lower acoustic buzzer louver grille + riveted ID plate pad
    b.add_box("BuzzerRecess", (0.168, 0.052, 0.010), g2b(0.0, -0.144, 0.118), m["bakelite"], bevel=0.001)
    for li in range(5):
        lx = -0.064 + li * 0.032
        b.add_box(f"BuzzerLouver_{li}", (0.022, 0.042, 0.008), g2b(lx, -0.144, 0.123), m["forged_steel"], rot=rot_g2b(0.0, 22.0, 0.0), bevel=0.001)
    b.add_box("ReaderPlaquePad", (0.19, 0.030, 0.008), g2b(0.0, 0.022, 0.119), m["cast_iron"], bevel=0.001)

    # Top & bottom armored cable glands + rigid galvanized conduit stubs & wall clamps
    for sy_g, tag_g in ((0.205, "Top"), (-0.205, "Bot")):
        b.add_cyl(f"ConduitGland_{tag_g}", 0.022, 0.032, g2b(0.04, sy_g, 0.055), m["brass"], verts=16)
        b.add_hex_bolt(f"GlandNut_{tag_g}", 0.020, 0.018, g2b(0.04, sy_g + (0.020 if sy_g > 0 else -0.020), 0.055), m["forged_steel"], rot=(0.0, 0.0, 0.0))
    b.add_cyl("ConduitRiser", 0.014, 0.65, g2b(0.04, 0.54, 0.055), m["galvanized_steel"], verts=14)
    b.add_cyl("ConduitDrop", 0.014, 0.55, g2b(0.04, -0.49, 0.055), m["galvanized_steel"], verts=14)
    for clamp_y in (-0.65, -0.38, 0.38, 0.72):
        b.add_box(f"ConduitClamp_{int(clamp_y*100)}", (0.052, 0.024, 0.034), g2b(0.04, clamp_y, 0.038), m["cast_iron"], bevel=0.0015)
        b.add_hex_bolt(f"ClampBoltL_{int(clamp_y*100)}", 0.0045, 0.010, g2b(0.018, clamp_y, 0.056), m["brass"])
        b.add_hex_bolt(f"ClampBoltR_{int(clamp_y*100)}", 0.0045, 0.010, g2b(0.062, clamp_y, 0.056), m["brass"])

    return b.finalize_and_export(
        os.path.join(OUT_DIR, "soviet_clearance_card_reader.glb"),
        "ClearanceCardReader",
        cube_size=0.35,
    )


if __name__ == "__main__":
    res = [
        build_stairwell_fire_door_frame(),
        build_clearance_card_reader(),
    ]
    print("[CAD-FORGE] Completed:", res)
