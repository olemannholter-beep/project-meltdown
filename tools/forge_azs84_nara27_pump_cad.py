"""Reproducible Blender 5.3 CLI / MCP generator for 109-part NARA-27 fuel pump CAD."""

from __future__ import annotations

import math
import os
import tempfile

import bpy
import bmesh
import numpy as np
from mathutils import Euler, Vector

ARTIFACT_DIR: str = (
    r"C:\Users\olema\.gemini\antigravity\brain\b9a17652-d657-4fd2-a78c-e8790cbf304f"
)
DST_GLB: str = (
    r"c:\Users\olema\Downloads\MELTDOWN\assets\models\exterior\soviet_fuel_pump_nara27.glb"
)
FONT_BOLD: str = r"C:\Windows\Fonts\arialbd.ttf"
FONT_MONO: str = r"C:\Windows\Fonts\consolab.ttf"


def g2b(x: float, y: float, z: float) -> Vector:
    return Vector((x, -z, y))


def rot_b(rx_deg: float, ry_deg: float, rz_deg: float) -> Euler:
    return Euler((math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)), "XYZ")


def get_or_make_mat(
    name: str,
    color: tuple[float, float, float, float] = (0.5, 0.5, 0.5, 1.0),
    metallic: float = 0.0,
    roughness: float = 0.5,
    alpha: float = 1.0,
) -> bpy.types.Material:
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return m


def make_tex_mat(
    name: str,
    img: bpy.types.Image,
    roughness: float = 0.45,
    metallic: float = 0.0,
    emissive_strength: float = 0.0,
) -> bpy.types.Material:
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    if emissive_strength > 0.0:
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emissive_strength
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return m


def render_ortho_card(
    img_name: str,
    w_px: int,
    h_px: int,
    ortho_w: float,
    ortho_h: float,
    bg_rgb: tuple[float, float, float],
    draw_fn,
) -> bpy.types.Image:
    win = bpy.context.window_manager.windows[0] if bpy.context.window_manager.windows else None
    tmp_scene = bpy.data.scenes.new(f"Bake_{img_name}")
    old_scene = win.scene if win else bpy.context.scene
    if win:
        win.scene = tmp_scene
    try:
        tmp_scene.render.engine = "CYCLES"
        tmp_scene.cycles.device = "CPU"
        tmp_scene.cycles.samples = 4
        tmp_scene.cycles.use_denoising = False
        tmp_scene.render.resolution_x = w_px
        tmp_scene.render.resolution_y = h_px
        tmp_scene.render.resolution_percentage = 100
        tmp_scene.render.image_settings.file_format = "PNG"
        tmp_scene.view_settings.view_transform = "Standard"

        world = bpy.data.worlds.new("BakeWorld")
        tmp_scene.world = world
        world.use_nodes = True
        w_bg = world.node_tree.nodes.get("Background")
        if w_bg:
            w_bg.inputs[0].default_value = (*bg_rgb, 1.0)
            w_bg.inputs[1].default_value = 1.0

        def make_em(col: tuple[float, float, float]) -> bpy.types.Material:
            mat = bpy.data.materials.new(f"TmpEm_{len(bpy.data.materials)}")
            mat.use_nodes = True
            nt = mat.node_tree
            nt.nodes.clear()
            out = nt.nodes.new("ShaderNodeOutputMaterial")
            em = nt.nodes.new("ShaderNodeEmission")
            em.inputs[0].default_value = (*col, 1.0)
            em.inputs[1].default_value = 1.0
            nt.links.new(em.outputs[0], out.inputs[0])
            return mat

        font_bold = bpy.data.fonts.load(FONT_BOLD, check_existing=True)
        font_mono = bpy.data.fonts.load(FONT_MONO, check_existing=True)

        def add_rect(cx: float, cy: float, rw: float, rh: float, col: tuple[float, float, float], z: float = 0.01) -> None:
            bm = bmesh.new()
            bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=0.5)
            for v in bm.verts:
                v.co.x = cx + v.co.x * rw
                v.co.y = cy + v.co.y * rh
                v.co.z = z
            me = bpy.data.meshes.new("CardRect")
            bm.to_mesh(me)
            bm.free()
            obj = bpy.data.objects.new("CardRect", me)
            tmp_scene.collection.objects.link(obj)
            obj.data.materials.append(make_em(col))

        def add_text(txt: str, cx: float, cy: float, size: float, col: tuple[float, float, float], mono: bool = False, z: float = 0.03) -> None:
            cu = bpy.data.curves.new("CardTxt", "FONT")
            cu.body = txt
            cu.font = font_mono if mono else font_bold
            cu.size = size
            cu.align_x = "CENTER"
            cu.align_y = "CENTER"
            obj = bpy.data.objects.new("CardTxt", cu)
            tmp_scene.collection.objects.link(obj)
            obj.location = (cx, cy, z)
            obj.data.materials.append(make_em(col))

        draw_fn(add_rect, add_text)

        cam_d = bpy.data.cameras.new("BakeCam")
        cam_d.type = "ORTHO"
        cam_d.ortho_scale = max(ortho_w, ortho_h * (w_px / h_px))
        cam_o = bpy.data.objects.new("BakeCam", cam_d)
        tmp_scene.collection.objects.link(cam_o)
        cam_o.location = (0.0, 0.0, 2.0)
        tmp_scene.camera = cam_o

        tmp_png = os.path.join(tempfile.gettempdir(), f"{img_name}.png")
        tmp_scene.render.filepath = tmp_png
        bpy.ops.render.render(scene=tmp_scene.name, write_still=True)

        img = bpy.data.images.load(tmp_png, check_existing=False)
        img.name = img_name
        img.colorspace_settings.name = "sRGB"
        arr = np.array(img.pixels[:], dtype=np.float32).reshape((h_px, w_px, 4))
        rng = np.random.default_rng(abs(hash(img_name)) & 0xFFFF)
        noise = rng.normal(0.0, 0.014, size=(h_px, w_px, 1)).astype(np.float32)
        arr[:, :, :3] = np.clip(arr[:, :, :3] + noise, 0.0, 1.0)
        img.pixels.foreach_set(arr.ravel())
        img.filepath_raw = tmp_png
        img.file_format = "PNG"
        img.save()
        img.reload()
        img.colorspace_settings.name = "sRGB"
        img.pack()
        try:
            os.remove(tmp_png)
        except OSError:
            pass
        return img
    finally:
        if win:
            win.scene = old_scene
        for obj in list(tmp_scene.objects):
            bpy.data.objects.remove(obj, do_unlink=True)
        bpy.data.scenes.remove(tmp_scene)


def draw_pump_dial(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 0.94, 0.64, (0.76, 0.72, 0.62), z=0.005)
    add_rect(0.0, 0.0, 0.88, 0.58, (0.86, 0.82, 0.72), z=0.010)
    add_rect(0.0, 0.235, 0.86, 0.009, (0.10, 0.10, 0.09), z=0.015)
    add_rect(0.0, -0.235, 0.86, 0.009, (0.10, 0.10, 0.09), z=0.015)
    add_rect(0.0, 0.12, 0.54, 0.105, (0.04, 0.04, 0.04), z=0.016)
    for i, ch in enumerate(["0", "0", "0", "0"]):
        dx = -0.18 + i * 0.09
        add_rect(dx, 0.12, 0.072, 0.082, (0.09, 0.09, 0.09), z=0.020)
        add_text(ch, dx, 0.12, 0.082, (0.94, 0.91, 0.84), mono=True, z=0.03)
    add_rect(0.18, 0.12, 0.072, 0.082, (0.90, 0.87, 0.78), z=0.020)
    add_text("0", 0.18, 0.12, 0.082, (0.05, 0.05, 0.05), mono=True, z=0.03)
    add_rect(0.135, 0.092, 0.014, 0.014, (0.95, 0.92, 0.85), z=0.03)
    add_text("ЛИТРЫ", 0.0, 0.034, 0.048, (0.06, 0.06, 0.05), mono=False, z=0.03)
    add_rect(0.0, -0.052, 0.44, 0.096, (0.04, 0.04, 0.04), z=0.016)
    for i, ch in enumerate(["0", "0", "0"]):
        dx = -0.135 + i * 0.09
        add_rect(dx, -0.052, 0.072, 0.076, (0.09, 0.09, 0.09), z=0.020)
        add_text(ch, dx, -0.052, 0.074, (0.94, 0.91, 0.84), mono=True, z=0.03)
    add_rect(0.135, -0.052, 0.072, 0.076, (0.90, 0.87, 0.78), z=0.020)
    add_text("0", 0.135, -0.052, 0.074, (0.05, 0.05, 0.05), mono=True, z=0.03)
    add_rect(0.090, -0.076, 0.014, 0.014, (0.95, 0.92, 0.85), z=0.03)
    add_text("РУБЛИ", 0.0, -0.128, 0.044, (0.06, 0.06, 0.05), mono=False, z=0.03)
    add_rect(0.0, -0.180, 0.24, 0.048, (0.05, 0.05, 0.05), z=0.016)
    add_text("0.30", 0.0, -0.180, 0.042, (0.92, 0.88, 0.78), mono=True, z=0.03)
    add_text("ЦЕНА • КОП/Л", 0.0, -0.218, 0.028, (0.08, 0.08, 0.07), mono=False, z=0.03)


def draw_pump_header(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 0.96, 0.46, (0.86, 0.81, 0.66), z=0.005)
    add_rect(0.0, 0.0, 0.90, 0.40, (0.94, 0.89, 0.76), z=0.010)
    add_text("АИ-76", 0.0, 0.0, 0.27, (0.04, 0.04, 0.04), mono=False, z=0.03)


def build_nara27_pump() -> list[bpy.types.Object]:
    img_dial = render_ortho_card("img_nara27_dial", 1024, 716, 1.0, 0.70, (0.18, 0.17, 0.15), draw_pump_dial)
    img_head = render_ortho_card("img_nara27_header", 512, 256, 1.0, 0.50, (0.78, 0.73, 0.58), draw_pump_header)

    mat_teal = get_or_make_mat("teal_enamel", (0.045, 0.12, 0.11, 1.0), metallic=0.18, roughness=0.52)
    mat_cream = get_or_make_mat("cream_enamel", (0.64, 0.59, 0.45, 1.0), metallic=0.10, roughness=0.46)
    mat_red = get_or_make_mat("alarm_red", (0.38, 0.045, 0.032, 1.0), metallic=0.16, roughness=0.48)
    mat_chrome = get_or_make_mat("chrome_steel", (0.72, 0.74, 0.77, 1.0), metallic=0.92, roughness=0.22)
    mat_steel = get_or_make_mat("forged_steel", (0.10, 0.11, 0.12, 1.0), metallic=0.84, roughness=0.44)
    mat_conc = get_or_make_mat("precast_concrete", (0.34, 0.35, 0.33, 1.0), metallic=0.0, roughness=0.90)
    mat_brass = get_or_make_mat("brass", (0.62, 0.44, 0.14, 1.0), metallic=0.86, roughness=0.32)
    mat_rubber = get_or_make_mat("rubber_black", (0.03, 0.03, 0.035, 1.0), metallic=0.02, roughness=0.86)
    mat_glass = get_or_make_mat("glass_window", (0.78, 0.86, 0.88, 1.0), metallic=0.02, roughness=0.05, alpha=0.09)
    mat_striped = get_or_make_mat("hazard_striped", (0.68, 0.44, 0.04, 1.0), metallic=0.25, roughness=0.45)
    mat_dial = make_tex_mat("baked_pump_dial", img_dial, roughness=0.35, metallic=0.02, emissive_strength=0.10)
    mat_hdr = make_tex_mat("baked_pump_header", img_head, roughness=0.30, metallic=0.0, emissive_strength=0.55)

    col_root = bpy.data.collections.new("Nara27Pump")
    bpy.context.scene.collection.children.link(col_root)

    def link_mesh(name: str, bm: bmesh.types.BMesh, mat: bpy.types.Material, smooth: bool = False) -> bpy.types.Object:
        me = bpy.data.meshes.new(name)
        bm.normal_update()
        bm.to_mesh(me)
        bm.free()
        if smooth:
            for p in me.polygons:
                p.use_smooth = True
        obj = bpy.data.objects.new(name, me)
        col_root.objects.link(obj)
        obj.data.materials.append(mat)
        return obj

    def add_bevel_box(name: str, size_xyz, godot_pos, mat, bevel_w: float = 0.012, segs: int = 2, rot_euler=None):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        sx, sy, sz = size_xyz[0], size_xyz[2], size_xyz[1]
        for v in bm.verts:
            v.co.x *= sx
            v.co.y *= sy
            v.co.z *= sz
        if bevel_w > 0.0:
            bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel_w, segments=segs, affect="EDGES", clamp_overlap=True)
        if rot_euler:
            bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot_euler.to_matrix())
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(*godot_pos))
        return link_mesh(name, bm, mat, smooth=(segs >= 2))

    def add_cyl(name: str, r1: float, r2: float, depth: float, godot_pos, mat, segs: int = 20, rot_euler=None, bevel_w: float = 0.002, cyl_uv: bool = False):
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=depth)
        if bevel_w > 0.0:
            cap_edges = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-4]
            if cap_edges:
                bmesh.ops.bevel(bm, geom=cap_edges, offset=bevel_w, segments=2, affect="EDGES", clamp_overlap=True)
        if cyl_uv:
            uv_lay = bm.loops.layers.uv.new("UVMap")
            for f in bm.faces:
                for l in f.loops:
                    ang = math.atan2(l.vert.co.y, l.vert.co.x) / (2.0 * math.pi) + 0.5
                    l[uv_lay].uv = (ang, l.vert.co.z * 2.2)
        if rot_euler:
            bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot_euler.to_matrix())
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(*godot_pos))
        return link_mesh(name, bm, mat, smooth=True)

    def add_rounded_cabinet_section(name: str, w: float, d: float, y0: float, y1: float, r_corner: float, mat, round_top: bool = False):
        bm = bmesh.new()
        hw, hd = w * 0.5 - r_corner, d * 0.5 - r_corner
        pts = []
        segs_c = 6
        for cx, cy, a0 in [(hw, hd, 0.0), (-hw, hd, math.pi * 0.5), (-hw, -hd, math.pi), (hw, -hd, math.pi * 1.5)]:
            for i in range(segs_c + 1):
                a = a0 + (math.pi * 0.5) * (i / segs_c)
                pts.append((cx + math.cos(a) * r_corner, cy + math.sin(a) * r_corner))
        face = bm.faces.new([bm.verts.new((px, py, y0)) for px, py in pts])
        bmesh.ops.recalc_face_normals(bm, faces=[face])
        res = bmesh.ops.extrude_face_region(bm, geom=[face])
        for v in [e for e in res["geom"] if isinstance(e, bmesh.types.BMVert)]:
            v.co.z = y1
        top_edges = [e for f in [e for e in res["geom"] if isinstance(e, bmesh.types.BMFace)] for e in f.edges]
        bmesh.ops.bevel(bm, geom=top_edges, offset=(0.055 if round_top else 0.005), segments=(5 if round_top else 2), affect="EDGES", clamp_overlap=True)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        return link_mesh(name, bm, mat, smooth=True)

    def add_rounded_frame(name: str, outer_w: float, outer_h: float, thickness: float, depth: float, r_out: float, r_in: float, godot_pos, mat):
        bm = bmesh.new()
        def loop_pts(w: float, h: float, r: float):
            hw, hh = w * 0.5 - r, h * 0.5 - r
            out = []
            for cx, cy, a0 in [(hw, hh, 0.0), (-hw, hh, math.pi * 0.5), (-hw, -hh, math.pi), (hw, -hh, math.pi * 1.5)]:
                for i in range(5):
                    a = a0 + (math.pi * 0.5) * (i / 4)
                    out.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
            return out
        po = loop_pts(outer_w, outer_h, r_out)
        pi = loop_pts(outer_w - 2 * thickness, outer_h - 2 * thickness, max(0.008, r_in))
        n = len(po)
        vo_f = [bm.verts.new((x, -depth * 0.5, y)) for x, y in po]
        vi_f = [bm.verts.new((x, -depth * 0.5, y)) for x, y in pi]
        vo_b = [bm.verts.new((x, depth * 0.5, y)) for x, y in po]
        vi_b = [bm.verts.new((x, depth * 0.5, y)) for x, y in pi]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((vo_f[i], vo_f[j], vi_f[j], vi_f[i]))
            bm.faces.new((vi_b[i], vi_b[j], vo_b[j], vo_b[i]))
            bm.faces.new((vo_b[i], vo_b[j], vo_f[j], vo_f[i]))
            bm.faces.new((vi_f[i], vi_f[j], vi_b[j], vi_b[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.004, segments=2, affect="EDGES", clamp_overlap=True)
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(*godot_pos))
        return link_mesh(name, bm, mat, smooth=True)

    def add_swept_tube(name: str, godot_pts, radius: float, mat, segs: int = 14, arc_uv: bool = False):
        pts = [g2b(*p) for p in godot_pts]
        bm = bmesh.new()
        uv_lay = bm.loops.layers.uv.new("UVMap") if arc_uv else None
        rings = []
        arc_len = [0.0]
        for idx in range(1, len(pts)):
            arc_len.append(arc_len[-1] + (pts[idx] - pts[idx - 1]).length)
        for idx, p in enumerate(pts):
            t = (pts[1] - pts[0]).normalized() if idx == 0 else ((pts[-1] - pts[-2]).normalized() if idx == len(pts) - 1 else (pts[idx + 1] - pts[idx - 1]).normalized())
            up = Vector((0, 0, 1)) if abs(t.z) < 0.92 else Vector((1, 0, 0))
            u = t.cross(up).normalized()
            v = t.cross(u).normalized()
            rings.append([bm.verts.new(p + (u * math.cos(2.0 * math.pi * s / segs) + v * math.sin(2.0 * math.pi * s / segs)) * radius) for s in range(segs)])
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]
            for s in range(segs):
                sn = (s + 1) % segs
                f = bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
                if arc_uv:
                    v0, v1 = arc_len[i] * 2.2, arc_len[i + 1] * 2.2
                    u0, u1 = float(s) / segs, float(s + 1) / segs
                    for loop, uv in zip(f.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                        loop[uv_lay].uv = uv
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        return link_mesh(name, bm, mat, smooth=True)

    def add_uv_card(name: str, w: float, h: float, godot_pos, face_dir_z: float, mat):
        bm = bmesh.new()
        uv_layer = bm.loops.layers.uv.new("UVMap")
        hw, hh = w * 0.5, h * 0.5
        p = g2b(*godot_pos)
        coords = [(-hw, 0, -hh), (hw, 0, -hh), (hw, 0, hh), (-hw, 0, hh)] if face_dir_z > 0 else [(hw, 0, -hh), (-hw, 0, -hh), (-hw, 0, hh), (hw, 0, hh)]
        face = bm.faces.new([bm.verts.new(p + Vector(c)) for c in coords])
        for loop, uv in zip(face.loops, [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]):
            loop[uv_layer].uv = uv
        bmesh.ops.recalc_face_normals(bm, faces=[face])
        return link_mesh(name, bm, mat, smooth=False)

    add_bevel_box("PumpConcretePlinth", (0.98, 0.11, 0.68), (0.0, 0.055, 0.0), mat_conc, bevel_w=0.018, segs=2)
    add_bevel_box("PumpCastSkirt", (0.78, 0.05, 0.48), (0.0, 0.135, 0.0), mat_steel, bevel_w=0.008, segs=2)
    for sz in (-1.0, 1.0):
        add_bevel_box(f"PlinthSpecPlate_{int(sz)}", (0.28, 0.062, 0.016), (0.0, 0.055, sz * 0.342), mat_steel, bevel_w=0.003, segs=1)
        for rx in (-0.115, 0.115):
            add_cyl(f"PlinthPlateRivet_{int(sz)}_{int(rx*100)}", 0.006, 0.006, 0.012, (rx, 0.055, sz * 0.351), mat_chrome, segs=8, rot_euler=rot_b(90, 0, 0))
    for ax in (-0.36, 0.36):
        for az in (-0.21, 0.21):
            add_cyl(f"PlinthAnchorBolt_{int(ax*100)}_{int(az*100)}", 0.015, 0.015, 0.035, (ax, 0.13, az), mat_chrome, segs=6)

    for side in (-1.0, 1.0):
        tag = "L" if side < 0 else "R"
        hoop_pts = [
            (side * 0.36, 0.02, -0.34), (side * 0.36, 0.25, -0.34), (side * 0.48, 0.26, -0.33),
            (side * 0.55, 0.26, -0.24), (side * 0.57, 0.26, -0.10), (side * 0.57, 0.26,  0.10),
            (side * 0.55, 0.26,  0.24), (side * 0.48, 0.26,  0.33), (side * 0.36, 0.25,  0.34), (side * 0.36, 0.02,  0.34),
        ]
        add_swept_tube(f"CrashHoopRail_{tag}", hoop_pts, 0.023, mat_striped, segs=14, arc_uv=True)
        add_cyl(f"CrashMidPost_{tag}", 0.022, 0.022, 0.25, (side * 0.57, 0.13, 0.0), mat_striped, segs=12, cyl_uv=True)
        for fx, fz in [(side * 0.36, -0.34), (side * 0.57, 0.0), (side * 0.36, 0.34)]:
            add_cyl(f"CrashFootPlate_{tag}_{int(fz*100)}", 0.048, 0.052, 0.024, (fx, 0.012, fz), mat_steel, segs=12)
            for bx in (-0.028, 0.028):
                add_cyl(f"HoopFootBolt_{tag}_{int(fz*100)}_{int(bx*1000)}", 0.008, 0.008, 0.018, (fx + bx, 0.025, fz), mat_chrome, segs=6)

    add_rounded_cabinet_section("CabinetLowerTeal", 0.72, 0.42, 0.15, 0.89, 0.055, mat_teal, round_top=False)
    add_rounded_cabinet_section("CabinetMidCrimson", 0.73, 0.43, 0.89, 0.97, 0.056, mat_red, round_top=False)
    add_rounded_cabinet_section("CabinetUpperCream", 0.72, 0.42, 0.97, 1.60, 0.055, mat_cream, round_top=True)
    for sx in (-1.0, 1.0):
        for sz in (-0.145, 0.145):
            add_bevel_box(f"SidePanelBead_{int(sx)}_{int(sz*100)}", (0.012, 1.32, 0.012), (sx * 0.361, 0.86, sz), mat_steel, bevel_w=0.002, segs=1)

    for sz in (-1.0, 1.0):
        dz = sz * 0.214
        add_bevel_box(f"ServiceDoor_{int(sz)}", (0.50, 0.58, 0.024), (0.0, 0.50, dz), mat_teal, bevel_w=0.006, segs=2)
        hx, lx = -sz * 0.245, sz * 0.205
        for hy in (0.31, 0.69):
            add_cyl(f"DoorHinge_{int(sz)}_{int(hy*100)}", 0.011, 0.011, 0.055, (hx, hy, dz + sz * 0.012), mat_steel, segs=10)
        add_bevel_box(f"DoorLatch_{int(sz)}", (0.024, 0.065, 0.028), (lx, 0.50, dz + sz * 0.014), mat_chrome, bevel_w=0.004, segs=1)
        add_bevel_box(f"DoorPlate_{int(sz)}", (0.14, 0.038, 0.014), (0.0, 0.735, dz + sz * 0.012), mat_steel, bevel_w=0.002, segs=1)
        for rx in (-0.055, 0.055):
            add_cyl(f"DoorPlateRivet_{int(sz)}_{int(rx*1000)}", 0.004, 0.004, 0.012, (rx, 0.735, sz * 0.228), mat_brass, segs=6, rot_euler=rot_b(90, 0, 0))
        for col_x in (-0.105, 0.105):
            for li in range(5):
                add_bevel_box(f"DoorLouver_{int(sz)}_{int(col_x*100)}_{li}", (0.16, 0.016, 0.018), (col_x, 0.55 + li * 0.032, dz + sz * 0.012), mat_teal, bevel_w=0.003, segs=1, rot_euler=rot_b(-sz * 24.0, 0, 0))

    for sz in (-1.0, 1.0):
        fz = sz * 0.216
        add_rounded_frame(f"MeterChromeBezel_{int(sz)}", 0.54, 0.39, 0.032, 0.042, 0.045, 0.026, (0.0, 1.27, fz), mat_chrome)
        add_uv_card(f"MeterDialFace_{int(sz)}", 0.48, 0.335, (0.0, 1.27, fz - sz * 0.005), sz, mat_dial)
        add_bevel_box(f"MeterGlass_{int(sz)}", (0.48, 0.33, 0.008), (0.0, 1.27, fz + sz * 0.014), mat_glass, bevel_w=0.001, segs=1)
        for bx in (-0.23, 0.23):
            for by in (1.10, 1.44):
                add_cyl(f"BezelBolt_{int(sz)}_{int(bx*100)}_{int(by*100)}", 0.007, 0.007, 0.014, (bx, by, sz * 0.236), mat_chrome, segs=6, rot_euler=rot_b(90, 0, 0))

    add_rounded_cabinet_section("HeaderBaseCollar", 0.48, 0.20, 1.59, 1.63, 0.025, mat_steel, round_top=False)
    add_rounded_cabinet_section("HeaderCreamHousing", 0.46, 0.18, 1.63, 1.87, 0.035, mat_cream, round_top=True)
    for sz in (-1.0, 1.0):
        add_uv_card(f"HeaderSign_{int(sz)}", 0.39, 0.175, (0.0, 1.745, sz * 0.092), sz, mat_hdr)

    add_bevel_box("HolsterHousing", (0.07, 0.34, 0.15), (0.355, 1.25, 0.0), mat_steel, bevel_w=0.006, segs=2)
    add_bevel_box("HolsterRecessSlot", (0.04, 0.28, 0.095), (0.375, 1.25, 0.0), mat_rubber, bevel_w=0.003, segs=1)
    add_cyl("NozzleSpout", 0.013, 0.010, 0.21, (0.395, 1.33, 0.0), mat_chrome, segs=12, rot_euler=rot_b(0, -18, 0))
    add_bevel_box("NozzleBody", (0.042, 0.11, 0.056), (0.405, 1.19, 0.0), mat_chrome, bevel_w=0.006, segs=2, rot_euler=rot_b(0, -6, 0))
    add_bevel_box("NozzleHandle", (0.036, 0.13, 0.038), (0.415, 1.09, -0.025), mat_chrome, bevel_w=0.005, segs=2, rot_euler=rot_b(16, 0, 0))
    add_bevel_box("NozzleTriggerGuard", (0.032, 0.11, 0.068), (0.415, 1.09, 0.022), mat_steel, bevel_w=0.003, segs=1, rot_euler=rot_b(14, 0, 0))
    add_cyl("NozzleTriggerLever", 0.007, 0.007, 0.075, (0.415, 1.10, 0.014), mat_steel, segs=8, rot_euler=rot_b(28, 0, 0))
    add_cyl("NozzleSwivel", 0.018, 0.020, 0.045, (0.422, 1.00, -0.04), mat_brass, segs=12)
    add_cyl("HoseBrassUnionNut", 0.025, 0.025, 0.030, (0.422, 0.99, -0.04), mat_brass, segs=6)

    add_cyl("HoseElbowFlange", 0.042, 0.042, 0.028, (0.365, 0.78, -0.10), mat_chrome, segs=14, rot_euler=rot_b(0, 90, 0))
    add_cyl("HoseElbowNeck", 0.024, 0.026, 0.072, (0.398, 0.77, -0.10), mat_chrome, segs=12, rot_euler=rot_b(0, 98, 0))
    add_cyl("HoseElbowNut", 0.029, 0.029, 0.026, (0.432, 0.75, -0.10), mat_brass, segs=6, rot_euler=rot_b(20, 0, 0))
    hose_pts = [
        (0.432, 0.74, -0.10), (0.456, 0.60, -0.11), (0.460, 0.42, -0.09),
        (0.455, 0.27, -0.06), (0.448, 0.22, -0.03), (0.442, 0.30,  0.00),
        (0.436, 0.48,  0.00), (0.430, 0.72, -0.02), (0.422, 0.98, -0.04),
    ]
    add_swept_tube("BraidedFuelHose", hose_pts, 0.021, mat_rubber, segs=14, arc_uv=True)

    add_cyl("ResetCrankBoss", 0.048, 0.054, 0.045, (-0.372, 0.80, 0.0), mat_steel, segs=14, rot_euler=rot_b(0, 90, 0))
    add_bevel_box("ResetCrankArm", (0.022, 0.16, 0.032), (-0.405, 0.74, 0.0), mat_chrome, bevel_w=0.003, segs=1)
    add_cyl("ResetCrankHandle", 0.017, 0.019, 0.09, (-0.452, 0.67, 0.0), mat_rubber, segs=12, rot_euler=rot_b(0, 90, 0))

    for obj in list(col_root.objects):
        if not any(k in obj.name for k in ("MeterDialFace", "HeaderSign", "CrashHoopRail", "BraidedFuelHose", "CrashMidPost")):
            if not obj.data.uv_layers:
                obj.data.uv_layers.new(name="UVMap")
            bm = bmesh.new()
            bm.from_mesh(obj.data)
            uv_lay = bm.loops.layers.uv.verify()
            for f in bm.faces:
                n = f.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for loop in f.loops:
                    co = loop.vert.co
                    if az >= ax and az >= ay:
                        loop[uv_lay].uv = (co.x, co.y)
                    elif ax >= ay and ax >= az:
                        loop[uv_lay].uv = (co.y, co.z)
                    else:
                        loop[uv_lay].uv = (co.x, co.z)
            bm.to_mesh(obj.data)
            bm.free()
        tri = obj.modifiers.new("TriangulateNgons", "TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        with bpy.context.temp_override(object=obj, active_object=obj, selected_objects=[obj]):
            bpy.ops.object.modifier_apply(modifier=tri.name)

    return list(col_root.objects)


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    objs = build_nara27_pump()
    os.makedirs(os.path.dirname(DST_GLB), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(
        filepath=DST_GLB,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    tris = sum(len(o.data.polygons) for o in objs)
    print(f"NARA27_CLI_OK parts={len(objs)} tris={tris}")


if __name__ == "__main__":
    main()
