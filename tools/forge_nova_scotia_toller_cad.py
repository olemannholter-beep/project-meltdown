"""
Blender 5.3 Headless CAD Forge for Nova Scotia Duck Tolling Retriever (Sector 84 Easter Egg).
Reproduces the Reference-Matched Toller exported via Blender MCP:
  - Unified seamless organic metaball core + flushed triangular drop ears + wavy feathered plume tail
  - Smart UV Project (zero overlap) + Cycles 2048x2048 baked fur PBR maps (Diffuse, OpenGL nor_gl, Roughness, AO)
  - UV-textured chestnut-amber eyes + rounded orbital rims, heart-shaped liver nose, ray-fitted dark leather collar
    with open brass frame buckle, keeper, D-ring, and hanging service tag
  - Exports single-sided tangent/UV-verified GLB to assets/models/exterior/nova_scotia_toller_easter_egg.glb
Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/forge_nova_scotia_toller_cad.py
"""

import json
import math
import os
import struct
import numpy as np
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
REPO_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
OUT_GLB = os.path.join(REPO_ROOT, "assets", "models", "exterior", "nova_scotia_toller_easter_egg.glb")


def build_loft_bmesh(rings):
    bm_l = bmesh.new()
    v_rings = [[bm_l.verts.new(Vector(p)) for p in ring] for ring in rings]
    n_seg = len(v_rings[0])
    for ri in range(len(v_rings) - 1):
        r0, r1 = v_rings[ri], v_rings[ri + 1]
        for si in range(n_seg):
            nsi = (si + 1) % n_seg
            bm_l.faces.new((r0[si], r0[nsi], r1[nsi], r1[si])).smooth = True
    vc_a = bm_l.verts.new(sum((v.co for v in v_rings[0]), Vector()) / float(n_seg))
    for si in range(n_seg):
        bm_l.faces.new((v_rings[0][(si + 1) % n_seg], v_rings[0][si], vc_a)).smooth = True
    vc_b = bm_l.verts.new(sum((v.co for v in v_rings[-1]), Vector()) / float(n_seg))
    for si in range(n_seg):
        bm_l.faces.new((v_rings[-1][si], v_rings[-1][(si + 1) % n_seg], vc_b)).smooth = True
    bmesh.ops.recalc_face_normals(bm_l, faces=bm_l.faces)
    return bm_l


def append_subsurf_part(scene, bm_part, name_tmp, subsurf=1):
    me_t = bpy.data.meshes.new(name_tmp + "_M")
    bm_part.to_mesh(me_t)
    bm_part.free()
    o_t = bpy.data.objects.new(name_tmp, me_t)
    scene.collection.objects.link(o_t)
    if subsurf > 0:
        sub = o_t.modifiers.new("Sub", type="SUBSURF")
        sub.levels = subsurf
        sub.render_levels = subsurf
        with bpy.context.temp_override(object=o_t, active_object=o_t, selected_objects=[o_t]):
            bpy.ops.object.modifier_apply(modifier=sub.name)
    return o_t


def build_toller_and_export(out_glb: str = OUT_GLB) -> dict:
    bpy.ops.wm.read_homefile(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0

    # 1. Unified Anatomical Metaball Body Core
    mb = bpy.data.metaballs.new("TollerMetaCore")
    mb.resolution = 0.0062
    mb.threshold = 0.60

    def add_mb_capsule(p0, p1, r0, r1, steps=10, sx=1.0, sy=1.0, sz=1.0, rot_euler=(0, 0, 0), stiffness=2.0):
        v0, v1 = Vector(p0), Vector(p1)
        for i in range(steps):
            t = i / max(steps - 1, 1)
            p = v0.lerp(v1, t)
            r = r0 + (r1 - r0) * t
            el = mb.elements.new(type="ELLIPSOID")
            el.co = p
            el.radius = r * 1.38
            el.size_x, el.size_y, el.size_z = sx, sy, sz
            el.stiffness = stiffness
            if any(rot_euler):
                el.rotation = Euler(rot_euler, "XYZ").to_quaternion()

    def add_mb_ellipsoid(pos, rx, ry, rz, rot_euler=(0, 0, 0), stiffness=2.0, neg=False):
        el = mb.elements.new(type="ELLIPSOID")
        el.co = Vector(pos)
        r_max = max(rx, ry, rz)
        el.radius = r_max * 1.42
        el.size_x, el.size_y, el.size_z = rx / r_max, ry / r_max, rz / r_max
        el.stiffness = stiffness
        el.use_negative = neg
        if any(rot_euler):
            el.rotation = Euler(rot_euler, "XYZ").to_quaternion()

    # Cranium, cheeks, orbital sockets, stop & wedge muzzle
    add_mb_ellipsoid((0.0, -0.278, 0.594), 0.076, 0.074, 0.060, rot_euler=(math.radians(8), 0, 0), stiffness=2.1)
    add_mb_ellipsoid((0.0, -0.318, 0.600), 0.072, 0.054, 0.052, stiffness=2.0)
    for s in (-1.0, 1.0):
        add_mb_ellipsoid((s * 0.052, -0.316, 0.562), 0.044, 0.050, 0.042, rot_euler=(0, 0, s * 0.16), stiffness=1.85)
        add_mb_ellipsoid((s * 0.040, -0.360, 0.583), 0.015, 0.017, 0.014, stiffness=1.6, neg=True)

    add_mb_capsule((0.0, -0.346, 0.550), (0.0, -0.432, 0.542), 0.045, 0.029, steps=9, sx=1.05, sy=1.0, sz=0.88)
    for s in (-1.0, 1.0):
        add_mb_capsule((s * 0.024, -0.356, 0.536), (s * 0.017, -0.424, 0.530), 0.024, 0.018, steps=6, sx=0.88, sy=1.0, sz=0.95)
    add_mb_capsule((0.0, -0.336, 0.520), (0.0, -0.415, 0.515), 0.036, 0.021, steps=7, sx=0.96, sy=1.0, sz=0.72)

    # Neck, chest ruff, brisket, ribcage, loin, pelvis & croup
    add_mb_capsule((0.0, -0.268, 0.558), (0.0, -0.228, 0.482), 0.068, 0.074, steps=7, sx=0.94, sy=1.05, sz=1.0)
    add_mb_capsule((0.0, -0.228, 0.482), (0.0, -0.175, 0.405), 0.078, 0.104, steps=7, sx=0.98, sy=1.08, sz=1.0)
    add_mb_ellipsoid((0.0, -0.226, 0.412), 0.092, 0.072, 0.084, rot_euler=(math.radians(-18), 0, 0), stiffness=1.85)
    add_mb_ellipsoid((0.0, -0.212, 0.336), 0.096, 0.082, 0.086, rot_euler=(math.radians(-8), 0, 0), stiffness=1.95)
    add_mb_ellipsoid((0.0, -0.195, 0.288), 0.078, 0.062, 0.052, rot_euler=(math.radians(8), 0, 0), stiffness=1.80)

    add_mb_capsule((0.0, -0.155, 0.375), (0.0, -0.010, 0.368), 0.112, 0.115, steps=9, sx=0.92, sy=1.0, sz=1.06)
    add_mb_capsule((0.0, -0.010, 0.368), (0.0, 0.125, 0.388), 0.112, 0.094, steps=7, sx=0.92, sy=1.0, sz=0.96)
    add_mb_capsule((0.0, 0.125, 0.388), (0.0, 0.250, 0.392), 0.098, 0.092, steps=7, sx=1.04, sy=1.0, sz=0.96)
    add_mb_ellipsoid((0.0, 0.280, 0.394), 0.078, 0.066, 0.076, rot_euler=(math.radians(15), 0, 0), stiffness=1.9)

    # Shoulders, thighs, angulated legs & 4-toed webbed paws (Z=0.000)
    for s in (-1.0, 1.0):
        add_mb_ellipsoid((s * 0.074, -0.150, 0.380), 0.048, 0.070, 0.082, rot_euler=(math.radians(20), s * 0.12, 0), stiffness=1.9)
        add_mb_ellipsoid((s * 0.078, 0.200, 0.370), 0.054, 0.078, 0.084, rot_euler=(math.radians(-18), 0, 0), stiffness=1.9)

        fx = s * 0.078
        add_mb_capsule((s * 0.074, -0.145, 0.335), (fx, -0.140, 0.235), 0.046, 0.040, steps=6, sx=0.90, sy=1.16, sz=1.0)
        add_mb_capsule((fx, -0.140, 0.235), (fx, -0.158, 0.092), 0.038, 0.028, steps=7, sx=0.92, sy=1.14, sz=1.0)
        add_mb_capsule((fx, -0.118, 0.225), (fx, -0.135, 0.125), 0.025, 0.016, steps=5, sx=0.72, sy=1.35, sz=1.0, stiffness=1.65)
        add_mb_capsule((fx, -0.158, 0.092), (fx, -0.178, 0.022), 0.027, 0.024, steps=5, sx=0.96, sy=1.06, sz=1.0)
        add_mb_ellipsoid((fx, -0.194, 0.018), 0.031, 0.038, 0.018, stiffness=2.1)
        for ti, tx in enumerate((-0.017, -0.006, 0.006, 0.017)):
            t_len = 0.017 if ti in (1, 2) else 0.014
            add_mb_ellipsoid((fx + tx, -0.222 + (0.004 if ti in (0, 3) else 0.0), 0.011), 0.009, t_len, 0.011, stiffness=2.2)

        hx = s * 0.082
        add_mb_capsule((s * 0.076, 0.198, 0.345), (hx, 0.162, 0.242), 0.056, 0.045, steps=6, sx=0.90, sy=1.22, sz=1.0)
        add_mb_capsule((s * 0.076, 0.248, 0.325), (hx, 0.262, 0.195), 0.038, 0.022, steps=6, sx=0.80, sy=1.35, sz=1.0, stiffness=1.7)
        add_mb_capsule((hx, 0.162, 0.242), (hx, 0.274, 0.134), 0.043, 0.030, steps=7, sx=0.88, sy=1.15, sz=1.0)
        add_mb_capsule((hx, 0.274, 0.134), (hx, 0.256, 0.022), 0.028, 0.024, steps=6, sx=0.96, sy=1.06, sz=1.0)
        add_mb_ellipsoid((hx, 0.240, 0.018), 0.030, 0.036, 0.018, stiffness=2.1)
        for ti, tx in enumerate((-0.016, -0.0055, 0.0055, 0.016)):
            t_len = 0.016 if ti in (1, 2) else 0.013
            add_mb_ellipsoid((hx + tx, 0.214 + (0.004 if ti in (0, 3) else 0.0), 0.011), 0.0085, t_len, 0.011, stiffness=2.2)

    mb_obj = bpy.data.objects.new("Toller_MetaTmp", mb)
    scene.collection.objects.link(mb_obj)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    mesh_data = bpy.data.meshes.new_from_object(mb_obj.evaluated_get(depsgraph))
    bpy.data.objects.remove(mb_obj, do_unlink=True)
    bpy.data.metaballs.remove(mb)

    bm = bmesh.new()
    bm.from_mesh(mesh_data)
    for v in bm.verts:
        if v.co.z < 0.0:
            v.co.z = 0.0
    bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=0.42, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=0.42, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    for v in bm.verts:
        p = v.co
        if p.z < 0.002:
            p.z = 0.0
            continue
        if -0.28 < p.y < -0.16 and 0.25 < p.z < 0.44:
            ruff_w = math.exp(-((p.z - 0.35) / 0.10) ** 2) * max(0.0, (-p.y - 0.18) / 0.08)
            wave = math.sin(p.x * 74.0 + p.z * 28.0) * 0.55 + math.cos(p.x * 124.0 - p.z * 40.0) * 0.45
            p += v.normal * (0.0048 * ruff_w * wave)
    for f in bm.faces:
        f.smooth = True
    bm.to_mesh(mesh_data)
    bm.free()

    toller_body = bpy.data.objects.new("TollerBody", mesh_data)
    scene.collection.objects.link(toller_body)
    cur_tris = len(mesh_data.polygons)
    if cur_tris > 18000:
        dec = toller_body.modifiers.new("Decimate", type="DECIMATE")
        dec.ratio = 17500.0 / float(cur_tris)
        with bpy.context.temp_override(object=toller_body, active_object=toller_body, selected_objects=[toller_body]):
            bpy.ops.object.modifier_apply(modifier=dec.name)

    coat_parts = [toller_body]
    for s in (-1.0, 1.0):
        tag = "L" if s > 0 else "R"
        ear_stations = [
            (s * 0.036, -0.278, 0.596, 0.036, 0.010, 14.0),
            (s * 0.072, -0.285, 0.614, 0.050, 0.012, 34.0),
            (s * 0.094, -0.298, 0.578, 0.062, 0.013, 22.0),
            (s * 0.104, -0.312, 0.532, 0.054, 0.011, 14.0),
            (s * 0.105, -0.324, 0.494, 0.036, 0.008, 8.0),
            (s * 0.098, -0.330, 0.474, 0.015, 0.005, 6.0),
        ]
        e_rings = []
        for ei, (ex, ey, ez, wy, tx, tilt_deg) in enumerate(ear_stations):
            ring = []
            tr = math.radians(tilt_deg)
            for si in range(20):
                ang = 2.0 * math.pi * si / 20
                ca, sa = math.cos(ang), math.sin(ang)
                feather = 0.0042 * math.sin(ei * 1.9 + sa * 4.0) * (0.25 + 0.75 * (ei / 5.0))
                lx = ca * tx + feather * 0.4
                ly = sa * (wy + feather)
                yaw = s * math.radians(22.0)
                wx = lx * math.cos(yaw) - ly * math.sin(yaw)
                wy_r = lx * math.sin(yaw) + ly * math.cos(yaw)
                ring.append((ex + s * wx, ey + wy_r, ez - s * (wx * math.sin(tr) * 0.35)))
            e_rings.append(ring)
        coat_parts.append(append_subsurf_part(scene, build_loft_bmesh(e_rings), f"TollerEar_{tag}", subsurf=1))

    tail_stations = [
        (0.245, 0.394, 0.038, 0.034, 0.038, 15.0),
        (0.298, 0.392, 0.036, 0.030, 0.062, 8.0),
        (0.352, 0.398, 0.034, 0.028, 0.088, -10.0),
        (0.408, 0.415, 0.032, 0.026, 0.105, -26.0),
        (0.464, 0.448, 0.029, 0.024, 0.102, -40.0),
        (0.514, 0.494, 0.026, 0.022, 0.082, -50.0),
        (0.554, 0.546, 0.022, 0.020, 0.052, -56.0),
        (0.580, 0.590, 0.017, 0.017, 0.028, -58.0),
        (0.594, 0.614, 0.010, 0.010, 0.013, -58.0),
    ]
    t_rings = []
    for ti, (ty, tz, rx, r_up, r_dn, pdeg) in enumerate(tail_stations):
        pr = math.radians(pdeg)
        up_v = Vector((0.0, math.sin(pr), math.cos(pr)))
        ring = []
        for si in range(28):
            ang = 2.0 * math.pi * si / 28
            ca, sa = math.cos(ang), math.sin(ang)
            curtain_wave = 0.0
            if ca < -0.15 and 1 <= ti <= 7:
                curtain_wave = (0.018 * math.sin(ti * 2.4 + sa * 5.0) + 0.010 * math.cos(ti * 4.1 - sa * 3.0)) * (-ca)
            r_vert = r_up if ca >= 0.0 else max(0.012, r_dn + curtain_wave)
            rx_cur = rx * (1.0 - 0.46 * max(-ca, 0.0))
            p = Vector((sa * rx_cur, ty, tz)) + up_v * (ca * r_vert)
            ring.append((p.x, p.y, p.z))
        t_rings.append(ring)
    coat_parts.append(append_subsurf_part(scene, build_loft_bmesh(t_rings), "TollerPlumeTail", subsurf=1))

    bm_coat = bmesh.new()
    for part in coat_parts:
        bm_coat.from_mesh(part.data)
        if part is not toller_body:
            bpy.data.objects.remove(part, do_unlink=True)
    bm_coat.normal_update()
    for f in bm_coat.faces:
        f.smooth = True

    toller_coat = toller_body
    toller_coat.name = "TollerCoat"
    bm_coat.to_mesh(toller_coat.data)
    bm_coat.free()

    # Smart UV unwrap (works in both GUI and background CLI)
    bpy.context.view_layer.objects.active = toller_coat
    toller_coat.select_set(True)
    ov_kwargs = dict(object=toller_coat, active_object=toller_coat, selected_objects=[toller_coat], selected_editable_objects=[toller_coat])
    if bpy.context.window_manager.windows:
        win = bpy.context.window_manager.windows[0]
        view_area = next((a for a in win.screen.areas if a.type == "VIEW_3D"), None)
        view_reg = next((r for r in view_area.regions if r.type == "WINDOW"), None) if view_area else None
        ov_kwargs["window"] = win
        if view_area and view_reg:
            ov_kwargs["area"] = view_area
            ov_kwargs["region"] = view_reg
    with bpy.context.temp_override(**ov_kwargs):
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.012, area_weight=0.0)
        bpy.ops.object.mode_set(mode="OBJECT")

    # 2. Bake 2048x2048 Coat Fur PBR Maps in Cycles
    bake_mat = bpy.data.materials.new("TollerBakeSourceMat")
    bake_mat.use_nodes = True
    nt = bake_mat.node_tree
    nodes, links = nt.nodes, nt.links
    nodes.clear()

    out_n = nodes.new("ShaderNodeOutputMaterial")
    bsdf_n = nodes.new("ShaderNodeBsdfPrincipled")
    bsdf_n.inputs["Specular IOR Level"].default_value = 0.22
    links.new(bsdf_n.outputs["BSDF"], out_n.inputs["Surface"])

    tex_coord = nodes.new("ShaderNodeTexCoord")
    sep_xyz = nodes.new("ShaderNodeSeparateXYZ")
    links.new(tex_coord.outputs["Object"], sep_xyz.inputs["Vector"])

    map_fur = nodes.new("ShaderNodeMapping")
    map_fur.inputs["Scale"].default_value = (92.0, 36.0, 72.0)
    links.new(tex_coord.outputs["Object"], map_fur.inputs["Vector"])

    noise_fur = nodes.new("ShaderNodeTexNoise")
    noise_fur.inputs["Scale"].default_value = 3.6
    noise_fur.inputs["Detail"].default_value = 12.0
    noise_fur.inputs["Roughness"].default_value = 0.74
    links.new(map_fur.outputs["Vector"], noise_fur.inputs["Vector"])

    noise_edge = nodes.new("ShaderNodeTexNoise")
    noise_edge.inputs["Scale"].default_value = 5.4
    noise_edge.inputs["Detail"].default_value = 7.0
    noise_edge.inputs["Roughness"].default_value = 0.68
    links.new(map_fur.outputs["Vector"], noise_edge.inputs["Vector"])

    def m_op(op, a=None, b=None, clamp=False):
        n = nodes.new("ShaderNodeMath")
        n.operation = op
        n.use_clamp = clamp
        if isinstance(a, (int, float)):
            n.inputs[0].default_value = float(a)
        elif a is not None:
            links.new(a, n.inputs[0])
        if isinstance(b, (int, float)):
            n.inputs[1].default_value = float(b)
        elif b is not None:
            links.new(b, n.inputs[1])
        return n.outputs[0]

    def m_ramp(val_sock, stops):
        r = nodes.new("ShaderNodeValToRGB")
        elts = r.color_ramp.elements
        while len(elts) > 2:
            elts.remove(elts[-1])
        elts[0].position, elts[0].color = stops[0][0], stops[0][1]
        elts[1].position, elts[1].color = stops[-1][0], stops[-1][1]
        for pos, col in stops[1:-1]:
            e = elts.new(pos)
            e.color = col
        links.new(val_sock, r.inputs["Fac"])
        return r.outputs["Color"]

    def m_mix_val(fac, a, b):
        n = nodes.new("ShaderNodeMix")
        n.data_type = "FLOAT"
        n.clamp_factor = True
        if isinstance(fac, (int, float)):
            n.inputs["Factor"].default_value = float(fac)
        elif fac is not None:
            links.new(fac, n.inputs["Factor"])
        if isinstance(a, (int, float)):
            n.inputs["A"].default_value = float(a)
        elif a is not None:
            links.new(a, n.inputs["A"])
        if isinstance(b, (int, float)):
            n.inputs["B"].default_value = float(b)
        elif b is not None:
            links.new(b, n.inputs["B"])
        return n.outputs["Result"]

    x_sock, y_sock, z_sock = sep_xyz.outputs["X"], sep_xyz.outputs["Y"], sep_xyz.outputs["Z"]
    abs_x = m_op("ABSOLUTE", x_sock)
    fur_n = noise_fur.outputs["Fac"]
    edge_jit = m_op("MULTIPLY", m_op("SUBTRACT", noise_edge.outputs["Fac"], 0.5), 0.036)

    x_jit = m_op("ADD", abs_x, m_op("MULTIPLY", edge_jit, 0.35))
    y_jit = m_op("ADD", y_sock, edge_jit)
    z_jit = m_op("ADD", z_sock, m_op("MULTIPLY", edge_jit, 0.75))

    t_muz = m_op("MULTIPLY", m_op("SUBTRACT", m_op("MULTIPLY", y_jit, -1.0), 0.355), 18.0, clamp=True)
    blaze_w = m_mix_val(t_muz, 0.0062, 0.022)
    blaze_x = m_op("LESS_THAN", x_jit, blaze_w)
    blaze_y = m_op("MULTIPLY", m_op("GREATER_THAN", y_jit, -0.455), m_op("LESS_THAN", y_jit, -0.305))
    blaze_z = m_op("GREATER_THAN", z_jit, m_mix_val(t_muz, 0.578, 0.514))
    blaze_mask = m_op("MULTIPLY", m_op("MULTIPLY", blaze_x, blaze_y), blaze_z, clamp=True)

    dx_bib = m_op("DIVIDE", x_jit, m_mix_val(m_op("MULTIPLY", m_op("SUBTRACT", z_jit, 0.27), 5.0, clamp=True), 0.038, 0.064))
    dz_bib = m_op("DIVIDE", m_op("SUBTRACT", z_jit, 0.372), 0.108)
    bib_r2 = m_op("ADD", m_op("MULTIPLY", dx_bib, dx_bib), m_op("MULTIPLY", dz_bib, dz_bib))
    bib_mask = m_op("MULTIPLY", m_op("LESS_THAN", bib_r2, 1.0), m_op("LESS_THAN", y_jit, -0.175), clamp=True)

    sock_mask = m_op("MULTIPLY", m_op("LESS_THAN", z_jit, 0.072), m_op("GREATER_THAN", abs_x, 0.032), clamp=True)
    tail_tip_mask = m_op("MULTIPLY", m_op("GREATER_THAN", y_jit, 0.542), m_op("GREATER_THAN", z_jit, 0.525), clamp=True)
    white_mask = m_op("MAXIMUM", m_op("MAXIMUM", blaze_mask, bib_mask, clamp=True), m_op("MAXIMUM", sock_mask, tail_tip_mask, clamp=True), clamp=True)

    dorsal_t = m_op("MULTIPLY", m_op("GREATER_THAN", z_jit, 0.40), m_op("LESS_THAN", abs_x, 0.080), clamp=True)
    feather_zone = m_op(
        "MAXIMUM",
        m_op("MULTIPLY", m_op("GREATER_THAN", y_jit, 0.24), m_op("LESS_THAN", z_jit, 0.44), clamp=True),
        m_op("MULTIPLY", m_op("LESS_THAN", z_jit, 0.26), m_op("GREATER_THAN", z_jit, 0.08), clamp=True),
        clamp=True,
    )

    copper_mid = m_ramp(fur_n, [(0.18, (0.20, 0.052, 0.012, 1.0)), (0.50, (0.42, 0.135, 0.028, 1.0)), (0.82, (0.62, 0.245, 0.062, 1.0))])
    copper_dark = m_ramp(fur_n, [(0.18, (0.12, 0.028, 0.007, 1.0)), (0.50, (0.29, 0.082, 0.017, 1.0)), (0.82, (0.46, 0.165, 0.038, 1.0))])
    copper_gold = m_ramp(fur_n, [(0.18, (0.28, 0.092, 0.022, 1.0)), (0.50, (0.52, 0.195, 0.048, 1.0)), (0.82, (0.72, 0.320, 0.095, 1.0))])

    mix_cd = nodes.new("ShaderNodeMix")
    mix_cd.data_type = "RGBA"
    links.new(m_op("MULTIPLY", dorsal_t, 0.55), mix_cd.inputs["Factor"])
    links.new(copper_mid, mix_cd.inputs["A"])
    links.new(copper_dark, mix_cd.inputs["B"])

    mix_cg = nodes.new("ShaderNodeMix")
    mix_cg.data_type = "RGBA"
    links.new(m_op("MULTIPLY", feather_zone, 0.52), mix_cg.inputs["Factor"])
    links.new(mix_cd.outputs["Result"], mix_cg.inputs["A"])
    links.new(copper_gold, mix_cg.inputs["B"])

    white_col = m_ramp(fur_n, [(0.22, (0.68, 0.62, 0.54, 1.0)), (0.55, (0.84, 0.79, 0.71, 1.0)), (0.86, (0.92, 0.89, 0.84, 1.0))])
    mix_coat = nodes.new("ShaderNodeMix")
    mix_coat.data_type = "RGBA"
    links.new(white_mask, mix_coat.inputs["Factor"])
    links.new(mix_cg.outputs["Result"], mix_coat.inputs["A"])
    links.new(white_col, mix_coat.inputs["B"])
    links.new(mix_coat.outputs["Result"], bsdf_n.inputs["Base Color"])
    links.new(m_mix_val(fur_n, 0.80, 0.94), bsdf_n.inputs["Roughness"])

    bump_n = nodes.new("ShaderNodeBump")
    bump_n.inputs["Strength"].default_value = 0.58
    bump_n.inputs["Distance"].default_value = 0.0045
    links.new(fur_n, bump_n.inputs["Height"])
    links.new(bump_n.outputs["Normal"], bsdf_n.inputs["Normal"])

    toller_coat.data.materials.append(bake_mat)

    img_diff = bpy.data.images.new("toller_coat_diff_2k", 2048, 2048, alpha=False)
    img_norm = bpy.data.images.new("toller_coat_nor_gl_2k", 2048, 2048, alpha=False)
    img_norm.colorspace_settings.name = "Non-Color"
    img_rgh = bpy.data.images.new("toller_coat_rgh_2k", 2048, 2048, alpha=False)
    img_rgh.colorspace_settings.name = "Non-Color"
    img_ao = bpy.data.images.new("toller_coat_ao_2k", 2048, 2048, alpha=False)
    img_ao.colorspace_settings.name = "Non-Color"

    img_node = nodes.new("ShaderNodeTexImage")
    nt.nodes.active = img_node

    scene.render.engine = "CYCLES"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = False
    scene.render.bake.margin = 4
    scene.render.bake.use_clear = True

    with bpy.context.temp_override(object=toller_coat, active_object=toller_coat, selected_objects=[toller_coat]):
        img_node.image = img_diff
        scene.render.bake.use_pass_direct = False
        scene.render.bake.use_pass_indirect = False
        scene.render.bake.use_pass_color = True
        bpy.ops.object.bake(type="DIFFUSE")

        img_node.image = img_norm
        scene.render.bake.normal_space = "TANGENT"
        scene.render.bake.normal_r = "POS_X"
        scene.render.bake.normal_g = "POS_Y"
        scene.render.bake.normal_b = "POS_Z"
        bpy.ops.object.bake(type="NORMAL")

        img_node.image = img_rgh
        bpy.ops.object.bake(type="ROUGHNESS")

        img_node.image = img_ao
        bpy.ops.object.bake(type="AO")

    for im in (img_diff, img_norm, img_rgh, img_ao):
        im.pack()

    mat_baked = bpy.data.materials.new("toller_coat_pbr")
    mat_baked.use_nodes = True
    mat_baked.use_backface_culling = True
    bnt = mat_baked.node_tree
    bnt.nodes.clear()
    bout = bnt.nodes.new("ShaderNodeOutputMaterial")
    bbsdf = bnt.nodes.new("ShaderNodeBsdfPrincipled")
    bbsdf.inputs["Specular IOR Level"].default_value = 0.22
    bnt.links.new(bbsdf.outputs["BSDF"], bout.inputs["Surface"])

    t_diff = bnt.nodes.new("ShaderNodeTexImage")
    t_diff.image = img_diff
    t_norm = bnt.nodes.new("ShaderNodeTexImage")
    t_norm.image = img_norm
    t_rgh = bnt.nodes.new("ShaderNodeTexImage")
    t_rgh.image = img_rgh
    t_ao = bnt.nodes.new("ShaderNodeTexImage")
    t_ao.image = img_ao

    ao_soft = bnt.nodes.new("ShaderNodeMix")
    ao_soft.data_type = "RGBA"
    ao_soft.inputs["Factor"].default_value = 0.45
    ao_soft.inputs["A"].default_value = (1.0, 1.0, 1.0, 1.0)
    bnt.links.new(t_ao.outputs["Color"], ao_soft.inputs["B"])

    col_ao = bnt.nodes.new("ShaderNodeMix")
    col_ao.data_type = "RGBA"
    col_ao.blend_type = "MULTIPLY"
    col_ao.inputs["Factor"].default_value = 1.0
    bnt.links.new(t_diff.outputs["Color"], col_ao.inputs["A"])
    bnt.links.new(ao_soft.outputs["Result"], col_ao.inputs["B"])
    bnt.links.new(col_ao.outputs["Result"], bbsdf.inputs["Base Color"])
    bnt.links.new(t_rgh.outputs["Color"], bbsdf.inputs["Roughness"])

    nmap = bnt.nodes.new("ShaderNodeNormalMap")
    nmap.inputs["Strength"].default_value = 1.35
    bnt.links.new(t_norm.outputs["Color"], nmap.inputs["Color"])
    bnt.links.new(nmap.outputs["Normal"], bbsdf.inputs["Normal"])

    toller_coat.data.materials[0] = mat_baked

    # 3. Face Details & Stitched Leather/Brass Collar
    def add_prim_obj(name, prim_type, loc, rot=(0, 0, 0), scale=(1, 1, 1), mat=None, front_uv=False, **kwargs):
        bm_p = bmesh.new()
        if prim_type == "SPHERE":
            bmesh.ops.create_uvsphere(bm_p, u_segments=kwargs.get("segs", 24), v_segments=kwargs.get("rings", 16), radius=kwargs.get("r", 0.02))
        elif prim_type == "CYL":
            bmesh.ops.create_cone(bm_p, cap_ends=True, cap_tris=False, segments=kwargs.get("segs", 32), radius1=kwargs.get("r1", 0.05), radius2=kwargs.get("r2", 0.05), depth=kwargs.get("d", 0.02))
        elif prim_type == "BOX":
            bmesh.ops.create_cube(bm_p, size=1.0)
            bmesh.ops.scale(bm_p, vec=kwargs.get("size", (0.02, 0.02, 0.02)), verts=bm_p.verts)
        for f in bm_p.faces:
            f.smooth = True
        uv_p = bm_p.loops.layers.uv.verify()
        for f in bm_p.faces:
            for lp in f.loops:
                if front_uv:
                    r_max = kwargs.get("r", 0.011) * 1.15
                    lp[uv_p].uv = (lp.vert.co.x / (2.0 * r_max) + 0.5, lp.vert.co.z / (2.0 * r_max) + 0.5)
                else:
                    lp[uv_p].uv = (lp.vert.co.x * 8.0 + 0.5, lp.vert.co.y * 8.0 + 0.5)
        me_p = bpy.data.meshes.new(name + "_Mesh")
        bm_p.to_mesh(me_p)
        bm_p.free()
        obj = bpy.data.objects.new(name, me_p)
        obj.location, obj.rotation_euler, obj.scale = loc, rot, scale
        scene.collection.objects.link(obj)
        if mat:
            obj.data.materials.append(mat)
        return obj

    def make_loft_obj(name, rings, mat=None, subsurf=1):
        bm_l = build_loft_bmesh(rings)
        uv_l2 = bm_l.loops.layers.uv.verify()
        for f in bm_l.faces:
            for lp in f.loops:
                lp[uv_l2].uv = (lp.vert.co.x * 6.0 + 0.5, lp.vert.co.z * 6.0 + 0.5)
        o = append_subsurf_part(scene, bm_l, name, subsurf=subsurf)
        if mat:
            o.data.materials.append(mat)
        return o

    eye_sz = 256
    yy, xx = np.mgrid[0:eye_sz, 0:eye_sz].astype(np.float32)
    nx = (xx / (eye_sz - 1)) * 2.0 - 1.0
    ny = (yy / (eye_sz - 1)) * 2.0 - 1.0
    er = np.sqrt(nx * nx + ny * ny)
    ang_e = np.arctan2(ny, nx)
    iris_fib = 0.5 + 0.5 * np.sin(ang_e * 28.0 + er * 10.0)
    eye_rgb = np.zeros((eye_sz, eye_sz, 3), dtype=np.float32)
    eye_rgb[:, :, 0] = 0.30 + 0.16 * iris_fib
    eye_rgb[:, :, 1] = 0.11 + 0.08 * iris_fib
    eye_rgb[:, :, 2] = 0.02 + 0.02 * iris_fib
    limbal = np.clip((er - 0.66) / 0.14, 0.0, 1.0)
    eye_rgb *= (1.0 - 0.85 * limbal)[..., None]
    eye_rgb[er < 0.32] = [0.015, 0.012, 0.012]
    img_eye = bpy.data.images.new("toller_eye_amber_512", eye_sz, eye_sz, alpha=False)
    rgba_eye = np.ones((eye_sz, eye_sz, 4), dtype=np.float32)
    rgba_eye[:, :, :3] = eye_rgb[::-1, :, :]
    img_eye.pixels.foreach_set(rgba_eye.ravel())
    img_eye.pack()

    mat_eye = bpy.data.materials.new("toller_amber_eye_pbr")
    mat_eye.use_nodes = True
    mat_eye.use_backface_culling = True
    ent = mat_eye.node_tree
    eb = ent.nodes["Principled BSDF"]
    eb.inputs["Roughness"].default_value = 0.04
    eb.inputs["Coat Weight"].default_value = 0.90
    eb.inputs["Coat Roughness"].default_value = 0.02
    etx = ent.nodes.new("ShaderNodeTexImage")
    etx.image = img_eye
    ent.links.new(etx.outputs["Color"], eb.inputs["Base Color"])

    mat_nose = bpy.data.materials.new("toller_nose_pbr")
    mat_nose.use_nodes = True
    mat_nose.use_backface_culling = True
    nnt = mat_nose.node_tree
    nb = nnt.nodes["Principled BSDF"]
    nb.inputs["Base Color"].default_value = (0.38, 0.17, 0.15, 1.0)
    nb.inputs["Roughness"].default_value = 0.42
    nb.inputs["Coat Weight"].default_value = 0.35
    nb.inputs["Coat Roughness"].default_value = 0.18
    ntc = nnt.nodes.new("ShaderNodeTexCoord")
    nns = nnt.nodes.new("ShaderNodeTexNoise")
    nns.inputs["Scale"].default_value = 260.0
    nns.inputs["Detail"].default_value = 8.0
    nbp = nnt.nodes.new("ShaderNodeBump")
    nbp.inputs["Strength"].default_value = 0.32
    nbp.inputs["Distance"].default_value = 0.001
    nnt.links.new(ntc.outputs["Object"], nns.inputs["Vector"])
    nnt.links.new(nns.outputs["Fac"], nbp.inputs["Height"])
    nnt.links.new(nbp.outputs["Normal"], nb.inputs["Normal"])

    mat_dark = bpy.data.materials.new("toller_dark_pbr")
    mat_dark.use_nodes = True
    mat_dark.use_backface_culling = True
    mat_dark.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.09, 0.04, 0.03, 1.0)
    mat_dark.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.32

    mat_leather = bpy.data.materials.new("toller_collar_leather_pbr")
    mat_leather.use_nodes = True
    mat_leather.use_backface_culling = True
    lnt = mat_leather.node_tree
    lb = lnt.nodes["Principled BSDF"]
    lb.inputs["Base Color"].default_value = (0.055, 0.028, 0.015, 1.0)
    lb.inputs["Roughness"].default_value = 0.58
    ltc = lnt.nodes.new("ShaderNodeTexCoord")
    lns = lnt.nodes.new("ShaderNodeTexNoise")
    lns.inputs["Scale"].default_value = 180.0
    lns.inputs["Detail"].default_value = 6.0
    lbp = lnt.nodes.new("ShaderNodeBump")
    lbp.inputs["Strength"].default_value = 0.25
    lbp.inputs["Distance"].default_value = 0.0015
    lnt.links.new(ltc.outputs["Object"], lns.inputs["Vector"])
    lnt.links.new(lns.outputs["Fac"], lbp.inputs["Height"])
    lnt.links.new(lbp.outputs["Normal"], lb.inputs["Normal"])

    mat_brass = bpy.data.materials.new("toller_collar_brass_pbr")
    mat_brass.use_nodes = True
    mat_brass.use_backface_culling = True
    mat_brass.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.74, 0.56, 0.20, 1.0)
    mat_brass.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = 0.90
    mat_brass.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.30

    add_prim_obj("TollerNoseMain", "SPHERE", (0.0, -0.445, 0.543), scale=(1.08, 0.72, 0.64), r=0.0165, mat=mat_nose)
    add_prim_obj("TollerNoseBridge", "SPHERE", (0.0, -0.439, 0.548), scale=(1.02, 0.85, 0.45), r=0.0145, mat=mat_nose)
    add_prim_obj("TollerPhiltrum", "BOX", (0.0, -0.444, 0.537), size=(0.0025, 0.005, 0.010), mat=mat_dark)
    for s in (-1.0, 1.0):
        tag = "L" if s > 0 else "R"
        add_prim_obj(f"TollerNoseWing_{tag}", "SPHERE", (s * 0.0092, -0.448, 0.544), scale=(0.95, 0.85, 0.85), r=0.0090, mat=mat_nose)
        add_prim_obj(f"TollerNostril_{tag}", "SPHERE", (s * 0.0072, -0.455, 0.543), rot=(0, s * 0.35, 0), scale=(0.70, 0.50, 1.05), r=0.0046, mat=mat_dark)

        ex, ey, ez = s * 0.032, -0.354, 0.583
        add_prim_obj(f"TollerEye_{tag}", "SPHERE", (ex, ey, ez), rot=(0.0, 0.0, s * math.radians(-12.0)), scale=(0.95, 0.86, 0.95), r=0.0112, mat=mat_eye, front_uv=True)
        up_pts, lo_pts = [], []
        for k in range(7):
            tk = (k - 3) / 3.0
            arch = math.cos(tk * 1.15)
            px_e = ex + s * (tk * 0.0098)
            py_e = ey - 0.0072 * arch
            up_pts.append((px_e, py_e, ez + 0.0078 + 0.0032 * arch))
            lo_pts.append((px_e, py_e + 0.0006, ez - 0.0070 - 0.0025 * arch))
        up_rings = [[(ep[0] + math.cos(a) * 0.0014, ep[1] + math.sin(a) * 0.0015, ep[2] + math.sin(a) * 0.0015) for a in [2 * math.pi * i / 8 for i in range(8)]] for ep in up_pts]
        lo_rings = [[(ep[0] + math.cos(a) * 0.0012, ep[1] + math.sin(a) * 0.0013, ep[2] + math.sin(a) * 0.0013) for a in [2 * math.pi * i / 8 for i in range(8)]] for ep in lo_pts]
        make_loft_obj(f"TollerEyelidUp_{tag}", up_rings, mat_dark, subsurf=1)
        make_loft_obj(f"TollerEyelidLo_{tag}", lo_rings, mat_dark, subsurf=1)

    c_center = Vector((0.0, -0.222, 0.478))
    c_tilt = math.radians(44.0)
    c_mat = Matrix.Translation(c_center) @ Euler((c_tilt, 0.0, 0.0), "XYZ").to_matrix().to_4x4()
    b_world_pts = []
    for si in range(36):
        ang = 2.0 * math.pi * si / 36
        dir_w = (c_mat.to_3x3() @ Vector((math.sin(ang), math.cos(ang), 0.0)).normalized()).normalized()
        hit, loc, _norm, _idx = toller_coat.ray_cast(c_center + dir_w * 0.22, -dir_w, distance=0.20)
        b_world_pts.append((dir_w, (loc - c_center).length if hit else 0.082))

    c_rings = []
    for z_off, dr in [(-0.015, -0.002), (-0.011, 0.0045), (0.0, 0.0065), (0.011, 0.0045), (0.015, -0.002)]:
        z_vec = c_mat.to_3x3() @ Vector((0, 0, z_off))
        c_rings.append([(c_center + dir_w * (r_surf + dr) + z_vec).to_tuple() for dir_w, r_surf in b_world_pts])
    make_loft_obj("TollerCollarStrap", c_rings, mat_leather, subsurf=1)

    front_dir = (c_mat.to_3x3() @ Vector((0.0, -1.0, 0.0))).normalized()
    r_front = b_world_pts[18][1]
    buckle_dir = (c_mat.to_3x3() @ Vector((-0.26, -0.965, 0.0))).normalized()
    b_pos = c_center + buckle_dir * (b_world_pts[16][1] + 0.007)
    b_rot = (c_tilt, 0.0, math.radians(-16.0))
    add_prim_obj("CollarBuckleTop", "BOX", b_pos + (c_mat.to_3x3() @ Vector((0, 0, 0.015))), rot=b_rot, size=(0.024, 0.006, 0.005), mat=mat_brass)
    add_prim_obj("CollarBuckleBot", "BOX", b_pos + (c_mat.to_3x3() @ Vector((0, 0, -0.015))), rot=b_rot, size=(0.024, 0.006, 0.005), mat=mat_brass)
    add_prim_obj("CollarBuckleL", "BOX", b_pos + (c_mat.to_3x3() @ Vector((-0.010, 0, 0))), rot=b_rot, size=(0.005, 0.006, 0.032), mat=mat_brass)
    add_prim_obj("CollarBuckleR", "BOX", b_pos + (c_mat.to_3x3() @ Vector((0.010, 0, 0))), rot=b_rot, size=(0.006, 0.007, 0.032), mat=mat_brass)
    add_prim_obj("CollarBuckleProng", "BOX", b_pos + (c_mat.to_3x3() @ Vector((0.0, -0.003, 0))), rot=b_rot, size=(0.018, 0.003, 0.004), mat=mat_brass)
    k_dir = (c_mat.to_3x3() @ Vector((-0.52, -0.85, 0.0))).normalized()
    add_prim_obj("CollarLeatherKeeper", "BOX", c_center + k_dir * (b_world_pts[14][1] + 0.006), rot=(c_tilt, 0.0, math.radians(-30.0)), size=(0.011, 0.010, 0.034), mat=mat_leather)
    d_pos = c_center + front_dir * (r_front + 0.008) + Vector((0, 0, -0.012))
    add_prim_obj("TollerCollarDRing", "CYL", d_pos, rot=(0.0, math.pi * 0.5, 0.0), r1=0.010, r2=0.010, d=0.005, mat=mat_brass)
    t_pos = d_pos + Vector((0.0, -0.004, -0.022))
    add_prim_obj("TollerCollarTag", "CYL", t_pos, rot=(math.pi * 0.5, 0.0, 0.0), r1=0.014, r2=0.014, d=0.0032, mat=mat_brass)

    root = bpy.data.objects.new("NovaScotiaToller", None)
    scene.collection.objects.link(root)

    tri_total = 0
    for o in list(bpy.data.objects):
        if o is root or o.type != "MESH":
            continue
        o.parent = root
        tri_mod = o.modifiers.new("Triangulate", type="TRIANGULATE")
        tri_mod.min_vertices = 4
        tri_mod.keep_custom_normals = True
        with bpy.context.temp_override(object=o, active_object=o, selected_objects=[o]):
            bpy.ops.object.modifier_apply(modifier=tri_mod.name)
        tri_total += len(o.data.polygons)

    os.makedirs(os.path.dirname(out_glb), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )

    with open(out_glb, "rb") as f:
        magic, _v, _l = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67
        clen, _ct = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds = sum(1 for m in mats if m.get("doubleSided", False))
    assert missing_uv == 0 and missing_tan == 0 and ds == 0
    print(f"[FORGE-TOLLER-OK] tris={tri_total} meshes={len(meshes)} missing_uv=0 missing_tan=0 doubleSided=0")
    return {"tris": tri_total, "meshes": len(meshes)}


if __name__ == "__main__":
    build_toller_and_export()
