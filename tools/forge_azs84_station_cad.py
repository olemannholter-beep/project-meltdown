"""Reproducible Blender 5.3 CLI / MCP generator for 422-part AZS-84 station assembly."""

from __future__ import annotations

import math
import os
import tempfile

import bpy
import bmesh
import numpy as np
from mathutils import Euler, Vector

DST_GLB: str = (
    r"c:\Users\olema\Downloads\MELTDOWN\assets\models\exterior\soviet_azs84_canopy_and_kiosk.glb"
)
FONT_BOLD: str = r"C:\Windows\Fonts\arialbd.ttf"
FONT_MONO: str = r"C:\Windows\Fonts\consolab.ttf"


def g2b(x: float, y: float, z: float) -> Vector:
    return Vector((x, -z, y))


def rot_b(rx_deg: float, ry_deg: float, rz_deg: float) -> Euler:
    return Euler((math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)), "XYZ")


def get_or_make_mat(name: str, color=(0.5, 0.5, 0.5, 1.0), metallic: float = 0.0, roughness: float = 0.5, alpha: float = 1.0, emission=None, em_str: float = 0.0) -> bpy.types.Material:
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
    if emission is not None and em_str > 0.0:
        bsdf.inputs["Emission Color"].default_value = emission
        bsdf.inputs["Emission Strength"].default_value = em_str
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return m


def make_tex_mat(name: str, img: bpy.types.Image, roughness: float = 0.45, metallic: float = 0.05, em_str: float = 0.05) -> bpy.types.Material:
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
    if em_str > 0.0:
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = em_str
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return m


def render_ortho_card(img_name: str, w_px: int, h_px: int, ortho_w: float, ortho_h: float, bg_rgb, draw_fn) -> bpy.types.Image:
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

        def make_em(col):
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

        def add_rect(cx, cy, rw, rh, col, z=0.01):
            bm = bmesh.new()
            bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=0.5)
            for v in bm.verts:
                v.co.x = cx + v.co.x * rw; v.co.y = cy + v.co.y * rh; v.co.z = z
            me = bpy.data.meshes.new("CardRect")
            bm.to_mesh(me); bm.free()
            obj = bpy.data.objects.new("CardRect", me)
            tmp_scene.collection.objects.link(obj)
            obj.data.materials.append(make_em(col))

        def add_text(txt, cx, cy, size, col, mono=False, z=0.03):
            cu = bpy.data.curves.new("CardTxt", "FONT")
            cu.body = txt; cu.font = font_mono if mono else font_bold
            cu.size = size; cu.align_x = "CENTER"; cu.align_y = "CENTER"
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
        noise = rng.normal(0.0, 0.016, size=(h_px, w_px, 1)).astype(np.float32)
        arr[:, :, :3] = np.clip(arr[:, :, :3] + noise, 0.0, 1.0)
        img.pixels.foreach_set(arr.ravel())
        img.filepath_raw = tmp_png
        img.file_format = "PNG"
        img.save(); img.reload()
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


def draw_fascia_sign(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 3.92, 0.92, (0.045, 0.11, 0.10), z=0.008)
    add_rect(0.0, 0.0, 3.80, 0.80, (0.055, 0.135, 0.12), z=0.012)
    add_rect(0.0, 0.36, 3.80, 0.02, (0.76, 0.71, 0.56), z=0.015)
    add_rect(0.0, -0.36, 3.80, 0.02, (0.48, 0.07, 0.05), z=0.015)
    add_text("АЗС №84", 0.0, -0.02, 0.58, (0.86, 0.81, 0.68), mono=False, z=0.03)


def draw_kiosk_sign(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 1.94, 0.44, (0.18, 0.07, 0.05), z=0.008)
    add_rect(0.0, 0.0, 1.84, 0.36, (0.28, 0.09, 0.06), z=0.012)
    add_rect(0.0, 0.15, 1.84, 0.015, (0.76, 0.70, 0.56), z=0.016)
    add_rect(0.0, -0.15, 1.84, 0.015, (0.76, 0.70, 0.56), z=0.016)
    add_text("ОПЕРАТОР", 0.0, 0.0, 0.24, (0.88, 0.83, 0.70), mono=False, z=0.03)


def draw_price_totem(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 0.94, 1.44, (0.07, 0.09, 0.08), z=0.006)
    add_rect(0.0, 0.55, 0.84, 0.22, (0.045, 0.12, 0.11), z=0.012)
    add_text("АЗС №84", 0.0, 0.55, 0.13, (0.88, 0.82, 0.66), mono=False, z=0.03)
    for lbl, prc, ry in [("АИ-76", "0.30", 0.22), ("АИ-93", "0.40", -0.14), ("ДТ", "0.15", -0.50)]:
        add_rect(-0.18, ry, 0.44, 0.26, (0.10, 0.12, 0.11), z=0.012)
        add_rect(0.24, ry, 0.34, 0.26, (0.05, 0.055, 0.05), z=0.012)
        add_text(lbl, -0.18, ry, 0.115, (0.88, 0.83, 0.70), mono=False, z=0.03)
        add_text(prc, 0.24, ry, 0.12, (0.86, 0.66, 0.16), mono=True, z=0.03)


def draw_cistern_sign(add_rect, add_text) -> None:
    add_rect(0.0, 0.0, 1.94, 0.44, (0.42, 0.05, 0.04), z=0.008)
    add_rect(0.0, 0.0, 1.84, 0.36, (0.76, 0.50, 0.08), z=0.012)
    add_text("ОГНЕОПАСНО • РГС-25", 0.0, 0.0, 0.14, (0.06, 0.06, 0.05), mono=False, z=0.03)


def build_station() -> list[bpy.types.Object]:
    img_fascia = render_ortho_card("img_azs84_fascia", 1600, 400, 4.0, 1.0, (0.04, 0.09, 0.08), draw_fascia_sign)
    img_kiosk = render_ortho_card("img_azs84_kiosk", 1024, 256, 2.0, 0.5, (0.20, 0.07, 0.05), draw_kiosk_sign)
    img_totem = render_ortho_card("img_azs84_totem", 512, 768, 1.0, 1.5, (0.06, 0.08, 0.07), draw_price_totem)
    img_cistern = render_ortho_card("img_azs84_cistern", 1024, 256, 2.0, 0.5, (0.42, 0.05, 0.04), draw_cistern_sign)

    mat_teal = get_or_make_mat("teal_enamel", (0.045, 0.12, 0.11, 1.0), metallic=0.18, roughness=0.52)
    mat_cream = get_or_make_mat("cream_enamel", (0.64, 0.59, 0.45, 1.0), metallic=0.10, roughness=0.48)
    mat_red = get_or_make_mat("alarm_red", (0.38, 0.045, 0.032, 1.0), metallic=0.16, roughness=0.48)
    mat_yellow = get_or_make_mat("hazard_yellow", (0.68, 0.44, 0.05, 1.0), metallic=0.20, roughness=0.45)
    mat_striped = get_or_make_mat("hazard_striped", (0.68, 0.44, 0.05, 1.0), metallic=0.22, roughness=0.44)
    mat_steel = get_or_make_mat("forged_steel", (0.11, 0.12, 0.13, 1.0), metallic=0.82, roughness=0.46)
    mat_rusted = get_or_make_mat("rusted_iron", (0.19, 0.11, 0.08, 1.0), metallic=0.45, roughness=0.72)
    mat_cistern = get_or_make_mat("cistern_steel", (0.38, 0.39, 0.38, 1.0), metallic=0.48, roughness=0.62)
    mat_corr = get_or_make_mat("corrugated_cladding", (0.28, 0.30, 0.30, 1.0), metallic=0.52, roughness=0.56)
    mat_precast = get_or_make_mat("precast_concrete", (0.34, 0.35, 0.33, 1.0), metallic=0.0, roughness=0.90)
    mat_conc_dark = get_or_make_mat("concrete_dark", (0.22, 0.23, 0.22, 1.0), metallic=0.0, roughness=0.92)
    mat_brick = get_or_make_mat("brick_ochre", (0.36, 0.16, 0.10, 1.0), metallic=0.0, roughness=0.88)
    mat_chrome = get_or_make_mat("chrome_steel", (0.72, 0.74, 0.77, 1.0), metallic=0.90, roughness=0.24)
    mat_glass = get_or_make_mat("glass_window", (0.55, 0.65, 0.68, 1.0), metallic=0.04, roughness=0.10, alpha=0.26)
    mat_lens = get_or_make_mat("lamp_lens", (0.95, 0.78, 0.48, 1.0), metallic=0.02, roughness=0.18, emission=(1.0, 0.72, 0.35, 1.0), em_str=2.2)

    mat_sign_fascia = make_tex_mat("baked_fascia_sign", img_fascia, roughness=0.48, metallic=0.12, em_str=0.08)
    mat_sign_kiosk = make_tex_mat("baked_kiosk_sign", img_kiosk, roughness=0.50, metallic=0.10, em_str=0.06)
    mat_sign_totem = make_tex_mat("baked_price_totem", img_totem, roughness=0.45, metallic=0.08, em_str=0.16)
    mat_sign_cistern = make_tex_mat("baked_cistern_sign", img_cistern, roughness=0.48, metallic=0.10, em_str=0.04)

    col_root = bpy.data.collections.new("AZS84Station")
    bpy.context.scene.collection.children.link(col_root)

    def link_mesh(name: str, bm: bmesh.types.BMesh, mat: bpy.types.Material, smooth: bool = False) -> bpy.types.Object:
        me = bpy.data.meshes.new(name)
        bm.normal_update(); bm.to_mesh(me); bm.free()
        if smooth:
            for p in me.polygons:
                p.use_smooth = True
        obj = bpy.data.objects.new(name, me)
        col_root.objects.link(obj)
        obj.data.materials.append(mat)
        return obj

    def add_box(name: str, size_xyz, godot_pos, mat, bevel_w: float = 0.010, segs: int = 1, rot_euler=None):
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        sx, sy, sz = size_xyz[0], size_xyz[2], size_xyz[1]
        for v in bm.verts:
            v.co.x *= sx; v.co.y *= sy; v.co.z *= sz
        if bevel_w > 0.0:
            bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel_w, segments=segs, affect="EDGES", clamp_overlap=True)
        if rot_euler:
            bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot_euler.to_matrix())
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(*godot_pos))
        return link_mesh(name, bm, mat, smooth=(segs >= 2))

    def add_cyl(name: str, r1: float, r2: float, depth: float, godot_pos, mat, segs: int = 20, rot_euler=None, bevel_w: float = 0.002):
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r1, radius2=r2, depth=depth)
        if bevel_w > 0.0:
            ce = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-4]
            if ce:
                bmesh.ops.bevel(bm, geom=ce, offset=bevel_w, segments=2, affect="EDGES", clamp_overlap=True)
        if rot_euler:
            bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot_euler.to_matrix())
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(*godot_pos))
        return link_mesh(name, bm, mat, smooth=True)

    def add_swept_tube(name: str, godot_pts, radius: float, mat, segs: int = 12, arc_uv: bool = False):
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
            u = t.cross(up).normalized(); v = t.cross(u).normalized()
            rings.append([bm.verts.new(p + (u * math.cos(2.0 * math.pi * s / segs) + v * math.sin(2.0 * math.pi * s / segs)) * radius) for s in range(segs)])
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]
            for s in range(segs):
                sn = (s + 1) % segs
                f = bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))
                if arc_uv:
                    v0, v1 = arc_len[i] * 2.0, arc_len[i + 1] * 2.0
                    u0, u1 = float(s) / segs, float(s + 1) / segs
                    for loop, uv in zip(f.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                        loop[uv_lay].uv = uv
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        return link_mesh(name, bm, mat, smooth=True)

    def add_strut(name: str, p1_g, p2_g, thickness: float, mat):
        p1 = g2b(*p1_g); p2 = g2b(*p2_g); d = p2 - p1
        rot_q = Vector((0, 0, 1)).rotation_difference(d.normalized())
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co.x *= thickness; v.co.y *= thickness; v.co.z *= d.length
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=min(0.005, thickness * 0.15), segments=1, affect="EDGES", clamp_overlap=True)
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=rot_q.to_matrix())
        bmesh.ops.translate(bm, verts=bm.verts, vec=(p1 + p2) * 0.5)
        return link_mesh(name, bm, mat, smooth=False)

    def add_uv_card(name: str, w: float, h: float, godot_pos, face_dir_z: float, mat):
        bm = bmesh.new(); uv_layer = bm.loops.layers.uv.new("UVMap")
        hw, hh = w * 0.5, h * 0.5; p = g2b(*godot_pos)
        coords = [(-hw, 0, -hh), (hw, 0, -hh), (hw, 0, hh), (-hw, 0, hh)] if face_dir_z > 0 else [(hw, 0, -hh), (-hw, 0, -hh), (-hw, 0, hh), (hw, 0, hh)]
        face = bm.faces.new([bm.verts.new(p + Vector(c)) for c in coords])
        for loop, uv in zip(face.loops, [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]):
            loop[uv_layer].uv = uv
        bmesh.ops.recalc_face_normals(bm, faces=[face])
        return link_mesh(name, bm, mat, smooth=False)

    add_box("FuelIslandDeck", (11.10, 0.15, 1.04), (0.0, 0.075, 0.0), mat_conc_dark, bevel_w=0.015, segs=2)
    for cx_i in range(-5, 6):
        for sz in (-0.56, 0.56):
            add_box(f"IslandCurb_{cx_i}_{int(sz*10)}", (1.02, 0.18, 0.12), (cx_i * 1.05, 0.09, sz), mat_precast, bevel_w=0.014, segs=2)
    for sx in (-5.58, 5.58):
        add_cyl(f"IslandEndCap_{int(sx)}", 0.62, 0.62, 0.18, (sx, 0.09, 0.0), mat_precast, segs=24, bevel_w=0.016)
    add_box("IslandPipeTrenchGrate", (8.20, 0.035, 0.34), (0.0, 0.165, 0.0), mat_steel, bevel_w=0.005, segs=1)
    for gx in (-4.50, 4.50):
        add_box(f"PumpMountingPad_{int(gx*10)}", (1.06, 0.04, 0.74), (gx, 0.17, 0.0), mat_steel, bevel_w=0.006, segs=1)
        add_cyl(f"PumpFuelStubA_{int(gx*10)}", 0.040, 0.040, 0.16, (gx - 0.12, 0.22, 0.0), mat_red, segs=12)
        add_cyl(f"PumpFuelStubB_{int(gx*10)}", 0.030, 0.030, 0.16, (gx + 0.12, 0.22, 0.0), mat_steel, segs=12)

    for sx in (-7.20, 7.20):
        for sz in (-4.20, 4.20):
            tag = f"{int(sx)}_{int(sz)}"
            add_box(f"ColPlinthFoot_{tag}", (0.86, 0.44, 0.86), (sx, 0.22, sz), mat_precast, bevel_w=0.020, segs=2)
            add_box(f"ColPlinthShaft_{tag}", (0.64, 0.92, 0.64), (sx, 0.88, sz), mat_precast, bevel_w=0.018, segs=2)
            add_box(f"ColBasePlate_{tag}", (0.50, 0.04, 0.50), (sx, 1.35, sz), mat_steel, bevel_w=0.006, segs=1)
            for bx in (-0.19, 0.19):
                for bz in (-0.19, 0.19):
                    add_cyl(f"ColBolt_{tag}_{int(bx*100)}_{int(bz*100)}", 0.018, 0.018, 0.032, (sx + bx, 1.38, sz + bz), mat_chrome, segs=6)
            add_box(f"ColWeb_{tag}", (0.04, 3.12, 0.28), (sx, 2.92, sz), mat_steel, bevel_w=0.004, segs=1)
            for fx in (-0.14, 0.14):
                add_box(f"ColFlange_{tag}_{int(fx*100)}", (0.035, 3.12, 0.34), (sx + fx, 2.92, sz), mat_steel, bevel_w=0.004, segs=1)
            add_box(f"ColTopCap_{tag}", (0.58, 0.08, 0.58), (sx, 4.02, sz), mat_steel, bevel_w=0.006, segs=1)
            ox = sx + (0.82 if sx > 0 else -0.82)
            b_pts = [(ox, 0.02, sz - 0.34), (ox, 0.86, sz - 0.32), (ox, 0.91, sz), (ox, 0.86, sz + 0.32), (ox, 0.02, sz + 0.34)]
            add_swept_tube(f"ColBumperU_{tag}", b_pts, 0.054, mat_striped, segs=12, arc_uv=True)
            for bsz in (-0.34, 0.34):
                add_cyl(f"ColBumperFoot_{tag}_{int(bsz*100)}", 0.095, 0.10, 0.035, (ox, 0.018, sz + bsz), mat_steel, segs=12)

    for sx in (-7.20, 7.20):
        add_cyl(f"CanopyDownspout_{int(sx)}", 0.048, 0.048, 3.80, (sx, 2.68, 4.54), mat_rusted, segs=12)
        for sy in (1.55, 2.85, 3.95):
            add_box(f"DownspoutStrap_{int(sx)}_{int(sy*10)}", (0.14, 0.05, 0.16), (sx, sy, 4.46), mat_steel, bevel_w=0.003, segs=1)

    for tz in (-4.20, 0.0, 4.20):
        add_box(f"TrussChordBotZ_{int(tz*10)}", (16.80, 0.10, 0.14), (0.0, 4.02, tz), mat_steel, bevel_w=0.004, segs=1)
        add_box(f"TrussChordTopZ_{int(tz*10)}", (17.80, 0.10, 0.14), (0.0, 4.56, tz), mat_steel, bevel_w=0.004, segs=1)
        n_bays = 12; x0, x1 = -8.40, 8.40; dx = (x1 - x0) / n_bays
        for bi in range(n_bays):
            xa = x0 + bi * dx; xb = xa + dx
            if bi % 2 == 0:
                add_strut(f"TrussDiagZ_{int(tz*10)}_{bi}", (xa, 4.02, tz), (xb, 4.56, tz), 0.055, mat_steel)
            else:
                add_strut(f"TrussDiagZ_{int(tz*10)}_{bi}", (xa, 4.56, tz), (xb, 4.02, tz), 0.055, mat_steel)
            if 0 < bi < n_bays:
                add_strut(f"TrussVertZ_{int(tz*10)}_{bi}", (xa, 4.02, tz), (xa, 4.56, tz), 0.050, mat_steel)

    for tx in (-7.20, 0.0, 7.20):
        add_box(f"TrussChordBotX_{int(tx*10)}", (0.14, 0.10, 9.40), (tx, 4.02, 0.0), mat_steel, bevel_w=0.004, segs=1)
        add_box(f"TrussChordTopX_{int(tx*10)}", (0.14, 0.10, 9.80), (tx, 4.56, 0.0), mat_steel, bevel_w=0.004, segs=1)
        n_zbays = 8; z0, z1 = -4.60, 4.60; dz = (z1 - z0) / n_zbays
        for bi in range(n_zbays):
            za = z0 + bi * dz; zb = za + dz
            if bi % 2 == 0:
                add_strut(f"TrussDiagX_{int(tx*10)}_{bi}", (tx, 4.02, za), (tx, 4.56, zb), 0.052, mat_steel)
            else:
                add_strut(f"TrussDiagX_{int(tx*10)}_{bi}", (tx, 4.56, za), (tx, 4.02, zb), 0.052, mat_steel)

    add_box("CanopySoffitDeck", (18.40, 0.12, 10.40), (0.0, 4.66, 0.0), mat_corr, bevel_w=0.010, segs=1)
    add_box("CanopyRoofTop", (18.60, 0.10, 10.60), (0.0, 5.56, 0.0), mat_corr, bevel_w=0.010, segs=1)
    add_box("CanopyTopCoping", (18.82, 0.09, 10.82), (0.0, 5.62, 0.0), mat_steel, bevel_w=0.008, segs=1)

    for lx in (-5.40, 0.0, 5.40):
        for lz in (-1.95, 1.95):
            tag = f"{int(lx*10)}_{int(lz*10)}"
            add_cyl(f"LampCanHousing_{tag}", 0.28, 0.24, 0.14, (lx, 4.56, lz), mat_steel, segs=18)
            add_cyl(f"LampDomeLens_{tag}", 0.21, 0.17, 0.11, (lx, 4.46, lz), mat_lens, segs=16)
            add_cyl(f"LampCageRing_{tag}", 0.23, 0.23, 0.025, (lx, 4.42, lz), mat_steel, segs=16)

    add_box("FasciaBandTeal", (18.66, 0.34, 10.66), (0.0, 5.41, 0.0), mat_teal, bevel_w=0.005, segs=1)
    add_box("FasciaBandCream", (18.66, 0.34, 10.66), (0.0, 5.07, 0.0), mat_cream, bevel_w=0.005, segs=1)
    add_box("FasciaBandRed", (18.66, 0.32, 10.66), (0.0, 4.74, 0.0), mat_red, bevel_w=0.005, segs=1)

    def build_fascia_ribs(name: str, mat: bpy.types.Material, y_center: float, h_band: float) -> bpy.types.Object:
        bm = bmesh.new()
        for rx in [x * 0.28 for x in range(-32, 33)]:
            for sz in (-5.34, 5.34):
                if abs(rx) < 2.65:
                    continue
                bmesh.ops.create_cube(bm, size=1.0)
                for v in bm.verts[-8:]:
                    v.co.x = rx + v.co.x * 0.075; v.co.y = -sz + v.co.y * 0.045; v.co.z = y_center + v.co.z * h_band
        for rz in [z * 0.28 for z in range(-18, 19)]:
            for sx in (-9.34, 9.34):
                bmesh.ops.create_cube(bm, size=1.0)
                for v in bm.verts[-8:]:
                    v.co.x = sx + v.co.x * 0.045; v.co.y = -rz + v.co.y * 0.075; v.co.z = y_center + v.co.z * h_band
        uv_lay = bm.loops.layers.uv.new("UVMap")
        for f in bm.faces:
            for l in f.loops:
                l[uv_lay].uv = (l.vert.co.x * 0.25, l.vert.co.z * 0.25)
        return link_mesh(name, bm, mat, smooth=False)

    build_fascia_ribs("FasciaRibsTeal", mat_teal, 5.41, 0.33)
    build_fascia_ribs("FasciaRibsCream", mat_cream, 5.07, 0.33)
    build_fascia_ribs("FasciaRibsRed", mat_red, 4.74, 0.31)

    for sz in (-1.0, 1.0):
        fz = sz * 5.36
        add_box(f"FasciaSignBack_{int(sz)}", (5.30, 0.96, 0.06), (0.0, 5.08, fz), mat_steel, bevel_w=0.008, segs=1)
        add_uv_card(f"FasciaSignCard_{int(sz)}", 5.10, 0.88, (0.0, 5.08, fz + sz * 0.032), sz, mat_sign_fascia)
        for bx in (-2.52, 0.0, 2.52):
            for by in (4.66, 5.50):
                add_cyl(f"FasciaSignBolt_{int(sz)}_{int(bx*10)}_{int(by*10)}", 0.022, 0.022, 0.03, (bx, by, fz + sz * 0.035), mat_chrome, segs=6, rot_euler=rot_b(90, 0, 0))

    kz = 11.50
    fz_k = kz - 1.94
    add_box("KioskConcretePlinth", (6.72, 0.24, 4.52), (0.0, 0.12, kz), mat_precast, bevel_w=0.018, segs=2)
    add_box("KioskDoorStep", (1.28, 0.16, 0.60), (1.85, 0.08, kz - 2.38), mat_precast, bevel_w=0.015, segs=2)
    add_box("KioskWallRearS", (6.40, 3.04, 0.32), (0.0, 1.76, kz + 1.94), mat_brick, bevel_w=0.010, segs=1)
    add_box("KioskWallEast", (0.32, 3.04, 4.20), (3.04, 1.76, kz), mat_brick, bevel_w=0.010, segs=1)
    add_box("KioskWallWestBot", (0.32, 0.90, 4.20), (-3.04, 0.69, kz), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskWallWestTop", (0.32, 1.10, 4.20), (-3.04, 2.73, kz), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskWallWestN", (0.32, 1.04, 1.45), (-3.04, 1.66, kz - 1.375), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskWallWestS", (0.32, 1.04, 1.45), (-3.04, 1.66, kz + 1.375), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskWestWinFrame", (0.36, 1.06, 1.32), (-3.04, 1.66, kz), mat_steel, bevel_w=0.006, segs=1)
    add_box("KioskWestWinGlass", (0.04, 0.96, 1.22), (-3.04, 1.66, kz), mat_glass, bevel_w=0.001, segs=1)
    for b_z in (-0.36, 0.0, 0.36):
        add_cyl(f"KioskWestBar_{int(b_z*100)}", 0.013, 0.013, 1.02, (-3.16, 1.66, kz + b_z), mat_steel, segs=8)

    add_box("KioskFrontUnderWin", (4.62, 0.86, 0.32), (-0.89, 0.67, fz_k), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskFrontLintel", (6.40, 0.98, 0.32), (0.0, 2.79, fz_k), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskFrontPierL", (1.42, 1.22, 0.32), (-2.49, 1.71, fz_k), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskFrontPierMid", (0.96, 1.22, 0.32), (0.94, 1.71, fz_k), mat_brick, bevel_w=0.008, segs=1)
    add_box("KioskFrontPierR", (0.88, 2.08, 0.32), (2.76, 1.28, fz_k), mat_brick, bevel_w=0.008, segs=1)

    add_box("KioskWinFrameTop", (2.30, 0.08, 0.36), (-0.65, 2.26, fz_k), mat_steel, bevel_w=0.004, segs=1)
    add_box("KioskWinPassShelf", (2.38, 0.07, 0.58), (-0.65, 1.11, fz_k - 0.14), mat_chrome, bevel_w=0.006, segs=1)
    add_box("KioskWinGlass", (2.18, 1.08, 0.03), (-0.65, 1.68, fz_k + 0.04), mat_glass, bevel_w=0.001, segs=1)
    add_box("KioskInteriorGlowLamp", (1.85, 0.16, 0.12), (-0.65, 2.15, fz_k + 0.35), mat_lens, bevel_w=0.002, segs=1)
    add_box("KioskInteriorDesk", (2.80, 0.86, 0.72), (-0.65, 0.68, fz_k + 0.52), mat_conc_dark, bevel_w=0.005, segs=1)
    for bx in (-1.45, -1.05, -0.65, -0.25, 0.15):
        add_cyl(f"KioskCashierBar_{int(bx*100)}", 0.013, 0.013, 1.12, (bx, 1.68, fz_k - 0.15), mat_steel, segs=8)
    add_box("KioskCashierCrossBar", (2.18, 0.026, 0.026), (-0.65, 1.72, fz_k - 0.15), mat_steel, bevel_w=0.002, segs=1)

    add_box("KioskAwningRoof", (2.56, 0.07, 0.88), (-0.65, 2.40, fz_k - 0.56), mat_corr, bevel_w=0.008, segs=1, rot_euler=rot_b(14, 0, 0))
    add_box("KioskAwningFascia", (2.58, 0.08, 0.04), (-0.65, 2.29, fz_k - 0.99), mat_steel, bevel_w=0.004, segs=1)
    for ax in (-1.75, 0.45):
        add_strut(f"KioskAwningBracket_{int(ax*100)}", (ax, 2.18, fz_k - 0.16), (ax, 2.29, fz_k - 0.88), 0.04, mat_steel)
    add_box("KioskSignBack", (2.05, 0.42, 0.06), (-0.65, 2.90, fz_k - 0.18), mat_steel, bevel_w=0.005, segs=1)
    add_uv_card("KioskOperatorSign", 1.94, 0.36, (-0.65, 2.90, fz_k - 0.214), -1.0, mat_sign_kiosk)

    add_box("KioskDoorFrameL", (0.08, 2.08, 0.36), (1.44, 1.28, fz_k), mat_steel, bevel_w=0.004, segs=1)
    add_box("KioskDoorFrameR", (0.08, 2.08, 0.36), (2.28, 1.28, fz_k), mat_steel, bevel_w=0.004, segs=1)
    add_box("KioskDoorFrameTop", (0.92, 0.08, 0.36), (1.86, 2.30, fz_k), mat_steel, bevel_w=0.004, segs=1)
    add_box("KioskDoorLeaf", (0.78, 2.02, 0.06), (1.86, 1.26, fz_k - 0.02), mat_teal, bevel_w=0.005, segs=1)
    add_box("KioskDoorHandle", (0.14, 0.03, 0.05), (1.56, 1.20, fz_k - 0.07), mat_chrome, bevel_w=0.003, segs=1)
    add_cyl("KioskDoorLampBase", 0.11, 0.11, 0.08, (1.86, 2.66, fz_k - 0.18), mat_steel, segs=14, rot_euler=rot_b(90, 0, 0))
    add_cyl("KioskDoorLampLens", 0.08, 0.07, 0.08, (1.86, 2.66, fz_k - 0.23), mat_lens, segs=12, rot_euler=rot_b(90, 0, 0))

    add_box("KioskRoofDeck", (6.52, 0.16, 4.30), (0.0, 3.30, kz), mat_conc_dark, bevel_w=0.008, segs=1)
    add_box("KioskParapetWall", (6.64, 0.24, 4.44), (0.0, 3.40, kz), mat_brick, bevel_w=0.010, segs=1)
    add_box("KioskParapetCoping", (6.76, 0.08, 4.56), (0.0, 3.55, kz), mat_steel, bevel_w=0.006, segs=1)
    add_box("KioskChimneyShaft", (0.76, 0.96, 0.76), (-0.30, 3.92, kz + 0.70), mat_brick, bevel_w=0.010, segs=1)
    add_box("KioskChimneyCrown", (0.86, 0.12, 0.86), (-0.30, 4.40, kz + 0.70), mat_precast, bevel_w=0.008, segs=1)
    add_box("KioskChimneyHood", (0.84, 0.06, 0.84), (-0.30, 4.66, kz + 0.70), mat_rusted, bevel_w=0.005, segs=1)
    for cx in (-0.32, 0.32):
        for cz in (-0.32, 0.32):
            add_cyl(f"ChimneyHoodPost_{int(cx*10)}_{int(cz*10)}", 0.018, 0.018, 0.24, (-0.30 + cx, 4.54, kz + 0.70 + cz), mat_steel, segs=6)

    add_box("KioskBreakerBox", (0.24, 0.56, 0.42), (-3.28, 1.48, kz - 0.95), mat_rusted, bevel_w=0.006, segs=1)
    add_cyl("KioskConduitVert", 0.022, 0.022, 1.48, (-3.22, 2.48, kz - 0.95), mat_rusted, segs=10)
    add_cyl("KioskConduitHoriz", 0.022, 0.022, 1.25, (-3.22, 1.76, kz - 1.45), mat_rusted, segs=10, rot_euler=rot_b(90, 0, 0))

    tx_t, tz_t = 4.65, 9.60
    add_box("TotemConcreteFooting", (1.28, 0.22, 0.52), (tx_t, 0.11, tz_t), mat_precast, bevel_w=0.016, segs=2)
    for lx in (-0.42, 0.42):
        add_box(f"TotemSteelLeg_{int(lx*100)}", (0.09, 2.86, 0.14), (tx_t + lx, 1.62, tz_t), mat_steel, bevel_w=0.005, segs=1)
    add_box("TotemSignCabinet", (1.06, 1.54, 0.18), (tx_t, 2.34, tz_t), mat_steel, bevel_w=0.008, segs=1)
    for sz in (-1.0, 1.0):
        add_uv_card(f"TotemPriceCard_{int(sz)}", 0.94, 1.42, (tx_t, 2.34, tz_t + sz * 0.094), sz, mat_sign_totem)

    add_box("CisternContainmentPad", (7.60, 0.16, 7.60), (16.00, 0.08, 10.50), mat_precast, bevel_w=0.018, segs=2)

    def add_saddle_pier(name: str, px: float, pz: float, mat: bpy.types.Material):
        bm = bmesh.new()
        z_pts = [-1.18 + i * (2.36 / 14.0) for i in range(15)]
        top_pts = []
        for zv in z_pts:
            dz = min(abs(zv), 1.18)
            arc_y = 1.94 - math.sqrt(max(0.05, 1.245 * 1.245 - dz * dz))
            top_pts.append((zv, min(1.52, arc_y)))
        bot_v = [bm.verts.new((-0.27, -zv, 0.16)) for zv in z_pts]
        top_v = [bm.verts.new((-0.27, -zv, ty)) for zv, ty in top_pts]
        for i in range(len(z_pts) - 1):
            bm.faces.new((bot_v[i], bot_v[i + 1], top_v[i + 1], top_v[i]))
        res = bmesh.ops.extrude_face_region(bm, geom=list(bm.faces))
        for v in [e for e in res["geom"] if isinstance(e, bmesh.types.BMVert)]:
            v.co.x = 0.27
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=0.014, segments=1, affect="EDGES", clamp_overlap=True)
        bmesh.ops.translate(bm, verts=bm.verts, vec=g2b(px, 0.0, pz))
        uv_lay = bm.loops.layers.uv.new("UVMap")
        for f in bm.faces:
            for l in f.loops:
                l[uv_lay].uv = (l.vert.co.y * 0.4, l.vert.co.z * 0.4)
        return link_mesh(name, bm, mat, smooth=False)

    for ti, tz in enumerate([8.60, 12.40]):
        tx = 16.00
        for sx in (-1.75, 1.75):
            add_saddle_pier(f"CisternSaddle_{ti}_{int(sx*10)}", tx + sx, tz, mat_precast)
        add_cyl(f"CisternShell_{ti}", 1.24, 1.24, 5.10, (tx, 1.94, tz), mat_cistern, segs=32, rot_euler=rot_b(0, 90, 0), bevel_w=0.008)
        for ex in (-2.55, 2.55):
            bm_d = bmesh.new()
            bmesh.ops.create_uvsphere(bm_d, u_segments=32, v_segments=16, radius=1.24)
            for v in bm_d.verts:
                v.co.x *= 0.36
            bmesh.ops.translate(bm_d, verts=bm_d.verts, vec=g2b(tx + ex, 1.94, tz))
            link_mesh(f"CisternDishHead_{ti}_{int(ex*10)}", bm_d, mat_cistern, smooth=True)
        for rx in (-2.05, -0.70, 0.70, 2.05):
            add_cyl(f"CisternRing_{ti}_{int(rx*10)}", 1.26, 1.26, 0.075, (tx + rx, 1.94, tz), mat_steel, segs=32, rot_euler=rot_b(0, 90, 0))
        add_cyl(f"CisternHazStripe_{ti}", 1.252, 1.252, 0.36, (tx, 1.94, tz), mat_red, segs=32, rot_euler=rot_b(0, 90, 0))
        add_cyl(f"CisternManwayNeck_{ti}", 0.36, 0.36, 0.24, (tx - 0.65, 3.22, tz), mat_steel, segs=20)
        add_cyl(f"CisternManwayLid_{ti}", 0.42, 0.42, 0.05, (tx - 0.65, 3.36, tz), mat_steel, segs=20)
        for bi in range(10):
            ang = 2.0 * math.pi * bi / 10.0
            add_cyl(f"ManwayBolt_{ti}_{bi}", 0.015, 0.015, 0.03, (tx - 0.65 + math.cos(ang) * 0.37, 3.39, tz + math.sin(ang) * 0.37), mat_chrome, segs=6)
        add_cyl(f"CisternBreather_{ti}", 0.055, 0.055, 0.85, (tx + 1.05, 3.55, tz), mat_steel, segs=12)
        add_cyl(f"CisternBreatherCap_{ti}", 0.11, 0.03, 0.10, (tx + 1.05, 4.00, tz), mat_steel, segs=12)
        if ti == 0:
            add_box("CisternWarnBack", (1.66, 0.40, 0.05), (tx, 1.94, tz - 1.27), mat_steel, bevel_w=0.004, segs=1)
            add_uv_card("CisternWarnCard", 1.56, 0.34, (tx, 1.94, tz - 1.298), -1.0, mat_sign_cistern)

    cw_y = 3.28
    for cx in (14.40, 17.60):
        add_box(f"CatwalkStringer_{int(cx*10)}", (0.09, 0.11, 4.70), (cx, cw_y, 10.50), mat_steel, bevel_w=0.004, segs=1)
    for si in range(16):
        add_box(f"CatwalkSlat_{si}", (3.22, 0.035, 0.14), (16.00, cw_y + 0.05, 8.22 + si * 0.304), mat_steel, bevel_w=0.003, segs=1)

    for idx, (px, pz) in enumerate([
        (14.40, 8.20), (14.40, 9.10), (14.40, 10.05), (14.40, 10.95), (14.40, 11.90), (14.40, 12.80),
        (17.60, 8.20), (17.60, 9.75), (17.60, 11.25), (17.60, 12.80),
        (15.45, 8.20), (16.55, 8.20), (15.45, 12.80), (16.55, 12.80),
    ]):
        add_cyl(f"CatwalkPost_{idx}", 0.022, 0.022, 1.02, (px, cw_y + 0.51, pz), mat_steel, segs=10)
    for ry in (cw_y + 0.54, cw_y + 1.00):
        add_swept_tube(f"CatwalkRailLoop_{int(ry*100)}", [
            (14.40, ry, 10.05), (14.40, ry, 8.20), (17.60, ry, 8.20), (17.60, ry, 12.80), (14.40, ry, 12.80), (14.40, ry, 10.95)
        ], 0.022, mat_steel, segs=10)

    for lz in (10.24, 10.76):
        add_cyl(f"LadderSide_{int(lz*100)}", 0.022, 0.022, 4.30, (14.22, 2.25, lz), mat_steel, segs=10)
    for ri in range(11):
        add_cyl(f"LadderRung_{ri}", 0.014, 0.014, 0.52, (14.22, 0.36 + ri * 0.34, 10.50), mat_steel, segs=8, rot_euler=rot_b(90, 0, 0))
    for hi, hy in enumerate((2.15, 2.85, 3.55, 4.25)):
        add_swept_tube(f"LadderCageHoop_{hi}", [
            (14.12 - math.cos(-math.pi * 0.5 + math.pi * (k / 8.0)) * 0.38, hy, 10.50 + math.sin(-math.pi * 0.5 + math.pi * (k / 8.0)) * 0.36)
            for k in range(9)
        ], 0.015, mat_steel, segs=8)
    for ang_deg in (-65.0, 0.0, 65.0):
        rad = math.radians(ang_deg)
        add_cyl(f"LadderCageVert_{int(ang_deg)}", 0.014, 0.014, 2.15, (14.12 - math.cos(rad) * 0.38, 3.20, 10.50 + math.sin(rad) * 0.36), mat_steel, segs=8)

    add_swept_tube("ManifoldPipeYellow0", [
        (15.35, 3.36, 8.60), (15.35, 3.66, 8.60), (13.38, 3.66, 8.60),
        (13.38, 0.44, 8.60), (12.60, 0.44, 8.60), (12.60, 0.44, 7.15), (12.60, 0.16, 7.15),
    ], 0.068, mat_yellow, segs=12)
    add_swept_tube("ManifoldPipeYellow1", [
        (15.35, 3.36, 12.40), (15.35, 3.66, 12.40), (13.38, 3.66, 12.40),
        (13.38, 0.44, 12.40), (12.60, 0.44, 12.40), (12.60, 0.44, 8.60),
    ], 0.065, mat_yellow, segs=12)
    add_swept_tube("ManifoldPipeRed0", [
        (13.02, 1.94, 8.60), (12.62, 1.94, 8.60), (12.62, 0.62, 8.60),
        (12.62, 0.62, 12.40), (12.62, 1.94, 12.40), (13.02, 1.94, 12.40),
    ], 0.068, mat_red, segs=12)
    for idx, (fx, fy, fz, r_rot) in enumerate([
        (13.01, 1.94, 8.60, rot_b(0, 90, 0)), (13.01, 1.94, 12.40, rot_b(0, 90, 0)),
        (12.60, 0.18, 7.15, rot_b(0, 0, 0)), (13.38, 2.20, 8.60, rot_b(0, 0, 0)), (13.38, 2.20, 12.40, rot_b(0, 0, 0)),
    ]):
        add_cyl(f"PipeFlange_{idx}", 0.115, 0.115, 0.045, (fx, fy, fz), mat_steel, segs=12, rot_euler=r_rot)
    for vi, vz in enumerate((8.60, 12.40)):
        add_cyl(f"ManifoldValveStem_{vi}", 0.022, 0.022, 0.14, (12.62, 1.25, vz), mat_steel, segs=8, rot_euler=rot_b(0, 90, 0))
        add_cyl(f"ManifoldValveWheel_{vi}", 0.14, 0.14, 0.032, (12.54, 1.25, vz), mat_red, segs=14, rot_euler=rot_b(0, 90, 0))

    for obj in list(col_root.objects):
        if not any(k in obj.name for k in ("FasciaSignCard", "KioskOperatorSign", "TotemPriceCard", "CisternWarnCard", "ColBumperU", "FasciaRibs", "CisternSaddle")):
            if not obj.data.uv_layers:
                obj.data.uv_layers.new(name="UVMap")
            bm = bmesh.new(); bm.from_mesh(obj.data)
            uv_lay = bm.loops.layers.uv.verify()
            for f in bm.faces:
                n = f.normal; ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for l in f.loops:
                    co = l.vert.co
                    l[uv_lay].uv = (co.x * 0.4, co.y * 0.4) if az >= ax and az >= ay else ((co.y * 0.4, co.z * 0.4) if ax >= ay else (co.x * 0.4, co.z * 0.4))
            bm.to_mesh(obj.data); bm.free()
        tri = obj.modifiers.new("TriangulateNgons", "TRIANGULATE")
        tri.min_vertices = 5; tri.keep_custom_normals = True
        with bpy.context.temp_override(object=obj, active_object=obj, selected_objects=[obj]):
            bpy.ops.object.modifier_apply(modifier=tri.name)

    return list(col_root.objects)


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    objs = build_station()
    os.makedirs(os.path.dirname(DST_GLB), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(
        filepath=DST_GLB, export_format="GLB", use_selection=True,
        export_yup=True, export_apply=True, export_texcoords=True,
        export_normals=True, export_tangents=True, export_materials="EXPORT", export_image_format="AUTO",
    )
    tris = sum(len(o.data.polygons) for o in objs)
    print(f"AZS84_CLI_OK parts={len(objs)} tris={tris}")


if __name__ == "__main__":
    main()
