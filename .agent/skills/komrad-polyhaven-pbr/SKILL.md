---
name: komrad-polyhaven-pbr
description: >-
  Governs CC0 PBR material ingestion via the meltdown-polyhaven MCP server
  (tools/polyhaven_forge_mcp/server.py). Use when searching Poly Haven textures, inspecting map
  formats, fetching 1k/2k StandardMaterial3D presets with OpenGL nor_gl normals and BasisU
  compression, or layering Sector 84 hex tints and grime ShaderMaterials.
---

# Komrad PolyHaven Material Officer — CC0 PBR & Sector 84 Shader Layering

> **Binding Rule:** Never ship flat, untextured `StandardMaterial3D` plastic or bare greyboxes. Every bunker wall, floor slab, console chassis, and industrial fixture MUST combine CC0 Poly Haven PBR micro-detail (`nor_gl` + `arm` ORM) with Sector 84 surface wear and tinting.

---

## 1. `meltdown-polyhaven` MCP Workflow (`tools/polyhaven_forge_mcp/server.py`)

Zero API keys are required (`User-Agent: MeltdownV2-Sector84-Forge/1.0 (Godot4.7; KomradOleg)` is sent automatically). Always follow this 3-step pipeline:

1. **Search CC0 Materials:**
   - Call `search_polyhaven_textures(query="painted metal", categories="metal,concrete,plaster,plastics")`.
   - Returns top 25 matching CC0 slugs, tags, max resolutions, and download counts.
2. **Inspect Available Maps:**
   - Call `inspect_polyhaven_asset(asset_id="<slug>", resolution="2k")`.
   - Verifies whether `Diffuse` (or `col_1`), `nor_gl`, `Rough`, `arm`, `Metal`, and `AO` are available in PNG/JPG at `1k` or `2k`.
3. **Fetch & Generate Godot 4.7 Material:**
   - Call `fetch_godot_pbr_material(asset_id="<slug>", resolution="2k", tint_hex="#23332b", uv1_triplanar=False)`.
   - Downloads maps into `res://assets/materials/polyhaven/{asset_id}/`, writes BasisU `.png.import` sidecars (`compress/mode=4`, `detect_3d/compress_to=2`, `mipmaps/generate=true`), and generates a ready-to-use `StandardMaterial3D` at:
     `res://assets/materials/polyhaven/{asset_id}/{asset_id}.tres`

---

## 2. Strict Normal Map, ORM & VRAM Laws

1. **STRICTLY OpenGL Normals (`nor_gl` ONLY):**
   - Godot 4.7 Forward+ uses **OpenGL tangent-space normals (`+Y` up)**.
   - **NEVER** download, wire, or reference DirectX normal maps (`nor_dx`). `tools/polyhaven_forge_mcp/server.py` explicitly rejects `nor_dx`.
   - In `.png.import` sidecars, `nor_gl` maps MUST set `compress/normal_map=1` while color/ORM/roughness maps set `compress/normal_map=2`.
2. **VRAM Cap (`1k` / `2k` Max):**
   - Never fetch `4k`, `8k`, or `16k` maps. Use `1k` for small desk props, conduits, and dial housings; use `2k` only for bunker architecture or hero console chassis.
3. **Poly Haven `arm` ORM Channel Mapping:**
   - Poly Haven packs `AO` into Red (`0`), `Roughness` into Green (`1`), and `Metallic` into Blue (`2`):
     - `ao_texture_channel = 0` (`ao_enabled = true`)
     - `roughness_texture_channel = 1` (`roughness = 1.0`)
     - `metallic_texture_channel = 2` (`metallic = 1.0`)

---

## 3. Triplanar vs. UV-Mapped Surface Rules

| Surface Type | `uv1_triplanar` | Reasoning |
| :--- | :--- | :--- |
| **Bunker concrete walls, floor slabs, ceiling ribs, blast pilasters** | `true` (`uv1_world_triplanar = true`) | Prevents UV stretching across large modular architectural spans (`concrete`, `plaster`). |
| **Blender CAD consoles, Bakelite levers, CRT housings, Pravda printer, props** | `false` | Preserves authored bevel UVs, brushed grain direction, and crisp seam alignment (`metal`, `plastics`). |

---

## 3B. Mandatory Room-Overhaul Ingestion & Chiaroscuro Readability

Every room, facade, or terrain overhaul MUST source real CC0 PBR texture sets (`1k` props / `2k` architecture, `nor_gl` + `arm` ORM) through `tools/polyhaven_forge_mcp/server.py` (never fall back to procedural-only noise for stone, tile, plaster, concrete, or wood):

- **Large Wall / Dado Calibration:** Always keep `use_triplanar = true` and `use_world_triplanar = true` on dado panels and monolithic concrete (`brushed_concrete_04`, `concrete_wall_008`, `painted_concrete_02`, `interior_tiles`) with readable Soviet sage/enamel tints (avoid overly dark tints or missing triplanar UVs that crush walls to near `#030504` under low ambient).
- **Matte Acoustic & Trim Discipline:** Keep large acoustic wall panels matte (`roughness ~0.65–0.85`, `metallic <= 0.35`) so cool architectural fill lights never create harsh grazing specular bands.

---

## 4. Sector 84 Palette Tints & Grime / Edge-Wear `ShaderMaterial`

Pass official Sector 84 hex codes to `tint_hex` when fetching painted metal, plastic, or concrete bases:
- **Bakelite Black:** `#141414`
- **Soviet Panel Green:** `#23332b` (secondary enamel `#364940`)
- **Industrial Hazard Yellow:** `#ffb000`
- **Crimson Alarm / Stamp Red:** `#ff2a2a`
- **Aged Tractor Paper / Gauge Dials:** `#e6dec3`

For hero consoles and bunker surfaces that need oil stains, floor-contact grime, and chipped enamel edge contrast on top of Poly Haven CC0 maps, wrap the fetched `StandardMaterial3D` textures in a custom `ShaderMaterial`:

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 sector_tint : source_color = vec4(0.137, 0.200, 0.169, 1.0); // #23332b
uniform vec4 grime_color : source_color = vec4(0.055, 0.055, 0.050, 1.0);
uniform float uv_scale = 2.0;
uniform float grime_strength : hint_range(0.0, 1.0) = 0.45;
uniform float roughness_bias : hint_range(-0.3, 0.3) = 0.06;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic;

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 base_col = texture(albedo_tex, uv).rgb * sector_tint.rgb;
	vec3 arm = texture(arm_tex, uv).rgb; // R=AO, G=Roughness, B=Metallic

	// Upward dust + low-floor oil grime accumulation
	float floor_grime = smoothstep(0.45, 0.0, world_pos.y);
	float top_dust = clamp(world_nrm.y, 0.0, 1.0) * 0.25;
	float dirt_mask = clamp((floor_grime + top_dust) * grime_strength, 0.0, 0.85);

	ALBEDO = mix(base_col, grime_color.rgb, dirt_mask);
	NORMAL_MAP = texture(normal_tex, uv).rgb;
	AO = arm.r * (1.0 - dirt_mask * 0.35);
	ROUGHNESS = clamp(arm.g + roughness_bias + dirt_mask * 0.25, 0.08, 0.98);
	METALLIC = arm.b * (1.0 - dirt_mask * 0.7);
}
```
