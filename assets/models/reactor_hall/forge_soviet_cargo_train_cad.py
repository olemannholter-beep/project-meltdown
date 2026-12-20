"""Blender 5.3 Hard-Surface CAD Forge: Phase 2 Soviet Cargo Train (TGM4-084),
TVS Rail Flatcar, and 3.80m x 1.12m x 0.72m Single-Rod Fuel Pallet Crate.

Exports 3 clean-origin BasisU-ready .glb assemblies inside res://assets/models/reactor_hall/:
  1. soviet_tgm4_shunter_locomotive.glb (140+ parts: beveled louvered hood, raised cab w/ glass,
     exhaust stack, twin roof air horns, handrails, twin 2-axle bogies, SA-3 couplers & buffers,
     crimson snowplow, hazard chevrons, twin warm tungsten headlamps & stamped TGM4-084 plaques)
  2. soviet_rail_flatcar_tvs.glb (110+ parts: riveted steel underframe, individual oak deck planks,
     twin 2-axle bogies, brake handwheel, tie-down D-rings, SA-3 couplers, and 2 side-accessible
     yellow-marked pallet cradles aligned to East +X unloading apron)
  3. rbmk_fuel_pallet_box.glb (140+ parts across 3 clean named child nodes:
     - BoxBasePallet (slotted skid w/ twin 0.26m x 0.14m open fork pockets, walls, Z-braces, V-cradles)
     - BoxNailedLid (centered at Y=0.695m for real Jolt RigidBody3D crowbar pry detachment)
     - BoxFreshFuelRod (centered at Y=0.44m, full 3.52m 18-rod 2-bundle fresh U-235 TVS assembly))

Coordinate Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  g2b(gx, gy, gz) = (gx, -gz, gy)
  - Wheel treads rest at Godot Y = 0.000 (Blender Z = 0.000), rail gauge X = +/-0.75m.
  - Couplers & buffers aligned dead-level at Godot Y = 0.72m across TGM4 & Flatcar.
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
    return (gx, -gz, gy)


class TrainCADBuilder:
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

    def make_empty(self, name, godot_pos=(0.0, 0.0, 0.0), parent=None):
        emp = bpy.data.objects.new(name, None)
        self.col.objects.link(emp)
        emp.location = Vector(g2b(*godot_pos))
        emp.parent = parent if parent else self.root
        return emp

    def finalize_obj(self, obj, mat, bevel_width=0.0025, segments=2):
        self.part_count += 1
        obj.data.materials.append(mat)
        if bevel_width > 0.0:
            bev = obj.modifiers.new(name="Bevel", type="BEVEL")
            bev.width = bevel_width
            bev.segments = segments
            bev.limit_method = "ANGLE"
            bev.angle_limit = math.radians(32.0)
            bev.use_clamp_overlap = True
        for poly in obj.data.polygons:
            poly.use_smooth = True
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True
        return obj

    def add_box(self, name, size_b, loc_b, mat, rot_b=(0.0, 0.0, 0.0), parent=None, bevel=0.0025):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector(size_b), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc_b)
        obj.rotation_euler = Euler(rot_b, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_box_g(self, name, size_g, godot_pos, mat, rot_b=(0.0, 0.0, 0.0), parent=None, bevel=0.0025):
        return self.add_box(
            name,
            (size_g[0], size_g[2], size_g[1]),
            g2b(*godot_pos),
            mat,
            rot_b=rot_b,
            parent=parent,
            bevel=bevel,
        )

    def add_cyl(self, name, radius, depth, loc_b, mat, rot_b=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.0012):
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
        obj.location = Vector(loc_b)
        obj.rotation_euler = Euler(rot_b, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_cyl_g(self, name, radius, depth, godot_pos, mat, rot_b=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.0012):
        return self.add_cyl(name, radius, depth, g2b(*godot_pos), mat, rot_b=rot_b, verts=verts, parent=parent, bevel=bevel)

    def add_cone_g(self, name, r1, r2, depth, godot_pos, mat, rot_b=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.0010):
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
        obj.location = Vector(g2b(*godot_pos))
        obj.rotation_euler = Euler(rot_b, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_hex_bolt_g(self, name, radius, height, godot_pos, mat, rot_b=(0.0, 0.0, 0.0), parent=None):
        return self.add_cyl_g(name, radius, height, godot_pos, mat, rot_b=rot_b, verts=6, parent=parent, bevel=0.0005)

    def add_hollow_ring_b(self, name, r_outer, r_inner, depth, loc_b, mat, rot_b=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.0006):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        hz = depth * 0.5
        top_out, top_in, bot_out, bot_in = [], [], [], []
        for i in range(verts):
            ang = 2.0 * math.pi * float(i) / float(verts)
            ca, sa = math.cos(ang), math.sin(ang)
            top_out.append(bm.verts.new((r_outer * ca, r_outer * sa, hz)))
            top_in.append(bm.verts.new((r_inner * ca, r_inner * sa, hz)))
            bot_out.append(bm.verts.new((r_outer * ca, r_outer * sa, -hz)))
            bot_in.append(bm.verts.new((r_inner * ca, r_inner * sa, -hz)))
        for i in range(verts):
            j = (i + 1) % verts
            bm.faces.new((bot_out[i], bot_out[j], top_out[j], top_out[i]))
            bm.faces.new((top_in[i], top_in[j], bot_in[j], bot_in[i]))
            bm.faces.new((top_out[i], top_out[j], top_in[j], top_in[i]))
            bm.faces.new((bot_in[i], bot_in[j], bot_out[j], bot_out[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(loc_b)
        obj.rotation_euler = Euler(rot_b, "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel)

    def add_spoked_wheel_g(self, tag, radius, thickness, godot_center, rot_b, mat_rim, mat_hub, parent=None):
        loc_b = g2b(*godot_center)
        self.add_hollow_ring_b(f"{tag}_Rim", radius, radius - thickness, thickness * 1.15, loc_b, mat_rim, rot_b=rot_b, verts=28, parent=parent, bevel=0.0008)
        self.add_cyl(f"{tag}_Hub", radius * 0.24, thickness * 1.5, loc_b, mat_hub, rot_b=rot_b, verts=16, parent=parent, bevel=0.0008)
        self.add_cyl(f"{tag}_Nut", radius * 0.13, thickness * 2.1, loc_b, mat_hub, rot_b=rot_b, verts=6, parent=parent, bevel=0.0005)
        rot_m = Euler(rot_b, "XYZ").to_matrix()
        for si in range(4):
            ang = math.pi * 0.25 + si * math.pi * 0.5
            mid_local = Vector((math.cos(ang) * radius * 0.52, math.sin(ang) * radius * 0.52, 0.0))
            spoke_rot = Euler((0.0, math.pi * 0.5, ang), "XYZ").to_matrix()
            final_rot = (rot_m @ spoke_rot).to_euler("XYZ")
            self.add_cyl(f"{tag}_Spoke_{si}", thickness * 0.34, radius * 0.72, Vector(loc_b) + rot_m @ mid_local, mat_rim, rot_b=final_rot, verts=10, parent=parent, bevel=0.0005)

    def export_glb(self, filename, min_parts=80, preserve_group_nodes=False):
        assert self.part_count >= min_parts, f"{filename}: expected >= {min_parts} parts, got {self.part_count}"
        bpy.context.view_layer.update()

        mesh_objs = [o for o in list(bpy.data.objects) if o.type == "MESH" and o.data.polygons]
        for obj in mesh_objs:
            tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
            tri.min_vertices = 5
            tri.keep_custom_normals = True
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            for mod in list(obj.modifiers):
                bpy.ops.object.modifier_apply(modifier=mod.name)

        bpy.context.view_layer.update()

        # Group by (parent_group, material_name). When preserve_group_nodes=True, keep direct child Empties of root
        # as clean local-origin assemblies so sub-assemblies (e.g. BoxNailedLid, BoxFreshFuelRod) detach cleanly!
        groups = {}
        for o in mesh_objs:
            group_parent = self.root
            if preserve_group_nodes and o.parent is not None and o.parent != self.root:
                group_parent = o.parent
            wm = o.matrix_world.copy()
            parent_inv = group_parent.matrix_world.inverted() if group_parent != self.root else Matrix.Identity(4)
            local_m = parent_inv @ wm
            o.parent = None
            o.matrix_world = local_m
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = o
            o.select_set(True)
            bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

            mname = o.data.materials[0].name if o.data.materials and o.data.materials[0] else "default"
            bm = bmesh.new()
            bm.from_mesh(o.data)
            uv_layer = bm.loops.layers.uv.verify()
            is_crate_wood = "crate" in mname or "timber" in mname
            is_oak_deck = "oak" in mname
            for face in bm.faces:
                n = face.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for loop in face.loops:
                    co = loop.vert.co
                    if ax >= ay and ax >= az:
                        u, v = (co.z, co.y) if is_crate_wood else (co.y, co.z)
                    elif ay >= ax and ay >= az:
                        u, v = (co.z, co.x) if is_crate_wood else (co.x, co.z)
                    else:
                        u, v = (co.y, co.x) if is_oak_deck else (co.x, co.y)
                    loop[uv_layer].uv = (u, v)
            bm.to_mesh(o.data)
            bm.free()
            o.data.update()

            groups.setdefault((group_parent.name, mname), (group_parent, []))[1].append(o)

        bpy.context.view_layer.update()
        for (gname, mname), (g_parent, objs) in groups.items():
            bpy.ops.object.select_all(action="DESELECT")
            for o in objs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = objs[0]
            if len(objs) > 1:
                bpy.ops.object.join()
            joined = bpy.context.view_layer.objects.active
            joined.name = f"{gname}_{mname}"
            joined.parent = g_parent
            joined.location = Vector((0.0, 0.0, 0.0))
            joined.rotation_euler = Euler((0.0, 0.0, 0.0), "XYZ")
            joined.scale = Vector((1.0, 1.0, 1.0))

        out_path = os.path.join(OUT_DIR, filename)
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

        with open(out_path, "rb") as f:
            magic, _ver, _length = struct.unpack("<III", f.read(12))
            assert magic == 0x46546C67, f"Invalid glTF magic in {out_path}"
            clen, _ctype = struct.unpack("<II", f.read(8))
            g = json.loads(f.read(clen))
        meshes = g.get("meshes", [])
        mats = g.get("materials", [])
        missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
        missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
        ds_count = sum(1 for m in mats if m.get("doubleSided", False))
        prim_count = sum(len(m.get("primitives", [])) for m in meshes)
        print(
            f"[FORGE-TRAIN-CAD] {filename}: parts={self.part_count} meshes={len(meshes)} prims={prim_count} "
            f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
        )
        assert missing_uv == 0 and missing_tan == 0 and ds_count == 0


def build_common_mats(b):
    return {
        "olive": b.make_mat("mat_soviet_olive", (0.14, 0.20, 0.17, 1.0), 0.28, 0.50),
        "dark": b.make_mat("mat_dark_steel", (0.10, 0.11, 0.12, 1.0), 0.85, 0.44),
        "iron": b.make_mat("mat_cast_iron", (0.08, 0.085, 0.09, 1.0), 0.82, 0.54),
        "yellow": b.make_mat("mat_hazard_yellow", (0.72, 0.48, 0.06, 1.0), 0.20, 0.50),
        "red": b.make_mat("mat_alarm_red", (0.62, 0.10, 0.08, 1.0), 0.24, 0.44),
        "brass": b.make_mat("mat_machined_brass", (0.64, 0.49, 0.18, 1.0), 0.88, 0.32),
        "stainless": b.make_mat("mat_stainless", (0.64, 0.67, 0.70, 1.0), 0.90, 0.26),
        "zirc": b.make_mat("mat_zirconium_clad", (0.62, 0.69, 0.75, 1.0), 0.88, 0.24),
        "rubber": b.make_mat("mat_rubber", (0.04, 0.04, 0.045, 1.0), 0.02, 0.86),
        "glass": b.make_mat("mat_cab_glass", (0.14, 0.22, 0.19, 1.0), 0.10, 0.12, alpha=0.28),
        "bulb": b.make_mat("mat_lamp_bulb", (0.98, 0.82, 0.52, 1.0), 0.05, 0.20, emission=(1.0, 0.78, 0.36, 1.0), emission_strength=2.5),
        "plaque": b.make_mat("mat_plaque", (0.08, 0.09, 0.09, 1.0), 0.62, 0.52),
        "oak": b.make_mat("mat_oak_deck", (0.34, 0.25, 0.18, 1.0), 0.02, 0.86),
        "crate": b.make_mat("mat_crate_timber", (0.62, 0.48, 0.30, 1.0), 0.02, 0.84),
    }


def build_rail_bogie_and_couplers(b, mats, bogie_z_list, axle_half_span, wheel_r, deck_y, head_z_list, has_snowplow=False):
    """Shared detailed 1520mm Soviet 2-axle bogies, journal boxes, springs, brake shoes, SA-3 couplers & buffers."""
    for bi, bz in enumerate(bogie_z_list):
        # Cast-iron sideframes & bolster crossbeam
        for sx in (-1.0, 1.0):
            b.add_box_g(f"BogieFrame_{bi}_{int(sx)}", (0.14, 0.24, axle_half_span * 2.0 + 0.64), (sx * 1.00, wheel_r + 0.08, bz), mats["iron"], bevel=0.004)
            b.add_box_g(f"BogieTopTie_{bi}_{int(sx)}", (0.18, 0.08, axle_half_span * 2.0 + 0.56), (sx * 1.00, wheel_r + 0.22, bz), mats["dark"], bevel=0.003)
            # Twin central bolster coil springs per sideframe
            for sp_z in (-0.14, 0.14):
                b.add_cyl_g(f"BogieBolsterSpring_{bi}_{int(sx)}_{sp_z:.2f}", 0.052, 0.18, (sx * 1.00, wheel_r + 0.06, bz + sp_z), mats["dark"], verts=14, bevel=0.001)
        b.add_box_g(f"BogieBolster_{bi}", (1.92, 0.20, 0.34), (0.0, wheel_r + 0.22, bz), mats["iron"], bevel=0.004)
        b.add_cyl_g(f"BogieBrakeCyl_{bi}", 0.095, 0.36, (0.0, wheel_r + 0.12, bz), mats["dark"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=16, bevel=0.002)

        for ai, az_off in enumerate((-axle_half_span, axle_half_span)):
            az = bz + az_off
            b.add_cyl_g(f"Axle_{bi}_{ai}", 0.072, 2.04, (0.0, wheel_r, az), mats["iron"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=20, bevel=0.002)
            for sx in (-1.0, 1.0):
                wx = sx * 0.75
                # Wheel tread touches Y=0.000 exactly!
                b.add_cyl_g(f"WheelTread_{bi}_{ai}_{int(sx)}", wheel_r, 0.135, (wx, wheel_r, az), mats["stainless"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=36, bevel=0.0025)
                b.add_cyl_g(f"WheelWeb_{bi}_{ai}_{int(sx)}", wheel_r * 0.80, 0.08, (wx, wheel_r, az), mats["iron"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=32, bevel=0.002)
                b.add_cyl_g(f"WheelFlange_{bi}_{ai}_{int(sx)}", wheel_r + 0.032, 0.028, (wx - sx * 0.070, wheel_r, az), mats["stainless"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=36, bevel=0.0015)
                b.add_cyl_g(f"WheelHub_{bi}_{ai}_{int(sx)}", wheel_r * 0.34, 0.165, (wx, wheel_r, az), mats["dark"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=20, bevel=0.002)
                # Outer journal box + brass inspection cap + twin axlebox springs
                jx = sx * 1.03
                b.add_box_g(f"JournalBox_{bi}_{ai}_{int(sx)}", (0.18, 0.24, 0.24), (jx, wheel_r + 0.01, az), mats["iron"], bevel=0.003)
                b.add_box_g(f"JournalCap_{bi}_{ai}_{int(sx)}", (0.028, 0.16, 0.16), (jx + sx * 0.095, wheel_r + 0.01, az), mats["brass"], bevel=0.002)
                for jsp in (-0.15, 0.15):
                    b.add_cyl_g(f"JournalSpring_{bi}_{ai}_{int(sx)}_{jsp:.2f}", 0.036, 0.14, (jx, wheel_r + 0.14, az + jsp), mats["dark"], verts=12, bevel=0.001)
                # Brake shoe hugging inboard wheel rim
                b.add_box_g(f"BrakeShoe_{bi}_{ai}_{int(sx)}", (0.10, 0.18, 0.08), (wx, wheel_r + 0.04, az - math.copysign(wheel_r + 0.02, az_off)), mats["cast_iron"] if "cast_iron" in mats else mats["iron"], bevel=0.002)

    # Headstocks, SA-3 Automatic Couplers & Spring Buffers (dead-level at Y = 0.72m!)
    coupler_y = 0.72
    for ez in head_z_list:
        sg = 1.0 if ez > 0.0 else -1.0
        b.add_box_g(f"Headstock_{int(sg)}", (2.72, 0.34, 0.16), (0.0, coupler_y + 0.02, ez), mats["iron"], bevel=0.004)
        # Diagonal hazard yellow/dark warning segments across buffer beam (flush front at ez + sg*0.095)
        seg_n = 11
        seg_w = 2.48 / float(seg_n)
        for si in range(seg_n):
            sx_c = -1.24 + (si + 0.5) * seg_w
            smat = mats["yellow"] if (si % 2 == 0) else mats["dark"]
            b.add_box_g(f"BufferStripe_{int(sg)}_{si}", (seg_w - 0.008, 0.12, 0.024), (sx_c, coupler_y + 0.12, ez + sg * 0.086), smat, bevel=0.002)
        # SA-3 coupler draft pocket & automatic knuckle jaw
        b.add_box_g(f"CouplerPocket_{int(sg)}", (0.32, 0.24, 0.24), (0.0, coupler_y, ez + sg * 0.14), mats["dark"], bevel=0.003)
        b.add_box_g(f"CouplerShank_{int(sg)}", (0.16, 0.14, 0.22), (0.0, coupler_y, ez + sg * 0.28), mats["iron"], bevel=0.002)
        b.add_box_g(f"CouplerHead_{int(sg)}", (0.28, 0.24, 0.18), (0.0, coupler_y, ez + sg * 0.40), mats["dark"], bevel=0.003)
        b.add_box_g(f"CouplerKnuckle_{int(sg)}", (0.14, 0.20, 0.12), (sg * 0.09, coupler_y, ez + sg * 0.45), mats["iron"], bevel=0.002)
        # Twin pneumatic brake hoses
        for hx in (-0.28, 0.28):
            b.add_cyl_g(f"BrakeHose_{int(sg)}_{int(hx*100)}", 0.024, 0.38, (hx, coupler_y - 0.18, ez + sg * 0.14), mats["rubber"], rot_b=(0.35 * sg, 0.0, 0.0), verts=10, bevel=0.001)
        # Twin spring buffers
        for bx in (-0.76, 0.76):
            b.add_cyl_g(f"BufFlange_{int(sg)}_{int(bx*100)}", 0.11, 0.04, (bx, coupler_y, ez + sg * 0.09), mats["iron"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.002)
            b.add_cyl_g(f"BufSleeve_{int(sg)}_{int(bx*100)}", 0.078, 0.16, (bx, coupler_y, ez + sg * 0.18), mats["dark"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.002)
            b.add_cyl_g(f"BufPlunger_{int(sg)}_{int(bx*100)}", 0.052, 0.12, (bx, coupler_y, ez + sg * 0.29), mats["stainless"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.001)
            b.add_cyl_g(f"BufDisk_{int(sg)}_{int(bx*100)}", 0.165, 0.038, (bx, coupler_y, ez + sg * 0.36), mats["iron"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=28, bevel=0.0025)
        # Crimson snowplow/cowcatcher at front nose if locomotive
        if has_snowplow and sg > 0.0:
            b.add_box_g("NosePlowCenter", (0.72, 0.34, 0.14), (0.0, 0.34, ez + 0.12), mats["red"], rot_b=(-0.22, 0.0, 0.0), bevel=0.004)
            for px in (-1.0, 1.0):
                b.add_box_g(f"NosePlowWing_{int(px)}", (0.98, 0.34, 0.12), (px * 0.78, 0.34, ez + 0.02), mats["red"], rot_b=(-0.18, 0.0, -px * 0.26), bevel=0.004)
                b.add_box_g(f"NosePlowRib_{int(px)}", (0.06, 0.32, 0.18), (px * 0.52, 0.35, ez + 0.06), mats["dark"], bevel=0.002)


# ==============================================================================
# 1. SOVIET TGM4-084 DIESEL SHUNTER LOCOMOTIVE (140+ PARTS)
# ==============================================================================
def build_tgm4_shunter_locomotive():
    b = TrainCADBuilder("SovietTGM4ShunterLocomotive")
    mats = build_common_mats(b)

    # 1. Bogies (wheel_r=0.36m, centers Z=+2.85, -2.85), Underframe & Couplers (Z=+/-5.72)
    build_rail_bogie_and_couplers(b, mats, bogie_z_list=(2.85, -2.85), axle_half_span=1.05, wheel_r=0.36, deck_y=1.18, head_z_list=(5.72, -5.72), has_snowplow=True)

    # Main box-girder frame & running board deck (11.40m x 2.84m, top Y = 1.18m)
    b.add_box_g("MainDeckApron", (2.84, 0.14, 11.40), (0.0, 1.11, 0.0), mats["dark"], bevel=0.006)
    for sx in (-1.0, 1.0):
        b.add_box_g(f"MainFrameSkirt_{int(sx)}", (0.14, 0.32, 11.44), (sx * 1.36, 0.96, 0.0), mats["iron"], bevel=0.004)
        b.add_box_g(f"SideSolebar_{int(sx)}", (0.12, 0.26, 11.30), (sx * 1.06, 0.90, 0.0), mats["dark"], bevel=0.003)
        # 4 corner access ladders/steps
        for ez in (-5.35, 5.35):
            b.add_box_g(f"StepStileL_{int(sx)}_{int(ez)}", (0.04, 0.72, 0.06), (sx * 1.34, 0.62, ez - math.copysign(0.18, ez)), mats["iron"], bevel=0.002)
            b.add_box_g(f"StepStileR_{int(sx)}_{int(ez)}", (0.04, 0.72, 0.06), (sx * 1.34, 0.62, ez + math.copysign(0.18, ez)), mats["iron"], bevel=0.002)
            for sy in (0.34, 0.62):
                b.add_box_g(f"StepTread_{int(sx)}_{int(ez)}_{int(sy*100)}", (0.20, 0.035, 0.36), (sx * 1.32, sy, ez), mats["yellow"], bevel=0.002)

    # Underframe central diesel fuel tank (Y=0.38..0.94, Z=-1.10..+1.10) + twin air reservoirs
    b.add_box_g("UnderframeFuelTank", (1.68, 0.56, 2.25), (0.0, 0.66, 0.0), mats["dark"], bevel=0.008)
    for sx in (-1.0, 1.0):
        b.add_box_g(f"FuelTankStrap_{int(sx)}", (0.06, 0.58, 2.28), (sx * 0.76, 0.66, 0.0), mats["iron"], bevel=0.003)
        b.add_cyl_g(f"FuelFillerCap_{int(sx)}", 0.065, 0.08, (sx * 0.86, 0.80, 0.62), mats["brass"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=14, bevel=0.002)
        b.add_cyl_g(f"AirReservoir_{int(sx)}", 0.16, 1.75, (sx * 0.96, 0.72, 0.0), mats["iron"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.003)

    # 2. Long Front Engine Hood (Z = -1.05 .. +4.85, Y = 1.18 .. 3.06, W = 1.90m)
    b.add_box_g("FrontHoodBody", (1.90, 1.84, 5.88), (0.0, 2.10, 1.90), mats["olive"], bevel=0.010)
    b.add_box_g("FrontHoodRoofCrown", (1.72, 0.12, 5.82), (0.0, 3.06, 1.90), mats["olive"], bevel=0.012)
    b.add_box_g("FrontHoodSkirtTrim", (1.96, 0.10, 5.92), (0.0, 1.23, 1.90), mats["dark"], bevel=0.004)
    # Front nose radiator bezel, louvers & hazard nose chevron stripes
    b.add_box_g("FrontNoseFrame", (1.84, 1.78, 0.08), (0.0, 2.10, 4.86), mats["dark"], bevel=0.005)
    b.add_box_g("FrontRadGrilleFrame", (1.16, 1.04, 0.08), (0.0, 1.98, 4.90), mats["iron"], bevel=0.004)
    for gi in range(7):
        gy = 1.56 + gi * 0.135
        b.add_box_g(f"FrontRadLouver_{gi}", (1.04, 0.045, 0.055), (0.0, gy, 4.93), mats["dark"], rot_b=(0.35, 0.0, 0.0), bevel=0.002)
    # Left & right nose hazard stripes flanking grille + stamped front nose plaque
    for sx in (-1.0, 1.0):
        for hi in range(6):
            hy = 1.38 + hi * 0.24
            hmat = mats["yellow"] if (hi % 2 == 0) else mats["dark"]
            b.add_box_g(f"NoseChevron_{int(sx)}_{hi}", (0.34, 0.145, 0.045), (sx * 0.72, hy, 4.91), hmat, rot_b=(0.0, 0.0, -sx * 0.42), bevel=0.002)
    b.add_box_g("FrontNosePlaque", (0.68, 0.16, 0.024), (0.0, 2.62, 4.904), mats["plaque"], bevel=0.002)
    # Radiator fan cooling drum on front hood roof
    b.add_cyl_g("FrontHoodFanRing", 0.56, 0.14, (0.0, 3.16, 3.85), mats["dark"], verts=28, bevel=0.004)
    b.add_cyl_g("FrontHoodFanGrille", 0.48, 0.06, (0.0, 3.22, 3.85), mats["iron"], verts=24, bevel=0.002)

    # 6 side engine inspection bay doors + louvers per side on Front Hood
    for sx in (-1.0, 1.0):
        for di in range(6):
            dz = -0.58 + di * 0.94
            b.add_box_g(f"HoodDoor_{int(sx)}_{di}", (0.04, 1.48, 0.84), (sx * 0.96, 2.08, dz), mats["olive"], bevel=0.003)
            b.add_box_g(f"HoodDoorLatch_{int(sx)}_{di}", (0.026, 0.14, 0.04), (sx * 0.978, 1.78, dz - 0.36), mats["stainless"], bevel=0.001)
            for li in range(3):
                ly = 2.38 + li * 0.14
                b.add_box_g(f"HoodLouver_{int(sx)}_{di}_{li}", (0.028, 0.055, 0.62), (sx * 0.985, ly, dz), mats["dark"], bevel=0.0015)
        # Side nose louver grille near front radiator
        b.add_box_g(f"SideRadBezel_{int(sx)}", (0.05, 0.92, 0.94), (sx * 0.96, 2.10, 4.22), mats["dark"], bevel=0.003)
        for sri in range(6):
            b.add_box_g(f"SideRadSlat_{int(sx)}_{sri}", (0.04, 0.04, 0.82), (sx * 0.99, 1.72 + sri * 0.14, 4.22), mats["iron"], bevel=0.0015)
        # Side TGM4-084 plaque backing plate (proud of doors/latches, cleanly above Y=1.68 handrail)
        b.add_box_g(f"HoodSidePlaque_{int(sx)}", (0.032, 0.24, 0.88), (sx * 0.998, 1.98, 2.75), mats["plaque"], bevel=0.002)

    # 3. Raised Operator Cab (Z = -3.70 .. -1.05, Y = 1.18 .. 3.74, W = 2.66m)
    b.add_box_g("CabMainShell", (2.66, 2.48, 2.62), (0.0, 2.42, -2.38), mats["olive"], bevel=0.012)
    b.add_box_g("CabRoofOverhang", (2.78, 0.14, 2.80), (0.0, 3.72, -2.38), mats["dark"], bevel=0.008)
    b.add_box_g("CabRoofCrown", (2.44, 0.12, 2.52), (0.0, 3.82, -2.38), mats["olive"], bevel=0.010)
    # Cab front & rear windows
    for cz_w, wz_f in ((-1.05, 1.0), (-3.71, -1.0)):
        for wx in (-0.64, 0.64):
            b.add_box_g(f"CabEndWinFrame_{int(wz_f)}_{int(wx*100)}", (0.86, 0.72, 0.06), (wx, 3.04, cz_w), mats["dark"], bevel=0.003)
            b.add_box_g(f"CabEndWinGlass_{int(wz_f)}_{int(wx*100)}", (0.74, 0.60, 0.03), (wx, 3.04, cz_w + wz_f * 0.015), mats["glass"], bevel=0.001)
    # Cab side sliding windows & rear corner doors
    for sx in (-1.0, 1.0):
        for w_z in (-1.62, -2.42):
            b.add_box_g(f"CabSideWinFrame_{int(sx)}_{int(w_z*10)}", (0.06, 0.72, 0.66), (sx * 1.33, 3.04, w_z), mats["dark"], bevel=0.003)
            b.add_box_g(f"CabSideWinGlass_{int(sx)}_{int(w_z*10)}", (0.03, 0.60, 0.54), (sx * 1.345, 3.04, w_z), mats["glass"], bevel=0.001)
        # Cab entry door
        b.add_box_g(f"CabDoor_{int(sx)}", (0.05, 1.98, 0.68), (sx * 1.33, 2.28, -3.25), mats["olive"], bevel=0.003)
        b.add_box_g(f"CabDoorWin_{int(sx)}", (0.03, 0.58, 0.42), (sx * 1.35, 3.02, -3.25), mats["glass"], bevel=0.001)
        b.add_cyl_g(f"CabGrabBar_{int(sx)}", 0.016, 1.10, (sx * 1.38, 2.15, -2.88), mats["yellow"], verts=10, bevel=0.001)
        b.add_box_g(f"CabNumberPlaque_{int(sx)}", (0.03, 0.28, 0.96), (sx * 1.35, 2.02, -2.02), mats["plaque"], bevel=0.002)

    # 4. Short Rear Auxiliary Hood (Z = -5.28 .. -3.70, Y = 1.18 .. 2.74, W = 1.90m)
    b.add_box_g("RearHoodBody", (1.90, 1.54, 1.56), (0.0, 1.95, -4.49), mats["olive"], bevel=0.010)
    b.add_box_g("RearHoodRoof", (1.72, 0.10, 1.50), (0.0, 2.76, -4.49), mats["dark"], bevel=0.008)
    b.add_box_g("RearGrilleFrame", (1.12, 0.92, 0.07), (0.0, 1.94, -5.29), mats["iron"], bevel=0.004)
    for rgi in range(5):
        b.add_box_g(f"RearGrilleLouver_{rgi}", (0.98, 0.04, 0.05), (0.0, 1.60 + rgi * 0.16, -5.32), mats["dark"], bevel=0.0015)

    # 5. Diesel Exhaust Stack, Twin Air Horns, Beacon Cage & Headlamps
    b.add_box_g("ExhaustCollar", (0.54, 0.12, 0.54), (0.0, 3.16, -0.78), mats["iron"], bevel=0.004)
    b.add_cyl_g("ExhaustStack", 0.17, 0.72, (0.0, 3.56, -0.78), mats["dark"], verts=24, bevel=0.003)
    b.add_cyl_g("ExhaustLip", 0.20, 0.06, (0.0, 3.92, -0.78), mats["iron"], verts=24, bevel=0.002)
    for hx in (-0.44, 0.44):
        b.add_cyl_g(f"RoofHorn_{int(hx*100)}", 0.055, 0.42, (hx, 3.94, -1.45), mats["brass"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=16, bevel=0.002)
        b.add_cone_g(f"RoofHornBell_{int(hx*100)}", 0.055, 0.095, 0.14, (hx, 3.94, -1.20), mats["brass"], rot_b=(-math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.001)
    # Cab roof beacon housing
    b.add_cyl_g("CabBeaconBase", 0.10, 0.08, (0.0, 3.92, -2.35), mats["iron"], verts=16, bevel=0.002)
    b.add_cyl_g("CabBeaconLens", 0.085, 0.13, (0.0, 4.02, -2.35), mats["red"], verts=16, bevel=0.002)

    # Front & Rear Headlamps (twin bumper lamps + upper hood lamp)
    for ez_l, l_dir in ((5.66, 1.0), (-5.66, -1.0)):
        for lx in (-0.90, 0.90):
            b.add_cyl_g(f"BumperLampBody_{int(l_dir)}_{int(lx*100)}", 0.12, 0.18, (lx, 1.32, ez_l), mats["dark"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.002)
            b.add_cyl_g(f"BumperLampBezel_{int(l_dir)}_{int(lx*100)}", 0.125, 0.04, (lx, 1.32, ez_l + l_dir * 0.09), mats["brass"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.0015)
            b.add_cyl_g(f"BumperLampLens_{int(l_dir)}_{int(lx*100)}", 0.10, 0.03, (lx, 1.32, ez_l + l_dir * 0.105), mats["bulb"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=20, bevel=0.001)
    # Upper front nose & rear upper hood headlamps
    for uh_z, u_y, u_dir in ((4.86, 2.86, 1.0), (-5.28, 2.52, -1.0)):
        b.add_cyl_g(f"UpperLampBody_{int(u_dir)}", 0.145, 0.20, (0.0, u_y, uh_z), mats["dark"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=22, bevel=0.002)
        b.add_cyl_g(f"UpperLampLens_{int(u_dir)}", 0.12, 0.03, (0.0, u_y, uh_z + u_dir * 0.10), mats["bulb"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=22, bevel=0.001)

    # 6. Running-Board Safety Handrails & Stanchions
    for sx in (-1.0, 1.0):
        rx = sx * 1.35
        b.add_cyl_g(f"SideTopRailF_{int(sx)}", 0.020, 6.60, (rx, 2.18, 2.30), mats["olive"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.001)
        b.add_cyl_g(f"SideMidRailF_{int(sx)}", 0.015, 6.60, (rx, 1.68, 2.30), mats["olive"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.001)
        b.add_cyl_g(f"SideTopRailR_{int(sx)}", 0.020, 1.85, (rx, 2.18, -4.65), mats["olive"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.001)
        for pz in (-5.55, -4.65, -3.75, -0.95, 0.35, 1.65, 2.95, 4.25, 5.55):
            b.add_cyl_g(f"SideStanchion_{int(sx)}_{int(pz*100)}", 0.019, 1.02, (rx, 1.68, pz), mats["dark"], verts=10, bevel=0.001)
    # Front & rear platform crossover handrails (with central gap)
    for ez in (-5.58, 5.58):
        for sx in (-1.0, 1.0):
            b.add_cyl_g(f"EndTopRail_{int(ez)}_{int(sx)}", 0.020, 0.88, (sx * 0.91, 2.18, ez), mats["yellow"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=10, bevel=0.001)
            b.add_cyl_g(f"EndMidRail_{int(ez)}_{int(sx)}", 0.015, 0.88, (sx * 0.91, 1.68, ez), mats["dark"], rot_b=(0.0, math.pi * 0.5, 0.0), verts=10, bevel=0.001)
            b.add_cyl_g(f"EndInnerPost_{int(ez)}_{int(sx)}", 0.019, 1.02, (sx * 0.48, 1.68, ez), mats["dark"], verts=10, bevel=0.001)

    b.export_glb("soviet_tgm4_shunter_locomotive.glb", min_parts=140)


# ==============================================================================
# 2. SOVIET TVS RAIL FLATCAR (110+ PARTS)
# ==============================================================================
def build_soviet_rail_flatcar():
    b = TrainCADBuilder("SovietRailFlatcarTVS")
    mats = build_common_mats(b)

    # 1. Twin 2-Axle Bogies (wheel_r=0.30m, centers Z=+/-2.95m) & Couplers (Z=+/-4.80m)
    build_rail_bogie_and_couplers(b, mats, bogie_z_list=(2.95, -2.95), axle_half_span=0.85, wheel_r=0.30, deck_y=0.88, head_z_list=(4.80, -4.80), has_snowplow=False)

    # 2. Heavy Riveted Steel Underframe & Longitudinal Solebars (9.60m x 2.68m)
    for sx in (-1.0, 1.0):
        b.add_box_g(f"FlatSolebar_{int(sx)}", (0.14, 0.28, 9.58), (sx * 1.24, 0.72, 0.0), mats["iron"], bevel=0.004)
        b.add_box_g(f"FlatCenterSill_{int(sx)}", (0.10, 0.22, 9.48), (sx * 0.40, 0.68, 0.0), mats["dark"], bevel=0.003)
        b.add_box_g(f"FlatSideRubRail_{int(sx)}", (0.06, 0.08, 9.60), (sx * 1.34, 0.85, 0.0), mats["dark"], bevel=0.002)
        # 10 Stake pockets & tie-down D-rings per side
        for pi in range(10):
            pz = -4.25 + pi * 0.944
            b.add_box_g(f"StakePocket_{int(sx)}_{pi}", (0.08, 0.18, 0.11), (sx * 1.35, 0.74, pz), mats["iron"], bevel=0.002)
            b.add_hex_bolt_g(f"PocketRivet_{int(sx)}_{pi}", 0.014, 0.025, (sx * 1.395, 0.74, pz), mats["brass"], rot_b=(0.0, math.pi * 0.5, 0.0))
        for di in range(6):
            dz = -3.75 + di * 1.50
            b.add_box_g(f"TieDownBracket_{int(sx)}_{di}", (0.07, 0.06, 0.10), (sx * 1.34, 0.86, dz), mats["yellow"], bevel=0.002)
            b.add_cyl_g(f"TieDownPin_{int(sx)}_{di}", 0.012, 0.12, (sx * 1.36, 0.86, dz), mats["stainless"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.001)

    for cz in (-4.10, -2.95, -1.90, -0.95, 0.0, 0.95, 1.90, 2.95, 4.10):
        b.add_box_g(f"FlatCrossbearer_{cz:.2f}", (2.40, 0.18, 0.10), (0.0, 0.68, cz), mats["dark"], bevel=0.003)

    # Underframe Air Reservoir, Brake Cylinder & Steel Brake Pipe
    b.add_cyl_g("FlatAirReservoir", 0.16, 0.92, (0.58, 0.54, 0.55), mats["iron"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.002)
    b.add_cyl_g("FlatBrakeCylinder", 0.14, 0.56, (-0.54, 0.54, -0.48), mats["dark"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=18, bevel=0.002)
    b.add_cyl_g("FlatMainBrakePipe", 0.028, 9.40, (0.12, 0.56, 0.0), mats["dark"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=10, bevel=0.001)

    # 3. Weathered Oak Timber Deck Planks (18 longitudinal planks, top flush at Y = 0.880m!)
    plank_n = 18
    deck_w = 2.52
    plank_w = deck_w / float(plank_n)
    for pi in range(plank_n):
        px = -deck_w * 0.5 + (pi + 0.5) * plank_w
        b.add_box_g(f"OakDeckPlank_{pi}", (plank_w - 0.008, 0.064, 9.42), (px, 0.848, 0.0), mats["oak"], bevel=0.0025)

    # 4. Side-Accessible Yellow-Marked Pallet Cradles (2 bays: Z = +2.15m & Z = -2.15m)
    # West backstop bar prevents crates sliding -X; East +X side is completely open for forklift tines!
    for bay_i, bay_z in enumerate((2.15, -2.15)):
        # West (-X) hazard backstop rail & 3 gussets
        b.add_box_g(f"CradleWestStop_{bay_i}", (0.08, 0.12, 3.84), (-0.64, 0.94, bay_z), mats["yellow"], bevel=0.003)
        for gz_off in (-1.45, 0.0, 1.45):
            b.add_box_g(f"CradleWestGusset_{bay_i}_{int(gz_off*10)}", (0.14, 0.10, 0.08), (-0.70, 0.93, bay_z + gz_off), mats["dark"], bevel=0.002)
        # Front/rear transverse yellow bay stop guides (X = -0.62 .. +0.58)
        for sz in (-1.0, 1.0):
            b.add_box_g(f"CradleEndGuide_{bay_i}_{int(sz)}", (1.22, 0.075, 0.08), (-0.02, 0.918, bay_z + sz * 1.98), mats["yellow"], bevel=0.0025)
        # East (+X) flush deck threshold alignment stripe (height 0.008m — zero tire/tine snag!)
        b.add_box_g(f"CradleEastMarker_{bay_i}", (0.06, 0.010, 3.76), (0.60, 0.885, bay_z), mats["yellow"], bevel=0.001)

    # 5. Spoked Parking Brake Handwheel & Shaft at -Z end + Side Stamped Plaques
    b.add_cyl_g("BrakeShaft", 0.024, 0.92, (1.14, 0.94, -4.64), mats["iron"], verts=12, bevel=0.001)
    b.add_box_g("BrakeShaftBracket", (0.12, 0.08, 0.12), (1.14, 0.90, -4.64), mats["dark"], bevel=0.002)
    b.add_spoked_wheel_g("BrakeWheel", 0.24, 0.036, (1.14, 1.38, -4.64), (math.pi * 0.5, 0.0, 0.0), mats["red"], mats["dark"], parent=b.root)
    for sx in (-1.0, 1.0):
        b.add_box_g(f"FlatcarNumberPlaque_{int(sx)}", (0.025, 0.18, 0.68), (sx * 1.32, 0.72, 0.0), mats["plaque"], bevel=0.002)

    b.export_glb("soviet_rail_flatcar_tvs.glb", min_parts=110)


# ==============================================================================
# 3. RBMK SINGLE-ROD WOODEN PALLET BOX (3.80m x 1.12m x 0.72m, 140+ PARTS)
# ==============================================================================
def build_rbmk_fuel_pallet_box():
    b = TrainCADBuilder("RBMKFuelPalletBox")
    mats = build_common_mats(b)

    grp_base = b.make_empty("BoxBasePallet", (0.0, 0.0, 0.0))
    grp_lid = b.make_empty("BoxNailedLid", (0.0, 0.695, 0.0))
    grp_rod = b.make_empty("BoxFreshFuelRod", (0.0, 0.440, 0.0))

    # --- A. BoxBasePallet (3.80m L x 1.12m W x 0.67m H, twin 0.38m x 0.14m open fork pockets!) ---
    # 1. Bottom skid rails (Y=0..0.025) + 9 heavy spacer blocks (Y=0.025..0.165) -> open tunnels at Z = +/-0.65 (width 0.38m, H=0.14m)
    for rx in (-0.46, 0.0, 0.46):
        b.add_box_g(f"SkidBottomRail_{int(rx*100)}", (0.14, 0.025, 3.80), (rx, 0.0125, 0.0), mats["crate"], parent=grp_base, bevel=0.002)
        for tag_b, bz, blen in (("S", -1.37, 1.06), ("C", 0.0, 0.92), ("N", 1.37, 1.06)):
            b.add_box_g(f"SkidRunner_{tag_b}_{int(rx*100)}", (0.14, 0.14, blen), (rx, 0.095, bz), mats["crate"], parent=grp_base, bevel=0.0025)

    # 2. Crate planked floor deck (Y=0.165..0.205)
    for fi in range(5):
        fx = -0.44 + fi * 0.22
        b.add_box_g(f"CrateFloorPlank_{fi}", (0.212, 0.04, 3.78), (fx, 0.185, 0.0), mats["crate"], parent=grp_base, bevel=0.002)

    # 3. 4-tier side & end timber plank walls (Y=0.205..0.670)
    for ti in range(4):
        wy = 0.263 + ti * 0.116
        for sx in (-1.0, 1.0):
            b.add_box_g(f"SideWallPlank_{int(sx)}_{ti}", (0.038, 0.110, 3.76), (sx * 0.525, wy, 0.0), mats["crate"], parent=grp_base, bevel=0.002)
        for sz in (-1.0, 1.0):
            b.add_box_g(f"EndWallPlank_{int(sz)}_{ti}", (1.02, 0.110, 0.038), (0.0, wy, sz * 1.865), mats["crate"], parent=grp_base, bevel=0.002)

    # 4. External vertical battens, diagonal Z-braces, steel corner brackets & nail heads
    for sx in (-1.0, 1.0):
        for bi, bz in enumerate((-1.84, -0.92, 0.92, 1.84)):
            b.add_box_g(f"SideVertBatten_{int(sx)}_{bi}", (0.034, 0.465, 0.095), (sx * 0.558, 0.438, bz), mats["crate"], parent=grp_base, bevel=0.002)
            b.add_hex_bolt_g(f"SideNailTop_{int(sx)}_{bi}", 0.009, 0.012, (sx * 0.576, 0.60, bz), mats["brass"], rot_b=(0.0, math.pi * 0.5, 0.0), parent=grp_base)
            b.add_hex_bolt_g(f"SideNailBot_{int(sx)}_{bi}", 0.009, 0.012, (sx * 0.576, 0.26, bz), mats["brass"], rot_b=(0.0, math.pi * 0.5, 0.0), parent=grp_base)
        for zi, (zc, zrot) in enumerate(((-1.38, 0.48), (1.38, -0.48))):
            b.add_box_g(f"SideZBrace_{int(sx)}_{zi}", (0.028, 0.075, 0.90), (sx * 0.555, 0.438, zc), mats["crate"], rot_b=(zrot, 0.0, 0.0), parent=grp_base, bevel=0.002)
        for c_rail_y in (0.26, 0.61):
            b.add_box_g(f"SideCenterRail_{int(sx)}_{int(c_rail_y*100)}", (0.028, 0.065, 1.74), (sx * 0.555, c_rail_y, 0.0), mats["crate"], parent=grp_base, bevel=0.002)
        # Yellow fork pocket chevrons & unobstructed stencil backing plate
        for fz in (-0.65, 0.65):
            b.add_box_g(f"ForkPocketTag_{int(sx)}_{int(fz*100)}", (0.02, 0.032, 0.34), (sx * 0.548, 0.185, fz), mats["yellow"], parent=grp_base, bevel=0.001)
        b.add_box_g(f"CrateSideStencilPlate_{int(sx)}", (0.020, 0.17, 0.74), (sx * 0.552, 0.44, 0.0), mats["plaque"], parent=grp_base, bevel=0.0015)

    for sz in (-1.0, 1.0):
        for ex in (-0.46, 0.46):
            b.add_box_g(f"EndVertBatten_{int(sz)}_{int(ex*100)}", (0.095, 0.465, 0.034), (ex, 0.438, sz * 1.898), mats["crate"], parent=grp_base, bevel=0.002)
        b.add_box_g(f"EndDiagBrace_{int(sz)}", (0.94, 0.075, 0.028), (0.0, 0.438, sz * 1.896), mats["crate"], rot_b=(0.0, 0.38 * sz, 0.0), parent=grp_base, bevel=0.002)

    # 8 Heavy dark steel L-corner brackets + steel strapping bands
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            for cy_b, btag in ((0.245, "Bot"), (0.630, "Top")):
                b.add_box_g(f"CornerStrapX_{btag}_{int(sx)}_{int(sz)}", (0.14, 0.075, 0.016), (sx * 0.49, cy_b, sz * 1.896), mats["dark"], parent=grp_base, bevel=0.0015)
                b.add_box_g(f"CornerStrapZ_{btag}_{int(sx)}_{int(sz)}", (0.016, 0.075, 0.14), (sx * 0.566, cy_b, sz * 1.82), mats["dark"], parent=grp_base, bevel=0.0015)

    # 5. Internal V-Cradle Blocks & Rubber Saddle Liners (4 stations supporting fuel rod at Y=0.44m)
    for ci, cz in enumerate((-1.35, -0.45, 0.45, 1.35)):
        b.add_box_g(f"CradleBaseBlock_{ci}", (0.94, 0.18, 0.10), (0.0, 0.295, cz), mats["crate"], parent=grp_base, bevel=0.002)
        for sx in (-1.0, 1.0):
            b.add_box_g(f"CradleCheek_{ci}_{int(sx)}", (0.34, 0.16, 0.10), (sx * 0.22, 0.42, cz), mats["crate"], rot_b=(0.0, -sx * 0.45, 0.0), parent=grp_base, bevel=0.002)
            b.add_box_g(f"CradlePad_{ci}_{int(sx)}", (0.14, 0.03, 0.095), (sx * 0.07, 0.415, cz), mats["rubber"], rot_b=(0.0, -sx * 0.45, 0.0), parent=grp_base, bevel=0.001)

    # --- B. BoxNailedLid (local origin at Y = 0.695m; child Y coords are LOCAL to grp_lid!) ---
    for li in range(5):
        lx = -0.44 + li * 0.22
        b.add_box_g(f"LidPlank_{li}", (0.214, 0.032, 3.82), (lx, -0.004, 0.0), mats["crate"], parent=grp_lid, bevel=0.002)
    for bi, bz in enumerate((-1.78, -0.60, 0.60, 1.78)):
        b.add_box_g(f"LidCrossBatten_{bi}", (1.14, 0.024, 0.11), (0.0, 0.023, bz), mats["crate"], parent=grp_lid, bevel=0.002)
        for nx in (-0.44, 0.0, 0.44):
            b.add_hex_bolt_g(f"LidNailHead_{bi}_{int(nx*100)}", 0.009, 0.012, (nx, 0.037, bz), mats["brass"], parent=grp_lid)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_box_g(f"LidCornerStrap_{int(sx)}_{int(sz)}", (0.14, 0.012, 0.14), (sx * 0.49, 0.017, sz * 1.83), mats["dark"], parent=grp_lid, bevel=0.001)
    b.add_box_g("LidTopStencilPlate", (0.36, 0.010, 0.86), (0.0, 0.017, 0.0), mats["plaque"], parent=grp_lid, bevel=0.0015)

    # --- C. BoxFreshFuelRod (local origin at Y = 0.440m; rod_y = 0.0 LOCAL to grp_rod!) ---
    rod_y = 0.0
    # Blender local Z-up for cylinders -> rotate (pi/2, 0, 0) aligns cylinder axis along Godot Z!
    rx_rot = (math.pi * 0.5, 0.0, 0.0)
    b.add_cone_g("Rod_MushroomDome", 0.032, 0.018, 0.022, (0.0, rod_y, 1.75), mats["stainless"], rot_b=(-math.pi * 0.5, 0.0, 0.0), verts=32, parent=grp_rod, bevel=0.001)
    b.add_cyl_g("Rod_MushroomRim", 0.032, 0.022, (0.0, rod_y, 1.727), mats["stainless"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.001)
    b.add_cyl_g("Rod_UndercutNeck", 0.017, 0.056, (0.0, rod_y, 1.688), mats["dark"], rot_b=rx_rot, verts=28, parent=grp_rod, bevel=0.0008)
    b.add_cyl_g("Rod_ShoulderCollar", 0.034, 0.038, (0.0, rod_y, 1.641), mats["stainless"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.001)
    b.add_cyl_g("Rod_BayonetRing", 0.037, 0.028, (0.0, rod_y, 1.608), mats["dark"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.001)
    b.add_cyl_g("Rod_TieRod", 0.009, 0.255, (0.0, rod_y, 1.467), mats["stainless"], rot_b=rx_rot, verts=20, parent=grp_rod, bevel=0.0004)
    b.add_cone_g("Rod_AdapterBell", 0.036, 0.015, 0.068, (0.0, rod_y, 1.306), mats["dark"], rot_b=(-math.pi * 0.5, 0.0, 0.0), verts=28, parent=grp_rod, bevel=0.0008)
    b.add_cyl_g("Rod_CarrierTube", 0.0075, 2.95, (0.0, rod_y, -0.215), mats["stainless"], rot_b=rx_rot, verts=20, parent=grp_rod, bevel=0.0004)

    # 2. Two 18-pin RBMK fuel bundles (Upper Z=+1.26..-0.14, Lower Z=-0.22..-1.62) + 10 spacer rings
    for b_tag, z_a, z_b in (("Upper", 1.26, -0.14), ("Lower", -0.22, -1.62)):
        blen = abs(z_a - z_b)
        zmid = 0.5 * (z_a + z_b)
        b.add_cyl_g(f"{b_tag}_TopSpider", 0.0385, 0.014, (0.0, rod_y, z_a), mats["dark"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.0008)
        b.add_cyl_g(f"{b_tag}_BotSpider", 0.0385, 0.014, (0.0, rod_y, z_b), mats["dark"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.0008)
        # 6 inner pins + 12 outer pins (18 Zirconium fuel pins per bundle)
        for pi in range(6):
            ang = pi * (2.0 * math.pi / 6.0)
            b.add_cyl_g(f"{b_tag}_InPin_{pi}", 0.0068, blen - 0.02, (math.cos(ang) * 0.016, rod_y + math.sin(ang) * 0.016, zmid), mats["zirc"], rot_b=rx_rot, verts=12, parent=grp_rod, bevel=0.0004)
        for po in range(12):
            ang = po * (2.0 * math.pi / 12.0) + math.pi / 12.0
            b.add_cyl_g(f"{b_tag}_OutPin_{po}", 0.0068, blen - 0.02, (math.cos(ang) * 0.030, rod_y + math.sin(ang) * 0.030, zmid), mats["zirc"], rot_b=rx_rot, verts=12, parent=grp_rod, bevel=0.0004)
        # 5 stainless spacer grid rings per bundle
        for si in range(5):
            sz = z_b + (float(si) + 0.5) * (blen / 5.0)
            b.add_cyl_g(f"{b_tag}_SpacerRing_{si}", 0.0395, 0.016, (0.0, rod_y, sz), mats["stainless"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.0006)

    # Inter-bundle connector sleeve & conical nosepiece (-Z)
    b.add_cyl_g("Rod_InterBundleSleeve", 0.038, 0.082, (0.0, rod_y, -0.18), mats["dark"], rot_b=rx_rot, verts=32, parent=grp_rod, bevel=0.0008)
    b.add_cone_g("Rod_NoseCone", 0.036, 0.012, 0.14, (0.0, rod_y, -1.695), mats["stainless"], rot_b=(math.pi * 0.5, 0.0, 0.0), verts=28, parent=grp_rod, bevel=0.0008)

    b.export_glb("rbmk_fuel_pallet_box.glb", min_parts=140, preserve_group_nodes=True)


if __name__ == "__main__":
    build_tgm4_shunter_locomotive()
    build_soviet_rail_flatcar()
    build_rbmk_fuel_pallet_box()
