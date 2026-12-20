---
name: komrad-visual-dream-loop
description: >-
  Meltdown is Propaganda v2 visual target-and-critic iteration loop and 3D/shader
  toolkit wrapper. Orchestrates tools/dream_loop/ (adapted to built-in
  image-generator / Nano Banana + --qa-smoke 4K captures + Komrad Visual Critic
  subagent), tools/procedural_blender_nodes/ (Blender 5.3 Geometry/Shader nodekit),
  tools/godot_skills/ (headless shader compiler & Godot API lookup),
  tools/shader_art_coding/ (25 procedural GLSL math/VFX modules), and
  tools/anyone3d/ (offline local/GLB portrait-to-head Blender pipeline, zero Tripo).
---

# Komrad Visual Dream Loop — Target, Critique & 3D/Shader Pipeline

> **Binding Sector 84 Guardrails:** Every asset, shader, and room overhaul produced through this skill **MUST** still obey `AGENTS.md`: native 4K `>= 60.0 FPS` Forward+, `trimesh=0` Jolt analytical collision proxies, Poly Haven `nor_gl` + `arm` ORM textures (`tools/polyhaven_forge_mcp/`), BasisU `.glb.import` (`=2`), baked `FLOAT_COLOR` `COLOR_0` wear, off-screen QA (`--no-focus --windowed --position 10000,10000`), and mandatory Side-Panel Walkthrough artifacts. External Meshy, Tripo, and fal.ai tools are excluded.

---

## 1. Meltdown Dream-Build-Critique Visual Loop (`tools/dream_loop/`)

Adapted from `tools/dream_loop/` (MIT) to run 100% natively with Antigravity's built-in tools:

1. **Workspace Scratch Folder:** Store working reference targets, critic notes, and intermediate comparisons inside `.dream-loop/<slug>/` (gitignored via `.gitignore`).
2. **Lock `.dream-loop/<slug>/target.png`:**
   - If improving an existing Sector 84 room or station, capture a baseline `-- --qa-smoke` screenshot first and attach it to `image-generator` (Nano Banana) to generate a refined visual target.
   - If building a new landmark or prop from scratch, prompt `image-generator` for a concrete, realistic **in-engine Godot 4.7 Forward+ screenshot** in 1984 Soviet dark chiaroscuro lighting (avoid vague "concept art" phrasing).
   - Consult `tools/dream_loop/references/pro-mode/workflow.md` and `assets-3d.md` for framing, material separation, and critique rigor.
3. **Build & Polish:** Author the hero CAD/architecture in Blender 5.3 (`tools/cad_forge_lib/` + `tools/procedural_blender_nodes/` + `tools/blender_skills/`) and assemble lighting/shaders in Godot 4.7 Forward+.
4. **Render & Capture Live Evidence:**
   - Inspect `render_headless_clay_qc()` (`tools/cad_forge_lib/clay_qc_gate.py`) for silhouette/bevel/collar cleanliness first.
   - Run off-screen Forward+ QA (`--no-focus --windowed --position 10000,10000 --resolution 1920x1080 -- --qa-smoke`) and read the resulting PNGs.
5. **Independent Subagent Visual Critique (`Role: "Komrad Visual Critic"`):**
   - Spawn or reuse a read-only `research` subagent (never the builder context) given paths to `.dream-loop/<slug>/target.png` and the latest `.qa_shots/*.png` captures.
   - Require concrete delta feedback on silhouette breakup, tri-tone lighting contrast, wet floor/puddle speculars, grounded night-shift clutter, and typography readability—then iterate until the critic clears the shot.

---

## 2. Procedural Blender 5.3 Geometry & Shader Nodes (`tools/procedural_blender_nodes/`)

Use `nodekit` and its `39` numerically tested `NK` node groups (`Blend 5.2/5.3` native) whenever hard-surface `bmesh` should be paired with parametric **cables, pipes, fences, draped cords, snow/debris scattering, architectural facades, or procedural Blender bake shaders**:

```powershell
# Search the tested NK node-group library by keyword
py tools/procedural_blender_nodes/scripts/nodes_tools.py search curve fence

# Preview or test a specific group inside headless Blender 5.3
py tools/procedural_blender_nodes/scripts/nodes_tools.py try -- --help

# Run static lint + Blender 5.3 evaluation checks across library groups
py tools/procedural_blender_nodes/scripts/nodes_tools.py check
```

Key references:
- `tools/procedural_blender_nodes/references/library-index.md`
- `tools/procedural_blender_nodes/references/nodekit-guide.md`
- `tools/procedural_blender_nodes/references/blender-api-notes.md`
- `tools/procedural_blender_nodes/references/geometry-nodes-patterns.md`

---

## 3. Godot Shader Compile Gate & Exact API Lookup (`tools/godot_skills/`)

Curated Godot 4.x verification scripts from `EL4CTEO/godot-skills` (`_godotx.py` auto-detects `Godot_v4.7.2-stable_win64_console.exe`; override with `GODOT_EXE` if needed):

```powershell
# Compile-check one .gdshader file or a whole shader folder headlessly (JSON output)
py tools/godot_skills/godot-shaders-vfx/scripts/shader_check.py shared/shaders --project .

# Exact Godot 4.7 class/method/property/setting lookup from your installed binary
py tools/godot_skills/godot-core/scripts/api_lookup.py StandardMaterial3D
py tools/godot_skills/godot-core/scripts/api_lookup.py WorldEnvironment.volumetric_fog_enabled

# Token-lean project/scene text inspection without booting Godot
py tools/godot_skills/godot-core/scripts/project_inspect.py .
```

Key references:
- `tools/godot_skills/godot-shaders-vfx/references/shaders.md` and `vfx.md`
- `tools/godot_skills/godot-3d/references/rendering.md` and `gameplay.md`
- `tools/godot_skills/godot-core/references/cli.md`

---

## 4. Procedural GLSL Math & VFX Cookbook (`tools/shader_art_coding/`)

Contains `25` reusable GLSL modules (`275+` functions: `noise.glsl`, `water.glsl`, `volume.glsl`, `atmosphere.glsl`, `shading.glsl`, `post.glsl`, `pattern.glsl`, `foliage.glsl`, `sdf3d.glsl`, etc.) and `22` visual-quality guides (`water-quality.md`, `frame-budgets.md`, `formula-cookbook.md`, `noise-use-cases.md`, `terrain-production.md`) to translate cleanly into Godot 4.7 `spatial`, `fog`, or `canvas_item` `.gdshader` shaders:

```powershell
# Search procedural GLSL helpers by topic
py tools/shader_art_coding/scripts/glsl_tools.py search water ripple
py tools/shader_art_coding/scripts/glsl_tools.py search fbm rust noise
```

- Always adapt GLSL snippets to Godot's shader syntax (`shader_type spatial;`, Godot matrix/sampler conventions, explicit uniforms) and validate with `shader_check.py` afterward.

---

## 5. Offline Portrait-to-Head Blender Pipeline (`tools/anyone3d/`)

Use strictly in **local (`--local`)** or **existing closed-mouth `.glb`** mode (`tripo.py` and external cloud calls are excluded):

1. Stage an expression sheet job outside the repo (`JOB`) via `py tools/anyone3d/scripts/sheet.py init <JOB> --image <INPUT>` and generate/review the three front expressions (`smile`, `closed`, `open`) before touching Blender.
2. Build editable Blender facial geometry + shape keys (`smile`, `jawOpen`) using `--local` or `inspect --mesh <MODEL.glb>` + `build`.
3. Re-bind textures cleanly to Poly Haven PBR + BasisU (`=2`) and verify analytical proxies before bringing any bust/head prop into Sector 84.
