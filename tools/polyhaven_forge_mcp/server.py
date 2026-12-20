from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

import requests

try:
    from fastmcp import FastMCP
except ImportError:
    class FastMCP:  # type: ignore[no-redef]
        def __init__(self, _name: str) -> None:
            pass

        def tool(self) -> Any:
            def _dec(fn: Any) -> Any:
                return fn
            return _dec

        def run(self) -> None:
            raise RuntimeError("fastmcp is required to run the MCP server")


REPO_ROOT: Path = Path(__file__).resolve().parents[2]
MATERIALS_ROOT: Path = REPO_ROOT / "assets" / "materials" / "polyhaven"
POLYHAVEN_API_BASE: str = "https://api.polyhaven.com"
USER_AGENT: str = "MeltdownV2-Sector84-Forge/1.0 (Godot4.7; KomradOleg)"
DEFAULT_HEADERS: dict[str, str] = {"User-Agent": USER_AGENT}
ALLOWED_RESOLUTIONS: tuple[str, ...] = ("1k", "2k")

_ASSET_ID_RE: re.Pattern[str] = re.compile(r"^[a-zA-Z0-9_-]+$")
_HEX_COLOR_RE: re.Pattern[str] = re.compile(r"^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")

mcp: FastMCP = FastMCP("meltdown-polyhaven")


def _sanitize_asset_id(asset_id: str) -> str:
    cleaned: str = asset_id.strip()
    if not cleaned or not _ASSET_ID_RE.match(cleaned):
        raise ValueError(f"Invalid Poly Haven asset_id: '{asset_id}'")
    return cleaned


def _normalize_resolution(resolution: str) -> str:
    res: str = resolution.strip().lower()
    if res not in ALLOWED_RESOLUTIONS:
        raise ValueError(
            f"Invalid resolution '{resolution}'. Allowed resolutions (VRAM-capped): {', '.join(ALLOWED_RESOLUTIONS)}"
        )
    return res


def _parse_hex_color(tint_hex: str) -> tuple[float, float, float, float]:
    match = _HEX_COLOR_RE.match(tint_hex.strip())
    if not match:
        raise ValueError(f"Invalid hex color '{tint_hex}'. Expected #RRGGBB or #RRGGBBAA.")
    hex_str: str = match.group(1)
    r: float = int(hex_str[0:2], 16) / 255.0
    g: float = int(hex_str[2:4], 16) / 255.0
    b: float = int(hex_str[4:6], 16) / 255.0
    a: float = int(hex_str[6:8], 16) / 255.0 if len(hex_str) == 8 else 1.0
    return (round(r, 6), round(g, 6), round(b, 6), round(a, 6))


def _get_json(url: str, params: dict[str, str] | None = None) -> dict[str, Any]:
    resp: requests.Response = requests.get(
        url,
        params=params,
        headers=DEFAULT_HEADERS,
        timeout=30,
    )
    resp.raise_for_status()
    payload: Any = resp.json()
    if not isinstance(payload, dict):
        raise RuntimeError(f"Unexpected non-object JSON payload from {url}")
    return payload


def _download_file(url: str, dst: Path) -> int:
    dst.parent.mkdir(parents=True, exist_ok=True)
    with requests.get(url, headers=DEFAULT_HEADERS, stream=True, timeout=60) as resp:
        resp.raise_for_status()
        total_bytes: int = 0
        with dst.open("wb") as fh:
            for chunk in resp.iter_content(chunk_size=65536):
                if chunk:
                    fh.write(chunk)
                    total_bytes += len(chunk)
    return total_bytes


def _res_path(file_path: Path) -> str:
    rel: Path = file_path.resolve().relative_to(REPO_ROOT.resolve())
    return "res://" + rel.as_posix()


def _select_map_entry(
    files_payload: dict[str, Any],
    candidate_keys: tuple[str, ...],
    resolution: str,
) -> tuple[str, str, dict[str, Any]] | None:
    for map_key in candidate_keys:
        map_block: Any = files_payload.get(map_key)
        if not isinstance(map_block, dict):
            continue
        res_block: Any = map_block.get(resolution)
        if not isinstance(res_block, dict):
            continue
        for fmt in ("png", "jpg"):
            fmt_entry: Any = res_block.get(fmt)
            if isinstance(fmt_entry, dict) and fmt_entry.get("url"):
                return (map_key, fmt, fmt_entry)
    return None


def _write_texture_import_sidecar(tex_path: Path, is_normal: bool) -> Path:
    import_path: Path = Path(f"{tex_path}.import")
    res_src: str = _res_path(tex_path)
    normal_mode: int = 1 if is_normal else 2
    content: str = "\n".join([
        "[remap]",
        "",
        'importer="texture"',
        'type="CompressedTexture2D"',
        "",
        "[deps]",
        "",
        f'source_file="{res_src}"',
        "",
        "[params]",
        "",
        "compress/mode=4",
        "compress/high_quality=false",
        "compress/lossy_quality=0.7",
        "compress/uastc_level=0",
        "compress/rdo_quality_loss=0.0",
        "compress/hdr_compression=1",
        f"compress/normal_map={normal_mode}",
        "compress/channel_pack=0",
        "mipmaps/generate=true",
        "mipmaps/limit=-1",
        "detect_3d/compress_to=2",
        "",
    ])
    import_path.write_text(content, encoding="utf-8")
    return import_path


def _write_standard_material_tres(
    mat_path: Path,
    asset_id: str,
    tint_rgba: tuple[float, float, float, float],
    uv1_triplanar: bool,
    downloaded_maps: dict[str, Path],
) -> Path:
    ext_entries: list[tuple[str, str]] = []
    ext_ids: dict[str, str] = {}

    ordered_slots: tuple[tuple[str, str], ...] = (
        ("diffuse", "tex_diffuse"),
        ("nor_gl", "tex_nor_gl"),
        ("arm", "tex_arm"),
    ) if "arm" in downloaded_maps else (
        ("diffuse", "tex_diffuse"),
        ("nor_gl", "tex_nor_gl"),
        ("rough", "tex_rough"),
        ("metal", "tex_metal"),
        ("ao", "tex_ao"),
    )
    for slot_key, ext_id in ordered_slots:
        tex_path: Path | None = downloaded_maps.get(slot_key)
        if tex_path is not None:
            ext_ids[slot_key] = ext_id
            ext_entries.append((ext_id, _res_path(tex_path)))

    load_steps: int = len(ext_entries) + 1
    lines: list[str] = [
        f'[gd_resource type="StandardMaterial3D" load_steps={load_steps} format=3]',
        "",
    ]
    for ext_id, tex_res in ext_entries:
        lines.append(f'[ext_resource type="Texture2D" path="{tex_res}" id="{ext_id}"]')

    if ext_entries:
        lines.append("")

    r, g, b, a = tint_rgba
    lines.append("[resource]")
    lines.append(f'resource_name = "{asset_id}"')
    lines.append(f"albedo_color = Color({r}, {g}, {b}, {a})")

    if "diffuse" in ext_ids:
        lines.append(f'albedo_texture = ExtResource("{ext_ids["diffuse"]}")')

    if "arm" in ext_ids:
        arm_id: str = ext_ids["arm"]
        lines.append("metallic = 1.0")
        lines.append(f'metallic_texture = ExtResource("{arm_id}")')
        lines.append("metallic_texture_channel = 2")
        lines.append("roughness = 1.0")
        lines.append(f'roughness_texture = ExtResource("{arm_id}")')
        lines.append("roughness_texture_channel = 1")
        lines.append("ao_enabled = true")
        lines.append(f'ao_texture = ExtResource("{arm_id}")')
        lines.append("ao_texture_channel = 0")
    else:
        if "metal" in ext_ids:
            lines.append("metallic = 1.0")
            lines.append(f'metallic_texture = ExtResource("{ext_ids["metal"]}")')
            lines.append("metallic_texture_channel = 0")
        if "rough" in ext_ids:
            lines.append("roughness = 1.0")
            lines.append(f'roughness_texture = ExtResource("{ext_ids["rough"]}")')
            lines.append("roughness_texture_channel = 0")
        if "ao" in ext_ids:
            lines.append("ao_enabled = true")
            lines.append(f'ao_texture = ExtResource("{ext_ids["ao"]}")')
            lines.append("ao_texture_channel = 0")

    if "nor_gl" in ext_ids:
        lines.append("normal_enabled = true")
        lines.append(f'normal_texture = ExtResource("{ext_ids["nor_gl"]}")')

    if uv1_triplanar:
        lines.append("uv1_triplanar = true")
        lines.append("uv1_world_triplanar = true")

    lines.append("")
    mat_path.write_text("\n".join(lines), encoding="utf-8")
    return mat_path


@mcp.tool()
def search_polyhaven_textures(
    query: str = "",
    categories: str = "metal,concrete,plaster,plastics",
) -> dict[str, Any]:
    """Search CC0 PBR textures on Poly Haven filtered by categories and optional query terms."""
    assets_data: dict[str, Any] = _get_json(
        f"{POLYHAVEN_API_BASE}/assets",
        params={"t": "textures"},
    )
    wanted_cats: list[str] = [c.strip().lower() for c in categories.split(",") if c.strip()]
    query_terms: list[str] = [t.strip().lower() for t in query.split() if t.strip()]

    matches: list[tuple[int, int, dict[str, Any]]] = []
    for asset_id, meta in assets_data.items():
        if not isinstance(meta, dict):
            continue
        asset_cats: list[str] = [str(c).lower() for c in (meta.get("categories") or [])]
        asset_tags: list[str] = [str(t).lower() for t in (meta.get("tags") or [])]
        cat_path: str = str(meta.get("category", "")).lower()

        if wanted_cats:
            cat_hit: bool = any(
                wc in asset_cats or wc in asset_tags or wc in cat_path
                for wc in wanted_cats
            )
            if not cat_hit:
                continue

        name: str = str(meta.get("name", ""))
        desc: str = str(meta.get("description", ""))
        haystack: str = " ".join([
            asset_id.lower(),
            name.lower(),
            cat_path,
            " ".join(asset_cats),
            " ".join(asset_tags),
            desc.lower(),
        ])

        score: int = 0
        if query_terms:
            if not all(term in haystack for term in query_terms):
                continue
            for term in query_terms:
                if term in asset_id.lower():
                    score += 5
                if term in name.lower():
                    score += 4
                if any(term in tag for tag in asset_tags):
                    score += 2
                if term in cat_path:
                    score += 2
                score += 1

        downloads: int = int(meta.get("download_count", 0) or 0)
        matches.append((
            score,
            downloads,
            {
                "asset_id": asset_id,
                "name": name,
                "categories": meta.get("categories") or [],
                "tags": meta.get("tags") or [],
                "max_resolution": meta.get("max_resolution") or [],
                "download_count": downloads,
                "thumbnail_url": str(meta.get("thumbnail_url", "")),
            },
        ))

    matches.sort(key=lambda row: (row[0], row[1]), reverse=True)
    top_results: list[dict[str, Any]] = [row[2] for row in matches[:25]]
    return {
        "query": query,
        "categories": wanted_cats,
        "total_matches": len(matches),
        "results": top_results,
    }


@mcp.tool()
def inspect_polyhaven_asset(asset_id: str, resolution: str = "2k") -> dict[str, Any]:
    """Inspect available CC0 PBR map types (Diffuse, nor_gl, Rough, Metal, arm, AO) for an asset at 1k or 2k."""
    clean_id: str = _sanitize_asset_id(asset_id)
    res: str = _normalize_resolution(resolution)
    files_payload: dict[str, Any] = _get_json(f"{POLYHAVEN_API_BASE}/files/{clean_id}")

    map_names: tuple[str, ...] = ("Diffuse", "col_1", "nor_gl", "Rough", "Metal", "arm", "AO", "Displacement")
    available_maps: dict[str, dict[str, Any]] = {}
    for map_name in map_names:
        block: Any = files_payload.get(map_name)
        if not isinstance(block, dict):
            continue
        res_block: Any = block.get(res)
        if not isinstance(res_block, dict):
            continue
        formats: dict[str, dict[str, Any]] = {}
        for fmt in ("png", "jpg"):
            entry: Any = res_block.get(fmt)
            if isinstance(entry, dict) and entry.get("url"):
                formats[fmt] = {
                    "size_bytes": int(entry.get("size", 0) or 0),
                    "md5": str(entry.get("md5", "")),
                }
        if formats:
            available_maps[map_name] = formats

    return {
        "asset_id": clean_id,
        "resolution": res,
        "nor_dx_ignored": "nor_dx" in files_payload,
        "available_maps": available_maps,
    }


@mcp.tool()
def fetch_godot_pbr_material(
    asset_id: str,
    resolution: str = "2k",
    tint_hex: str = "#ffffff",
    uv1_triplanar: bool = False,
) -> dict[str, Any]:
    """Download CC0 Poly Haven PBR maps (Diffuse, nor_gl, Rough, arm/Metal/AO) and generate a Godot 4.7 StandardMaterial3D."""
    clean_id: str = _sanitize_asset_id(asset_id)
    res: str = _normalize_resolution(resolution)
    tint_rgba: tuple[float, float, float, float] = _parse_hex_color(tint_hex)

    files_payload: dict[str, Any] = _get_json(f"{POLYHAVEN_API_BASE}/files/{clean_id}")
    out_dir: Path = MATERIALS_ROOT / clean_id
    out_dir.mkdir(parents=True, exist_ok=True)

    downloaded_maps: dict[str, Path] = {}
    downloaded_report: list[dict[str, Any]] = []
    import_sidecars: list[str] = []

    def _fetch_slot(slot_key: str, candidates: tuple[str, ...], suffix: str, is_normal: bool) -> None:
        selected = _select_map_entry(files_payload, candidates, res)
        if selected is None:
            return
        map_key, fmt, entry = selected
        if map_key.lower() == "nor_dx":
            raise RuntimeError("DirectX normal map (nor_dx) is strictly forbidden; only nor_gl is permitted.")
        url: str = str(entry["url"])
        dst: Path = out_dir / f"{clean_id}_{suffix}_{res}.{fmt}"
        n_bytes: int = _download_file(url, dst)
        sidecar: Path = _write_texture_import_sidecar(dst, is_normal=is_normal)
        downloaded_maps[slot_key] = dst
        import_sidecars.append(_res_path(sidecar))
        downloaded_report.append({
            "slot": slot_key,
            "polyhaven_map": map_key,
            "format": fmt,
            "bytes": n_bytes,
            "res_path": _res_path(dst),
        })

    _fetch_slot("diffuse", ("Diffuse", "col_1", "albedo", "diff"), "diff", False)
    _fetch_slot("nor_gl", ("nor_gl",), "nor_gl", True)
    _fetch_slot("arm", ("arm",), "arm", False)
    if "arm" not in downloaded_maps:
        _fetch_slot("rough", ("Rough", "rough"), "rough", False)
        _fetch_slot("metal", ("Metal", "metal"), "metal", False)
        _fetch_slot("ao", ("AO", "ao"), "ao", False)

    if not downloaded_maps:
        raise RuntimeError(f"No usable PBR maps found for '{clean_id}' at resolution '{res}'.")

    mat_path: Path = out_dir / f"{clean_id}.tres"
    _write_standard_material_tres(
        mat_path=mat_path,
        asset_id=clean_id,
        tint_rgba=tint_rgba,
        uv1_triplanar=uv1_triplanar,
        downloaded_maps=downloaded_maps,
    )

    return {
        "asset_id": clean_id,
        "resolution": res,
        "tint_hex": tint_hex,
        "uv1_triplanar": uv1_triplanar,
        "used_arm_orm": "arm" in downloaded_maps,
        "nor_gl_present": "nor_gl" in downloaded_maps,
        "material_res_path": _res_path(mat_path),
        "downloaded_files": downloaded_report,
        "import_sidecars": import_sidecars,
    }


def _run_cli() -> None:
    parser: argparse.ArgumentParser = argparse.ArgumentParser(description="Meltdown Sector 84 Poly Haven Forge CLI")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_search = sub.add_parser("search")
    p_search.add_argument("--query", default="")
    p_search.add_argument("--categories", default="metal,concrete,plaster,plastics")

    p_inspect = sub.add_parser("inspect")
    p_inspect.add_argument("--asset-id", required=True)
    p_inspect.add_argument("--resolution", default="2k")

    p_fetch = sub.add_parser("fetch")
    p_fetch.add_argument("--asset-id", required=True)
    p_fetch.add_argument("--resolution", default="2k")
    p_fetch.add_argument("--tint-hex", default="#ffffff")
    p_fetch.add_argument("--triplanar", action="store_true")

    ns = parser.parse_args()
    if ns.cmd == "search":
        result: dict[str, Any] = search_polyhaven_textures(ns.query, ns.categories)
    elif ns.cmd == "inspect":
        result = inspect_polyhaven_asset(ns.asset_id, ns.resolution)
    else:
        result = fetch_godot_pbr_material(ns.asset_id, ns.resolution, ns.tint_hex, ns.triplanar)
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] in ("search", "inspect", "fetch"):
        _run_cli()
    else:
        mcp.run()
