"""Blender 5.3 CLI pipeline to optimize, ground, orient, and export Meshy Easter Egg GLBs."""

from __future__ import annotations

import math
import os
import sys
import tempfile
from typing import Any

import bpy
from mathutils import Euler, Vector

SOLDIER_SRC: str = (
    r"C:\Users\olema\Downloads\Ny mappe\Meshy_AI_Low_Poly_Officer_Female_20261213_image-to-3d-texture.glb"
)
DOG_SRC: str = (
    r"C:\Users\olema\Downloads\Ny mappe\Meshy_AI_Low_Poly_Military_Dog_20261213_image-to-3d-texture.glb"
)

SOLDIER_DST: str = (
    r"c:\Users\olema\Downloads\MELTDOWN\assets\models\exterior\soviet_female_soldier_easter_egg.glb"
)
DOG_DST: str = (
    r"c:\Users\olema\Downloads\MELTDOWN\assets\models\exterior\nova_scotia_toller_easter_egg.glb"
)

ARTIFACT_DIR: str = (
    r"C:\Users\olema\.gemini\antigravity\brain\b9a17652-d657-4fd2-a78c-e8790cbf304f"
)

SOLDIER_TARGET_HEIGHT: float = 1.73
DOG_TARGET_HEIGHT: float = 0.70

SOLDIER_TARGET_TRIS: int = 45000
DOG_TARGET_TRIS: int = 40000

SOLDIER_ROT_Z_DEG: float = 0.0
DOG_ROT_Z_DEG: float = 0.0

MAX_TEX_DIM: int = 2048


def _clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def _join_imported_meshes(asset_name: str) -> bpy.types.Object:
    mesh_objs: list[bpy.types.Object] = [
        obj for obj in bpy.context.scene.objects if obj.type == "MESH"
    ]
    if not mesh_objs:
        raise RuntimeError(f"No mesh objects found after importing {asset_name}")

    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.parent is not None:
            world_mat = obj.matrix_world.copy()
            obj.parent = None
            obj.matrix_world = world_mat

    for obj in mesh_objs:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_objs[0]

    if len(mesh_objs) > 1:
        bpy.ops.object.join()

    hero: bpy.types.Object = bpy.context.view_layer.objects.active
    hero.name = asset_name
    hero.data.name = f"{asset_name}Mesh"

    # Remove leftover non-mesh empties/armatures if any
    for obj in list(bpy.context.scene.objects):
        if obj != hero:
            bpy.data.objects.remove(obj, do_unlink=True)

    bpy.ops.object.select_all(action="DESELECT")
    hero.select_set(True)
    bpy.context.view_layer.objects.active = hero
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return hero


def _world_bounds(obj: bpy.types.Object) -> tuple[Vector, Vector]:
    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    mesh = eval_obj.to_mesh()
    try:
        mat = obj.matrix_world
        min_v = Vector((1e9, 1e9, 1e9))
        max_v = Vector((-1e9, -1e9, -1e9))
        for v in mesh.vertices:
            wv = mat @ v.co
            min_v.x = min(min_v.x, wv.x)
            min_v.y = min(min_v.y, wv.y)
            min_v.z = min(min_v.z, wv.z)
            max_v.x = max(max_v.x, wv.x)
            max_v.y = max(max_v.y, wv.y)
            max_v.z = max(max_v.z, wv.z)
        return min_v, max_v
    finally:
        eval_obj.to_mesh_clear()


def _orient_scale_and_ground(
    obj: bpy.types.Object, target_height: float, rot_z_deg: float
) -> tuple[Vector, Vector]:
    if abs(rot_z_deg) > 1e-4:
        obj.rotation_euler = Euler((0.0, 0.0, math.radians(rot_z_deg)), "XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)

    min_v, max_v = _world_bounds(obj)
    cur_h: float = max_v.z - min_v.z
    if cur_h <= 1e-5:
        raise RuntimeError(f"Degenerate object height: {cur_h}")

    scale_factor: float = target_height / cur_h
    obj.scale = (scale_factor, scale_factor, scale_factor)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    min_v, max_v = _world_bounds(obj)
    cx: float = 0.5 * (min_v.x + max_v.x)
    cy: float = 0.5 * (min_v.y + max_v.y)
    obj.location = (-cx, -cy, -min_v.z)
    bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)

    return _world_bounds(obj)


def _triangle_count(mesh: bpy.types.Mesh) -> int:
    tris: int = 0
    for poly in mesh.polygons:
        n: int = len(poly.vertices)
        if n >= 3:
            tris += n - 2
    return tris


def _decimate_and_triangulate(obj: bpy.types.Object, target_tris: int) -> int:
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    cur_tris: int = _triangle_count(obj.data)
    if cur_tris > target_tris:
        dec = obj.modifiers.new(name="MeshyDecimate", type="DECIMATE")
        dec.decimate_type = "COLLAPSE"
        dec.ratio = max(0.005, min(1.0, float(target_tris) / float(cur_tris)))
        dec.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=dec.name)

    tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri.min_vertices = 5
    tri.keep_custom_normals = True
    bpy.ops.object.modifier_apply(modifier=tri.name)

    return _triangle_count(obj.data)


def _optimize_materials_and_textures(asset_name: str) -> None:
    for mat in bpy.data.materials:
        mat.use_backface_culling = True

    for idx, img in enumerate(bpy.data.images):
        if img.source not in ("FILE", "GENERATED") and img.packed_file is None:
            continue
        w, h = img.size[0], img.size[1]
        if w <= 0 or h <= 0:
            continue
        orig_cs: str = img.colorspace_settings.name
        print(
            f"[{asset_name}] image='{img.name}' size={w}x{h} ch={img.channels} cs={orig_cs} packed={img.packed_file is not None}"
        )
        if w > MAX_TEX_DIM or h > MAX_TEX_DIM:
            # Save scaled pixels cleanly to a temporary PNG, then reload & pack so Blender replaces the 4K packed buffer
            _ = img.pixels[0]
            if w >= h:
                new_w = MAX_TEX_DIM
                new_h = max(1, int(round(h * (float(MAX_TEX_DIM) / float(w)))))
            else:
                new_h = MAX_TEX_DIM
                new_w = max(1, int(round(w * (float(MAX_TEX_DIM) / float(h)))))
            img.scale(new_w, new_h)
            tmp_png: str = os.path.join(
                tempfile.gettempdir(), f"meshy_{asset_name}_{idx}.png"
            )
            img.filepath_raw = tmp_png
            img.file_format = "PNG"
            img.save()
            if img.packed_file is not None:
                img.unpack(method="REMOVE")
            img.filepath = tmp_png
            img.reload()
            img.colorspace_settings.name = orig_cs
            img.pack()
            try:
                os.remove(tmp_png)
            except OSError:
                pass
            print(
                f"[{asset_name}]   -> resized to {img.size[0]}x{img.size[1]} cs={img.colorspace_settings.name}"
            )


def _setup_cycles_device(scene: bpy.types.Scene) -> None:
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        for dev_type in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
            try:
                prefs.compute_device_type = dev_type
                prefs.get_devices()
                gpus = [d for d in prefs.devices if d.type != "CPU"]
                if gpus:
                    for d in prefs.devices:
                        d.use = True
                    scene.cycles.device = "GPU"
                    return
            except Exception:
                continue
    except Exception:
        pass
    scene.cycles.device = "CPU"


def _point_at(obj: bpy.types.Object, target: Vector) -> None:
    direction: Vector = target - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def _render_preview(
    hero: bpy.types.Object, min_v: Vector, max_v: Vector, out_png: str
) -> None:
    scene = bpy.context.scene
    _setup_cycles_device(scene)
    scene.render.resolution_x = 960
    scene.render.resolution_y = 720
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "AgX"

    world = bpy.data.worlds.new("PreviewWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.18, 0.20, 0.23, 1.0)
        bg.inputs[1].default_value = 0.9

    temp_objs: list[bpy.types.Object] = []

    bpy.ops.mesh.primitive_plane_add(size=8.0, location=(0.0, 0.0, -0.001))
    floor = bpy.context.active_object
    floor.name = "TempPreviewFloor"
    floor_mat = bpy.data.materials.new("TempFloorMat")
    floor_mat.use_nodes = True
    bsdf = floor_mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (0.35, 0.34, 0.32, 1.0)
        bsdf.inputs["Roughness"].default_value = 0.85
    floor.data.materials.append(floor_mat)
    temp_objs.append(floor)

    h: float = max_v.z - min_v.z
    span: float = max(max_v.x - min_v.x, max_v.y - min_v.y, h)
    dist: float = span * 1.45

    def add_light(name: str, ltype: str, loc: tuple[float, float, float], energy: float, size: float = 1.5) -> None:
        ldata = bpy.data.lights.new(name=name, type=ltype)
        ldata.energy = energy
        if ltype == "AREA":
            ldata.size = size
        lobj = bpy.data.objects.new(name, ldata)
        scene.collection.objects.link(lobj)
        lobj.location = loc
        _point_at(lobj, Vector((0.0, 0.0, h * 0.48)))
        temp_objs.append(lobj)

    # -Y camera sees the Godot +Z front of the model
    add_light("TempKeyLight", "AREA", (dist * 0.9, -dist * 1.1, h * 1.4), 180.0, 2.5)
    add_light("TempFillLight", "AREA", (-dist * 1.1, -dist * 0.7, h * 0.9), 75.0, 3.0)
    add_light("TempRimLight", "AREA", (0.0, dist * 1.2, h * 1.5), 140.0, 2.0)

    cam_data = bpy.data.cameras.new("TempPreviewCam")
    cam_data.lens = 50.0
    cam_obj = bpy.data.objects.new("TempPreviewCam", cam_data)
    scene.collection.objects.link(cam_obj)
    cam_obj.location = (dist * 0.42, -dist * 1.25, h * 0.56)
    _point_at(cam_obj, Vector((0.0, 0.0, h * 0.48)))
    scene.camera = cam_obj
    temp_objs.append(cam_obj)

    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)

    for tobj in temp_objs:
        bpy.data.objects.remove(tobj, do_unlink=True)
    bpy.data.materials.remove(floor_mat)
    bpy.data.worlds.remove(world)


def _process_asset(
    asset_name: str,
    src_path: str,
    dst_path: str,
    preview_png: str,
    target_height: float,
    target_tris: int,
    rot_z_deg: float,
) -> None:
    print(f"\n=== Processing {asset_name} ===")
    _clear_scene()
    bpy.ops.import_scene.gltf(filepath=src_path)

    hero = _join_imported_meshes(asset_name)
    raw_tris = _triangle_count(hero.data)
    print(f"[{asset_name}] joined raw_tris={raw_tris}")

    min_v, max_v = _orient_scale_and_ground(hero, target_height, rot_z_deg)
    final_tris = _decimate_and_triangulate(hero, target_tris)
    min_v, max_v = _world_bounds(hero)

    _optimize_materials_and_textures(asset_name)
    _render_preview(hero, min_v, max_v, preview_png)

    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    hero.select_set(True)
    bpy.context.view_layer.objects.active = hero
    bpy.ops.export_scene.gltf(
        filepath=dst_path,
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

    size_mb = os.path.getsize(dst_path) / (1024.0 * 1024.0)
    print(
        f"[{asset_name}] DONE tris={final_tris} "
        f"blender_bounds=({min_v.x:.4f}..{max_v.x:.4f}, {min_v.y:.4f}..{max_v.y:.4f}, {min_v.z:.4f}..{max_v.z:.4f}) "
        f"size_mb={size_mb:.2f} out='{dst_path}'"
    )


def main() -> None:
    _process_asset(
        asset_name="SovietFemaleOfficer",
        src_path=SOLDIER_SRC,
        dst_path=SOLDIER_DST,
        preview_png=os.path.join(ARTIFACT_DIR, "meshy_preview_officer.png"),
        target_height=SOLDIER_TARGET_HEIGHT,
        target_tris=SOLDIER_TARGET_TRIS,
        rot_z_deg=SOLDIER_ROT_Z_DEG,
    )
    _process_asset(
        asset_name="SovietMilitaryDog",
        src_path=DOG_SRC,
        dst_path=DOG_DST,
        preview_png=os.path.join(ARTIFACT_DIR, "meshy_preview_dog.png"),
        target_height=DOG_TARGET_HEIGHT,
        target_tris=DOG_TARGET_TRIS,
        rot_z_deg=DOG_ROT_Z_DEG,
    )
    print("MESHY_EASTER_EGG_EXPORT_OK")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"MESHY_IMPORT_ERROR: {exc}", file=sys.stderr)
        raise
