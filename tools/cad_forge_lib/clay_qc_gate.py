"""Headless Cycles bright-clay 2x2 macro QC contact-sheet renderer for Blender 5.3.

Renders a neutral semi-gloss clay material override with ShaderNodeBevel and raking
3-point studio lighting so silhouette breakup, collars/bezels, and part seating are
clearly exposed before importing an assembly into Sector 84's dark bunker lighting.
"""

import argparse
import json
import math
import os
import sys
import tempfile
import time
from pathlib import Path
from typing import Iterable, List, Optional, Sequence, Tuple

import bpy
import numpy as np
from mathutils import Vector


def _configure_cycles_device(scene: bpy.types.Scene, use_gpu: bool) -> str:
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons.get("cycles")
    if use_gpu and prefs is not None:
        cp = prefs.preferences
        for backend in ("OPTIX", "CUDA"):
            try:
                cp.compute_device_type = backend
                cp.refresh_devices()
                gpu_devs = [d for d in cp.devices if d.type == backend]
                if gpu_devs:
                    for d in cp.devices:
                        d.use = (d.type == backend)
                    scene.cycles.device = "GPU"
                    return backend
            except Exception:
                continue
    scene.cycles.device = "CPU"
    return "CPU"


def _world_bounds(mesh_objects: Sequence[bpy.types.Object]) -> Tuple[Vector, float]:
    pts: List[Vector] = []
    for ob in mesh_objects:
        mw = ob.matrix_world
        for corner in ob.bound_box:
            pts.append(mw @ Vector(corner))
    if not pts:
        return Vector((0.0, 0.0, 0.0)), 1.0

    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    center = (lo + hi) * 0.5
    radius = max(0.05, (hi - lo).length * 0.5)
    return center, radius


def _create_clay_override_material(bevel_radius: float) -> bpy.types.Material:
    mat = bpy.data.materials.new(name="_ClayQCOverrideMat")
    mat.use_backface_culling = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (0.58, 0.60, 0.62, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.0
        bsdf.inputs["Roughness"].default_value = 0.42
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.48
        bev = nt.nodes.new("ShaderNodeBevel")
        bev.inputs["Radius"].default_value = bevel_radius
        bev.samples = 4
        nt.links.new(bev.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def _add_area_light(
    collection: bpy.types.Collection,
    name: str,
    pos: Vector,
    target: Vector,
    energy: float,
    size: float,
    color: Tuple[float, float, float],
) -> bpy.types.Object:
    ldata = bpy.data.lights.new(name=name, type="AREA")
    ldata.energy = energy
    ldata.size = size
    ldata.color = color
    lobj = bpy.data.objects.new(name, ldata)
    collection.objects.link(lobj)
    lobj.location = pos
    lobj.rotation_euler = (target - pos).to_track_quat("-Z", "Y").to_euler("XYZ")
    return lobj


def _aim_camera(cam_obj: bpy.types.Object, center: Vector, radius: float, az_deg: float, el_deg: float, dist_scale: float) -> None:
    az = math.radians(az_deg)
    el = math.radians(el_deg)
    fov = cam_obj.data.angle
    dist = (radius / max(0.25, math.tan(fov * 0.5))) * dist_scale
    offset = Vector((
        math.cos(el) * math.sin(az),
        -math.cos(el) * math.cos(az),
        math.sin(el),
    )) * dist
    cam_obj.location = center + offset
    cam_obj.rotation_euler = (center - cam_obj.location).to_track_quat("-Z", "Y").to_euler("XYZ")
    cam_obj.data.clip_start = max(0.005, dist * 0.02)
    cam_obj.data.clip_end = max(100.0, dist * 10.0)


def render_headless_clay_qc(
    mesh_objects: Optional[Iterable[bpy.types.Object]] = None,
    out_png_path: str = "clay_qc.png",
    res: Tuple[int, int] = (1600, 1200),
    samples: int = 32,
    bevel_radius: float = 0.002,
    use_gpu: bool = True,
) -> dict:
    """Render a 2x2 Cycles raking-light bright-clay contact sheet without mutating caller scene."""
    t0 = time.perf_counter()
    if mesh_objects is None:
        targets = [o for o in bpy.context.scene.objects if o.type == "MESH" and len(o.data.polygons) > 0]
    else:
        targets = [o for o in mesh_objects if o is not None and o.type == "MESH" and len(o.data.polygons) > 0]

    if not targets:
        raise ValueError("render_headless_clay_qc: no non-empty MESH objects supplied")

    bpy.context.view_layer.update()
    center, radius = _world_bounds(targets)
    out_path = Path(out_png_path).resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)

    orig_scene = bpy.context.window.scene if bpy.context.window else bpy.context.scene
    qc_scene = bpy.data.scenes.new("_ClayQCScene")
    if bpy.context.window:
        bpy.context.window.scene = qc_scene

    clay_mat = _create_clay_override_material(bevel_radius)
    world = bpy.data.worlds.new("_ClayQCWorld")
    qc_scene.world = world
    bg = world.node_tree.nodes.get("Background") if world.node_tree else None
    if bg is not None:
        bg.inputs["Color"].default_value = (0.055, 0.060, 0.070, 1.0)
        bg.inputs["Strength"].default_value = 0.85

    created_objs: List[bpy.types.Object] = []
    created_lights: List[bpy.types.Light] = []
    temp_images: List[bpy.types.Image] = []
    cam_data = bpy.data.cameras.new("_ClayQCCam")
    cam_data.lens = 50.0
    cam_obj = bpy.data.objects.new("_ClayQCCam", cam_data)

    try:
        for ob in targets:
            qc_scene.collection.objects.link(ob)

        qc_scene.collection.objects.link(cam_obj)
        created_objs.append(cam_obj)
        qc_scene.camera = cam_obj

        # 3-point raking studio lights scaled to assembly radius
        l_scale = (radius * 2.4) ** 2
        l1 = _add_area_light(
            qc_scene.collection, "_ClayKey",
            center + Vector((-radius * 2.4, -radius * 1.6, radius * 2.0)),
            center, energy=95.0 * l_scale, size=radius * 1.3, color=(1.0, 0.96, 0.90),
        )
        l2 = _add_area_light(
            qc_scene.collection, "_ClayFill",
            center + Vector((radius * 2.5, -radius * 1.8, radius * 0.9)),
            center, energy=32.0 * l_scale, size=radius * 2.2, color=(0.82, 0.90, 1.0),
        )
        l3 = _add_area_light(
            qc_scene.collection, "_ClayRim",
            center + Vector((radius * 0.8, radius * 2.6, radius * 1.8)),
            center, energy=70.0 * l_scale, size=radius * 1.1, color=(0.95, 0.98, 1.0),
        )
        created_objs.extend([l1, l2, l3])
        created_lights.extend([l1.data, l2.data, l3.data])

        device_used = _configure_cycles_device(qc_scene, use_gpu=use_gpu)
        qc_scene.cycles.samples = samples
        qc_scene.cycles.use_denoising = True
        qc_scene.cycles.max_bounces = 4
        qc_scene.cycles.diffuse_bounces = 2
        qc_scene.cycles.glossy_bounces = 2
        qc_scene.view_settings.view_transform = "AgX"
        qc_scene.view_settings.look = "None"
        qc_scene.view_settings.exposure = 0.0

        tile_w = max(160, int(res[0]) // 2)
        tile_h = max(120, int(res[1]) // 2)
        full_w = tile_w * 2
        full_h = tile_h * 2
        qc_scene.render.resolution_x = tile_w
        qc_scene.render.resolution_y = tile_h
        qc_scene.render.resolution_percentage = 100
        qc_scene.render.image_settings.file_format = "PNG"
        qc_scene.render.image_settings.color_mode = "RGBA"

        qc_scene.view_layers[0].material_override = clay_mat

        # 4 views: [top-left hero, top-right rear-3/4, bottom-left macro, bottom-right high oblique]
        views = [
            (-35.0, 24.0, 1.12),
            (145.0, 24.0, 1.15),
            (-22.0, 12.0, 0.68),
            (-45.0, 56.0, 1.16),
        ]
        placements = [
            (tile_h, 0),       # top-left (bottom-up coords)
            (tile_h, tile_w),  # top-right
            (0, 0),            # bottom-left
            (0, tile_w),       # bottom-right
        ]

        canvas = np.zeros((full_h, full_w, 4), dtype=np.float32)
        with tempfile.TemporaryDirectory(prefix="clay_qc_") as tmp_dir:
            for idx, (az, el, dist_scale) in enumerate(views):
                _aim_camera(cam_obj, center, radius, az, el, dist_scale)
                tile_file = os.path.join(tmp_dir, f"view_{idx}.png")
                qc_scene.render.filepath = tile_file
                bpy.ops.render.render(write_still=True, scene=qc_scene.name)

                img = bpy.data.images.load(tile_file)
                temp_images.append(img)
                px = np.empty(tile_w * tile_h * 4, dtype=np.float32)
                img.pixels.foreach_get(px)
                y0, x0 = placements[idx]
                canvas[y0 : y0 + tile_h, x0 : x0 + tile_w, :] = px.reshape((tile_h, tile_w, 4))

        # 2px dark divider crosshair between the 4 tiles
        canvas[tile_h - 1 : tile_h + 1, :, :3] = 0.04
        canvas[:, tile_w - 1 : tile_w + 1, :3] = 0.04
        canvas[:, :, 3] = 1.0

        out_img = bpy.data.images.new("_ClayQCComposite", width=full_w, height=full_h, alpha=True)
        temp_images.append(out_img)
        out_img.colorspace_settings.name = "sRGB"
        out_img.pixels.foreach_set(canvas.ravel())
        out_img.filepath_raw = str(out_path)
        out_img.file_format = "PNG"
        out_img.save()
    finally:
        qc_scene.view_layers[0].material_override = None
        if bpy.context.window and orig_scene is not None:
            bpy.context.window.scene = orig_scene
        for im in temp_images:
            if im.name in bpy.data.images:
                bpy.data.images.remove(im)
        for o in created_objs:
            if o.name in bpy.data.objects:
                bpy.data.objects.remove(o, do_unlink=True)
        for l in created_lights:
            if l.name in bpy.data.lights:
                bpy.data.lights.remove(l)
        if cam_data.name in bpy.data.cameras:
            bpy.data.cameras.remove(cam_data)
        if clay_mat.name in bpy.data.materials:
            bpy.data.materials.remove(clay_mat)
        if world.name in bpy.data.worlds:
            bpy.data.worlds.remove(world)
        if qc_scene.name in bpy.data.scenes:
            bpy.data.scenes.remove(qc_scene)

    elapsed = time.perf_counter() - t0
    return {
        "ok": True,
        "path": str(out_path),
        "device": device_used,
        "res": [full_w, full_h],
        "samples": samples,
        "elapsed_s": round(elapsed, 3),
    }


def _main() -> None:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description="Render headless Cycles bright-clay 2x2 QC sheet")
    parser.add_argument("--out", required=True, help="Output PNG path")
    parser.add_argument("--objects", nargs="*", default=None, help="Target mesh object names")
    parser.add_argument("--samples", type=int, default=32)
    parser.add_argument("--res", nargs=2, type=int, default=[1600, 1200])
    parser.add_argument("--cpu", action="store_true")
    args = parser.parse_args(argv)

    objs = [bpy.data.objects[n] for n in args.objects] if args.objects else None
    result = render_headless_clay_qc(
        mesh_objects=objs,
        out_png_path=args.out,
        res=(args.res[0], args.res[1]),
        samples=args.samples,
        use_gpu=not args.cpu,
    )
    print(json.dumps(result))


if __name__ == "__main__":
    _main()
