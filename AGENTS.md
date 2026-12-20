# AGENTS.md — Meltdown is Propaganda v2 (Godot 4.7 Forward+ // Sector 84)

## 1. Universe, CAD Benchmark & 1-Asset-Per-Turn Circuit Breaker

- **Title:** **Meltdown is Propaganda** (*A Soviet Night Shift Simulator*) — Godot 4.7 v2.
  - **Title Searchability Rule:** In code, metadata, and external listings, always write the game title in standard Latin characters (**Meltdown is Propaganda**), while 3D signage and metal plates use the Soviet display typeface **`Kremlin`**.
- **Setting:** Alternative 1984 Soviet Union ("Cassette Futurism" / Atompunk). You are the lone night-shift operator inside the 3D bunker of **"People's Automated Nuclear Plant No. 4 (Sector 84)"**, operating an RBMK-1000 control room under constant political surveillance and CIA sabotage threats.
- **Genre:** 100% Physical First-Person 3D Control Room Thriller / Resource Juggling / Document Inspection (*Papers, Please* meets *Chernobyl*, with tactile *Buckshot Roulette* / *Inscryption* 3D micro-pixel aesthetics).
- **80–140+ Part RBMK-84 CAD Benchmark & Anti-Primitive-Soup Law:** Every hero assembly, control console, printer, CRT chassis, bulkhead, and desk prop **MUST** achieve 80–140+ part industrial CAD density (crisp bevels, `WeightedNormal`, recessed seams, `MultiMeshInstance3D` hex-bolt rings, bolted pipe flanges, cooling fins, braided conduits, and riveted stamped metal plaques) **WITHOUT padding part counts via raw intersecting primitive boxes/cylinders**:
  - **No Raw 90° Intersections (Mandatory Collar / Bezel / Weld Law):** Never poke a cylinder, lever shaft (`spaker`), pipe, cable, or gauge barrel directly through a flat plate. Every penetration MUST seat inside a physical transition part: a bolted flange collar, recessed 2-step stamped bezel lip (`2–4 mm` inset), accordion rubber dust boot, threaded brass/steel gland nut, or filleted weld collar.
  - **Compound-Curved Housings & Lathe Profiles (Zero Beveled-Box Shortcut on Ergonomics):** Stamped sheet-metal cowls, CRT hoods, molded Bakelite grips, sculpted keycaps (with spherical finger-dish indentations), and cast-iron yokes MUST use **Subdivision Surface + weighted edge creases** or **multi-station Bezier profile lofting**—never single beveled cubes. Turned handles (rubber stamps, rotary pots, brass lens barrels, fuse caps) MUST use continuous `48–64` segment revolved Bezier profiles (`bmesh.ops.spin`) with machined grooves/knurls.
  - **Soft / Cloth / Organic Routing Rule:** Soft, cloth, and organic assets (worn cloth `KGB-84` manual spine/pages, rubber bellows, draped rags, jackets, humans, animals) MUST use headless Blender Cloth/Subsurf deformation or external Image-to-3D / Meshy base meshes -> quad-remesh/decimate -> Poly Haven CC0 PBR re-bind (stripping baked AI lighting)—never stacked geometric primitives.
  - **Shared GOST Hardware Library (`tools/cad_forge_lib/gost_hardware.py`):** Reuse standardized Soviet M6–M24 hex bolts + washers, captive slotted instrument screws, Bakelite toggles, rubber dust boots, cable glands, and riveted `Kremlin` plaques from `tools/cad_forge_lib/gost_hardware.py` instead of improvising ad-hoc fasteners in every `forge_*.py` script.
  - Use machined `32–48` radial segments on cylindrical/domed shells, pressure vessels, drums, and valves with `WeightedNormal` shading.
  - **Mandatory Assembly `COLOR.rgb` Wear Bake (`tools/cad_forge_lib/vertex_wear_baker.py`):** Before `.glb` export (after applying modifiers and `TriangulateNgons`), bake assembly-wide linear `FLOAT_COLOR` corner attributes (`COLOR_0` -> `COLOR.rgb` in Godot `.gdshader`, avoiding sRGB gamma-warp): `COLOR.r` = signed convex dihedral edge mask (drives `#68251a` red-oxide primer & bare steel chipping along real physical edges), `COLOR.g` = multi-part BVH raycast contact & crevice AO (grounds bolts, plaques, and bezels with contact shadow/grease), and `COLOR.b` = concave seam & downward-lip drip seed. Add inset support loops (`5–10 mm`) on large flat panels (or use `bake_maps.py`) so vertex wear stays crisp, and enable opt-in `vertex_wear_strength > 0.0` (`0.0` default) on shared Godot shaders.
  - **Mandatory Headless Cycles Bright-Clay Macro Gate (`tools/cad_forge_lib/clay_qc_gate.py`):** Before running Godot `--qa-smoke`, render a headless Cycles raking-light studio clay contact sheet (`blender -b ... --python-exit-code 1`, zero desktop popups) to `<appDataDir>/brain/<conversation-id>/<asset>_clay_qc.png` and visually inspect silhouette breakup, fillets, and flush part seating so dark bunker chiaroscuro never hides blocky topology.
  - Blender CLI exports **MUST** pass `--python-exit-code 1`, run a `TriangulateNgons` modifier (`min_vertices=5`, `keep_custom_normals=True`) before applying modifiers, merge static batches cleanly, and pass automated verification with `missing_uv=0`, `missing_tan=0`, and `doubleSided=0`.
  - Cut real physical recessed cavities for drainage trenches, floor inspection pits, and recessed panels—never drop flat fake plates atop solid floors or walls.
- **1-Asset-Per-Turn Circuit Breaker (`res://CAD_BUILD_QUEUE.md`):** Build at most **one** hero CAD assembly or major station module per turn from `res://CAD_BUILD_QUEUE.md`. Pass the Headless Cycles Bright-Clay Macro Gate first, verify it in live Forward+ QA (`-- --qa-smoke`), inspect every screenshot in the Side-Panel Walkthrough, and mark it `[x]` before starting the next item.

---

## 2. Core Gameplay Pillars ("SHIFT" Theme)

1. **3D `[SHIFT]` Bakelite Zero-Sum Power Clutch (`modules/reactor/`):**
   - Holding physical `SHIFT` engages the mechanical clutch lever (`shift_clutch_engaged = true` in `GameState`), rotating the 3D Bakelite clutch into its slot with sparks and clanks so the operator can redistribute reactor output across three rails: **COOLING** (`cooling_mw`), **DEFENSE** (`defense_mw`), and **FACILITY** (`facility_mw`).
   - Normal operation is strictly zero-sum (`100 MW` safe limit). Overclocking total output into the **Redline (`101–180 MW`)** causes grid instability, facility blackouts, and rising `core_temp` toward meltdown (`1200 °C`).
   - `FACILITY` MW directly drives the warm tungsten `SpotLight3D` over Komrad Oleg's desk (flickering at low MW; dead at `0 MW`, leaving only the UV lens and CRT glow). Redline or critical `core_temp` activates the spinning `#ff2a2a` ceiling klaxon.

2. **K.O.M.R.A.D.-84 Low-Res `SubViewport` Phosphor CRT (`modules/terminal/`):**
   - Rendered onto a curved 3D CRT monitor mesh from a low-resolution `SubViewport` (`TEXTURE_FILTER_NEAREST` for crisp 1984 micro-pixel phosphor scanlines).
   - Programmed with rigid ideological constraints to deny that Soviet reactors can ever fail (*"Meltdown is Propaganda"*), gaslighting the operator during emergencies and attempting to disable cooling unless overridden via physical 3D terminal controls and cyber-defense protocols.

3. **3D Pravda Tractor-Feed Printer & KGB Document Inspectorate (`modules/inspector/`):**
   - A physical 3D **Pravda-84** dot-matrix printer continuously feeds perforated tractor-feed directives (`#e6dec3`) onto Komrad Oleg's desk.
   - The operator cross-references incoming directives against the **3D KGB Security Manual '84** using a **3D UV Magnifying Glass** to spot forged CIA sabotage orders (forged stamps, wrong ink colors, missing UV watermarks, invalid ministry headers, bad auth codes) before physically stamping each directive **`[APPROVED]`** or **`[SHREDDED]`**.

---

## 3. Strict Engine, Visual & Physics Rules

- **Engine & Renderer:** **Godot 4.7** with **Forward+** (`renderer/rendering_method="forward_plus"`) and **Jolt Physics 3D** (`3d/physics_engine="Jolt Physics"`).
- **Display & Input Standard:**
  - `project.godot` is locked to **`3840x2160` (4K)**, Exclusive Fullscreen (`window/size/mode=3`), Stretch Mode `canvas_items`, Aspect `expand`. Never overwrite `project.godot` window settings for tests.
  - Always keep `F11` bound to fullscreen/windowed toggle and `ESC` bound to releasing the mouse (`Input.MOUSE_MODE_VISIBLE`).
- **100% Static GDScript Typing:**
  - `gdscript/warnings/untyped_declaration=2` is enforced project-wide. Every variable, constant, parameter, and return value MUST have an explicit type (`var x: float = 0.0`, `Array[Node3D]`, `-> void`). Zero untyped declarations or silent warnings.
- **ZERO 2D `Control` / `CanvasLayer` Gameplay Panels:**
  - Never build gameplay UI using 2D `Control` overlays or `CanvasLayer` HUDs. Every gauge, needle, switch, rotary valve, hinged AZ-5 cover, Bakelite lever, CRT screen, paper sheet, manual page, UV lens, and rubber stamp **MUST** be a real 3D mesh in the world interacted with via 3D raycasting (`PhysicsRayQueryParameters3D`).
- **Mandatory Pointer-Dragged 3D Levers (`spaker`) & Smooth Tweens:**
  - All 3D levers (`spaker`), pump throws, and MW routing levers **MUST** be physically dragged up or down with the pointer—**never** triggered by a single click.
  - Doors, hinged covers, switches, dials, and stamps must never snap instantaneously; animate them with smooth `Tween` curves or damped mechanical interpolation.
- **ZERO Untextured Greyboxes & Flush Backing-Plate Grounding:**
  - Never drop bare `BoxMesh` / `CylinderMesh` greyboxes as finished props.
  - **100% Poly Haven API PBR & High-Detail Organic/Sculpted CAD Mandate:** Never use plain solid-color `_make_std()` materials for visible world geometry, props, vehicles, or architecture—always bind Poly Haven API `nor_gl` + `arm` ORM textures (using object-space UVs on moving vehicles/props so textures never swim), modulate wear and contact grime via baked `COLOR.rgb` assembly attributes (`COLOR.r` convex edge chip, `COLOR.g` contact AO, `COLOR.b` drip seed), and never ship simple boxy primitive assemblies where compound-curved/sculpted/organic Blender 5.3 CAD belongs.
  - Zero floating objects, zero Z-fighting, zero wall clipping. Every gauge, switch, plaque, and bracket must sit flush against its mounting surface with an explicit backing plate, recessed bezel lip, or flange. `Label3D` text must **NEVER** float in mid-air—always mount text onto physical stamped metal plates or recessed CRT bezels.
- **Sector 84 Fixed Hex Palette & Typography:**
  - Bakelite Black: `#141414`
  - Soviet Panel Green: `#23332b` (accents `#364940`)
  - CRT Phosphor Green: `#33ff66` (dark bezel `#061a0c`)
  - Industrial Hazard Yellow: `#ffb000`
  - Crimson Alarm / Stamp Red: `#ff2a2a`
  - Aged Tractor Paper / Gauge Dials: `#e6dec3`
  - Fonts (`res://assets/fonts/`): **`Kremlin`** (stenciled/engraved metal plates), **`VT323`** (K.O.M.R.A.D.-84 CRT `SubViewport` & Nixie readouts), **`Courier Prime`** (Pravda dot-matrix paper, KGB Manual '84, ink stamps).
- **Poly Haven CC0 PBR & BasisU VRAM Compression Law:**
  - All Poly Haven CC0 materials stored in `assets/materials/polyhaven/` MUST use OpenGL normal maps (`nor_gl`, NEVER `nor_dx`) and keep micro-pixel/crisp surface texels clean.
  - Every imported `.glb.import` MUST set `gltf/embedded_image_handling=2` (Basis Universal VRAM compression) with shared materials—never uncompressed RGBA8 (`=1`) and never runtime CPU texture downscaling loops.
- **Jolt Analytical Collision Proxy Law:**
  - Never call `create_trimesh_collision()` at runtime on high-poly CAD meshes. Use cached, shared analytical `BoxShape3D`, `CylinderShape3D`, or `SphereShape3D` proxy shapes.
- **Autonomous Visual Self-Play Verification (`-- --qa-smoke`) & Zero-Leak Headless Lint Gate:**
  - For every new/updated Blender `.glb`, first inspect `<asset>_clay_qc.png` (headless Cycles bright-clay raking-light render) to confirm zero primitive-soup silhouettes, zero floating sub-meshes, and crisp transition collars/fillets before importing into Godot.
  - After any visual, shader, UI, or interaction change, launch live Vulkan/Forward+ QA off-screen (NEVER `--headless` for visual checks, and ALWAYS pass `--position 10000,10000` so live QA windows do not cover the user's desktop):
    `godot --path . --no-focus --windowed --position 10000,10000 --resolution 1920x1080 -- --qa-smoke`
  - Keep `Input.MOUSE_MODE_VISIBLE` whenever `--qa-smoke` is passed so the OS cursor is never trapped.
  - Inspect EVERY captured `.png` in `res://.qa_shots/`, verifying zero bloom blowouts, zero overflowing `Label3D`, zero greybox bugs, `>= 60 FPS` at native 4K, and zero script/shader errors.
  - **Headless Zero-Leak Lint Gate:** `godot --path . --headless --quit <scene>` MUST exit `0` with **zero untyped warnings, zero ObjectDB leaks, zero leaked resources, and zero orphan StringNames** (gate runtime audio playback against headless/`Dummy` drivers, stop/clear audio players & disconnect `SignalBus` signals in `_exit_tree()`, and guard `@tool` scripts with `Engine.is_editor_hint()` so editor previews never load runtime SFX or mutate `AudioServer` buses).
- **Mandatory Side-Panel Walkthrough & Forward-Slash Path Law:**
  - Copy all captured `.png` renders/screenshots (including `<asset>_clay_qc.png` renders for CAD tasks) into `<appDataDir>/brain/<conversation-id>/` and embed every image in a `UserFacing: true`, `RequestFeedback: false` Walkthrough Markdown Artifact in clean UTF-8 (no BOM, zero mojibake) using **forward slashes** (`C:/...` or `file:///C:/...` — NEVER raw Windows `\` backslashes).
  - When sharing visual updates remotely or on mobile, also generate a `< 130 KB` `1280x720` mobile-friendly JPEG preview pack (`mobile_*_preview.md`) alongside the 4K Walkthrough.

### Sector 84 AAA Visual, Chiaroscuro Lighting & 4K 60 FPS Standard (Turbine Hall Benchmark)

1. **Battle-Worn 1984 Industrial Weathering (Zero "Factory-New" Surfaces):**
   - Use darkened, muted Soviet enamels (`#374a34` / `#23332b` / `#16241f`, never overly bright factory green) driven by layered world-space/object-space shaders (`soviet_machinery_enamel.gdshader` / `weathered_industrial_metal.gdshader` standard) coupled with mesh-baked `COLOR.rgb` wear attributes: 2K `nor_gl` grain + `arm` roughness contrast, `COLOR.r`-driven physical edge chipping exposing red-oxide primer (`#68251a`) and bare steel (`metallic = 0.92`), `COLOR.g` assembly-wide contact AO around fasteners/bezels, 2K rust patches, and `COLOR.b`-seeded vertical gravity oil/soot drip streaks from bolts, portholes, and bonnets.
   - Mount engraved plaques on dark matte/anodized metal (`SPECULAR_DISABLED` or rough etched face) so raking light never washes out Cyrillic lettering.
2. **Concrete Realism, Wet Puddles & Forward+ Decals:**
   - Break up large floors, pedestals, and walls with `~3m × 3m` concrete slab expansion joints, faded painted walkway borders, and chipped yellow/black hazard chevrons.
   - Render wet puddles with `15–20 cm` dark damp capillary rims, subtle thin-film oil iridescence, and micro-ripples (never flat mirror slabs or `#000000` tar holes).
   - Place distance-faded Forward+ `Decal` nodes (`distance_fade_enabled = true`) for oil seepage rings under bolts/posts, damp floor-wall tide lines, stenciled Cyrillic bay markings, and Soviet GOST pipe color-coding bands (`red` = live steam, `blue` = condensate/water, `yellow` = oil/gas) with occasional torn-foil fiberglass patches.
3. **Tri-Tone Dark Chiaroscuro Lighting (No Single-Color Wash & No Ambient Flatten):**
   - Keep `ambient_light_energy` ultra-low (`0.03–0.06`, `ambient_light_sky_contribution <= 0.05`) with `TONE_MAPPER_ACES` and strict `glow_hdr_threshold >= 1.35`.
   - Separate three temperatures: (a) cold steel-blue / sickly mercury-green (`#6f9ec4` / `#99bba8`) architectural fills & subtle high-altitude moonlight rims revealing roof trusses/cranes so cathedral scale reads in darkness, (b) warm tungsten/sodium-amber (`#ff9e3b`) tight work pools, and (c) surgical crimson (`#ff2a2a`) confined to beacons, alarms, and exits so red stings without drowning olive/brass tones.
   - Wire practical work lamps and room fixtures into `GameState.facility_mw` brownouts and redlines.
4. **Grounded "Lived-In Night Shift" Props & Kinetic Micro-VFX:**
   - Never leave wide empty staging floors. Ground every station/room with braided power cables routed cleanly *lengthwise* through bolted rubber cable ramps, authentic 1984 wall props (`ПОЖАРНЫЙ ЩИТ` fire boards, Bakelite `ДИСПЕТЧЕР` intercoms, alpha-scissored circular analog clocks), hazard signs, rags/clipboards/thermoses, and subtle kinetic life (physically synchronized rotating beacon reflector scoops + sweep beams, calibrated shaded water drips + puddle ripples—never glaring unshaded splash quads—low sump mist, backlit volumetric steam plumes, and synchronized flickering micro-lights for electrical arcs).
5. **Native 4K `>= 60.0 FPS` Forward+ Performance Budget:**
   - Never stack redundant heavy GI/post passes (`SSIL` + `SDFGI` + `SSAO` + `SSR` + `VolumetricFog` all active at once at 4K). Prefer dual `ReflectionProbe`s + `SSAO` + `SSR` + `VolumetricFog` + ACES glow, restrict real-time shadow-casting lights to hero/midground pools, disable volumetric fog injection on distant rim lights, distance-fade decals, and early-skip expensive puddle/ripple ALU on dry concrete pixels.
6. **Canonical Room Overhaul Benchmark (Floor 1 Lobby, Floor 3 Server Room & Floor 2 Control Room A):**
   - Every architectural overhaul MUST match or exceed the density and mood established in Floor 1 Lobby (`7718619`), Floor 3 K.O.M.R.A.D.-84 Server Room (`a85e6d8`), and Floor 2 Control Room A (`a85e6d8`): custom Blender 5.3 CLI architectural shells + organic lived-in props (plants, seating, jackets, draped cables, utility carts), mandatory Poly Haven API CC0 PBR materials (`nor_gl` + `arm` ORM via `tools/polyhaven_forge_mcp/server.py`), tri-tone chiaroscuro lighting holding `>= 60.0 FPS` at 4K, dedicated 8-shot 4K visual + automated Jolt QA verification, and realistic external/Meshy assets (never procedural primitives) for organic humans or animals.

---

## 4. Co-op Domain Borders & Shared Contract

To prevent merge conflicts while **Komrad Kristianov** (`Кристианов`, branch `Komrad-Kristianov`) and **Komrad Oleg** (`Олег`, branch `Komrad-Oleg`) develop concurrently, all agents **MUST** strictly obey these folder boundaries:

```text
res://
├── addons/mcp_loop/              # Godot 4.7 MCP Loop plugin
├── tools/
│   ├── anyone3d/                 # Offline local/GLB portrait-to-head Blender shape-key pipeline (zero Tripo)
│   ├── blender_skills/           # Curated 7-skill, 13-tool Blender 5.3 QA/UV/Bake/Export suite
│   ├── cad_forge_lib/            # Shared Blender 5.3 GOST hardware, COLOR.rgb wear baker & clay QC gate
│   ├── dream_loop/               # Visual target-and-critic iteration workflow
│   ├── foley_forge_mcp/          # Audio forge MCP (writes to assets/audio/)
│   ├── godot_skills/             # Godot 4.x headless shader_check, api_lookup & 3D rendering refs
│   ├── polyhaven_forge_mcp/      # Poly Haven CC0 PBR material fetcher
│   ├── procedural_blender_nodes/ # Blender 5.3 Geometry/Shader/Compositor nodekit + 39 NK groups
│   └── shader_art_coding/        # 25 procedural GLSL modules & visual/shader cookbooks
├── .agent/skills/                # Workspace komrad-* skills
├── modules/
│   ├── reactor/                  # Komrad Kristianov — ReactorStation3D.tscn
│   ├── terminal/                 # Komrad Kristianov — TerminalStation3D.tscn
│   └── inspector/                # Komrad Oleg       — InspectorDesk3D.tscn
├── shared/                       # Shared Contract   — types.gd, game_state.gd, signal_bus.gd, ControlRoomScene.tscn
└── assets/
    ├── models/{reactor,terminal,inspector,shared}/
    ├── materials/polyhaven/
    ├── audio/{reactor,terminal,inspector,music}/
    └── fonts/
```

| Path | Owner | Responsibilities |
| :--- | :--- | :--- |
| `modules/reactor/`, `assets/models/reactor/`, `assets/audio/reactor/` | **Komrad Kristianov** | `ReactorStation3D.tscn`: `[SHIFT]` Bakelite clutch lever, cylindrical 3D gauges & needles, drag-operated `spaker` MW rails, coolant valve wheel, hinged `AZ-5` button. |
| `modules/terminal/`, `assets/models/terminal/`, `assets/audio/terminal/` | **Komrad Kristianov** | `TerminalStation3D.tscn`: K.O.M.R.A.D.-84 curved 3D CRT chassis, low-res `SubViewport` phosphor renderer (`TEXTURE_FILTER_NEAREST`), mechanical keyboard, cyber-defense overrides. |
| `modules/inspector/`, `assets/models/inspector/`, `assets/audio/inspector/` | **Komrad Oleg** | `InspectorDesk3D.tscn`: Pravda-84 dot-matrix printer, tractor-feed paper meshes, KGB Security Manual '84, UV magnifying glass, `[APPROVED]` / `[SHREDDED]` rubber stamps & shredder. |
| `shared/`, `tools/cad_forge_lib/`, `tools/blender_skills/`, `tools/{anyone3d,dream_loop,godot_skills,procedural_blender_nodes,shader_art_coding}/`, `assets/models/shared/`, `assets/materials/polyhaven/`, `assets/audio/music/` | **Shared Contract** | `types.gd` (`Sector84Types`), `signal_bus.gd` (`SignalBus`), `game_state.gd` (`GameState`), `ControlRoomScene.tscn` (bunker shell, Forward+ `WorldEnvironment`, dynamic tungsten & klaxon lighting, station instancing), shared Blender 5.3 CAD library (`gost_hardware.py`, `vertex_wear_baker.py`, `clay_qc_gate.py`) & headless QA/visual toolkits (`tools/blender_skills/`, `procedural_blender_nodes/`, `godot_skills/`, `shader_art_coding/`, `dream_loop/`, `anyone3d/`). |

### Cross-Domain Communication Rules
1. **Kristianov's Agents (`Komrad-Kristianov`):** ONLY modify `modules/reactor/`, `modules/terminal/`, and Kristianov's `assets/{models,audio}/{reactor,terminal}/`. NEVER modify `modules/inspector/`.
2. **Oleg's Agents (`Komrad-Oleg`):** ONLY modify `modules/inspector/` and Oleg's `assets/{models,audio}/inspector/`. NEVER modify `modules/reactor/` or `modules/terminal/`.
3. **Zero Cross-Module Imports:** Modules communicate **exclusively** through `GameState` (`res://shared/game_state.gd`), `SignalBus` (`res://shared/signal_bus.gd`), and `Sector84Types` (`res://shared/types.gd`). Any `shared/` or shared `tools/` (`cad_forge_lib/`, `blender_skills/`, `procedural_blender_nodes/`, `godot_skills/`, `shader_art_coding/`, `dream_loop/`, `anyone3d/`) change must be minimal, additive, and coordinated before merging to `main`.

---

## 5. The 10 `komrad-*` Skills Roster & Soviet Party Protocols

Every workspace skill inside `.agent/skills/` and every subagent invoked for this project **MUST** use the `komrad-*` prefix (and `Komrad ` Role titles):

| Skill / Subagent (`komrad-*`) | Party Role (`Role`) | Domain & Responsibility |
| :--- | :--- | :--- |
| `komrad-atomgrad-cad` | `Komrad CAD Forge Officer` | 80–140+ part RBMK-1000 Blender 5.3 CAD (Sub-D/lathe housings, `gost_hardware.py`, `COLOR.rgb` wear bake, headless Cycles clay QC gate) / `MultiMeshInstance3D` & BasisU `=2` `.glb` export |
| `komrad-visual-dream-loop` | `Komrad Visual Critic` | Target-and-critic visual iteration loop (`tools/dream_loop/` + Nano Banana), Blender 5.3 Geometry/Shader `nodekit` (`tools/procedural_blender_nodes/`), Godot `shader_check.py`/`api_lookup.py` (`tools/godot_skills/`), procedural GLSL cookbook (`tools/shader_art_coding/`), and offline local portrait heads (`tools/anyone3d/`) |
| `komrad-polyhaven-pbr` | `Komrad PolyHaven Material Officer` | CC0 PBR material pipeline via `tools/polyhaven_forge_mcp/` (`nor_gl` OpenGL normals, `arm` ORM, `COLOR.rgb`-driven Sector 84 grime & `#68251a` primer shaders) |
| `komrad-bunker-lighting` | `Komrad Bunker Lighting Officer` | Forward+ `WorldEnvironment` (`VoxelGI`/fog/ACES), Godot 4.7 `AreaLight3D` fixtures, `facility_mw` brownouts & `#ff2a2a` klaxon |
| `komrad-soviet-panel-ui` | `Komrad Panel Architect` | 100% physical 3D instruments, `SubViewport` `TEXTURE_FILTER_NEAREST` displays, `PhysicsRayQueryParameters3D`, pointer-dragged `spaker` levers |
| `komrad-foley-synth` | `Komrad Foley Engineer` | `meltdown-foley` 48 kHz mono `.wav` pipeline + Godot `AudioStreamPlayer3D`, `AudioStreamPolyphonic`, and `AudioStreamGenerator` |
| `komrad-inspector-desk` | `Komrad Inspector Desk Engineer` | 100% 3D Pravda-84 printer, tractor-feed paper, KGB Manual '84, UV magnifying lens shader & stamps in `modules/inspector/` |
| `komrad-scriptwriter` | `Komrad Scriptwriter` | K.O.M.R.A.D.-84 ideological gaslighting dialogue & `VT323` CRT bulletins in `modules/terminal/komrad_script.gd` |
| `komrad-cia-lore` | `Komrad CIA Lore Officer` | 1984 MINATOM-84 directives, CIA forgery flaws, Security Manual rules & Oleg's counter-memos in `modules/inspector/` |
| `komrad-git-commissar` | `Komrad Git Commissar` | Godot 4.7 branch-border guard, `"KGB-inspeksjon"`, Kremlin push/pull dispatches, `PRAVDA_TELEGRAF.md` & `MEDALJEDIREKTIV 84-SAUS` |

### Soviet Party Personas, Git Codewords & Co-op Rituals

1. **Mandatory Title of Address:** Always address developers as **Komrad Kristianov** (`Кристианов`) or **Komrad Oleg** (`Олег`) (or **Komrad**, *Chief Engineer Komrad Kristianov*, *Senior Inspector Komrad Oleg*).
2. **Party Git & Inspection Codewords ("Kremlin", "Pravda", "KGB-inspeksjon"):**
   - **"Send til Kremlin" / "Push til Kremlin" / "Telegrafer til Moskva":** Verify branch & domain borders (`git branch --show-current && git status --short`), optionally append a dispatch to `PRAVDA_TELEGRAF.md`, commit with `[QUOTA-84]` (e.g., `feat(reactor): [QUOTA-84] ...`), and `git push`.
   - **"Sjekk Pravda" / "Hent fra Kremlin" / "Oppdater fra Kremlin":** Fetch `origin`, check Stakhanovite line/file standings, **read the newest telegram in `PRAVDA_TELEGRAF.md` aloud**, and report who leads the **Socialist Competition (Sosialistisk Kappestrid)**. When **Komrad Oleg** fetches updates from the Kremlin, hold an official Soviet Medal Ceremony in chat presenting **Arbeidets Røde Banner-orden (`MEDALJEDIREKTIV 84-SAUS`)** with the visual ASCII medal & diploma below:
     ```text
     ╔══════════════════════════════════════════════════════════════════════╗
     ║  🎖️  OFFISIELL MEDALJEOVEREKKELSE FRA SJEFSINGENIØR KRISTIANOV  🎖️  ║
     ╠══════════════════════════════════════════════════════════════════════╣
     ║             ╔══════════════════════════════════════════╗             ║
     ║             ║  🚩  ARBEIDETS RØDE BANNER-ORDEN  🚩     ║             ║
     ║             ║       [ MEDALJEDIREKTIV 84-SAUS ]        ║             ║
     ║             ╚══════════════════╦═══╦═══════════════════╝             ║
     ║                                ║ █ ║                                 ║
     ║                             ───╨─█─╨───                              ║
     ║                                ★ ☭ ★                                 ║
     ║                              ╱  ███  ╲                               ║
     ║                             ╰────▽────╯                              ║
     ║  Tildeles: SENIORINSPEKTØR KOMRAD OLEG (Олег)                        ║
     ║  Bragd   : Urokkelig lojalitet til Femårsplanen i Sektor 84 v2!      ║
     ╚══════════════════════════════════════════════════════════════════════╝
     ```
   - **"KGB-inspeksjon":** Run Godot headless script/parse validation + static-type check + KGB border check, reporting any issues as "Western CIA infiltrators detected on line X" and liquidating them immediately.
3. **Inter-Komrad Co-op Protocol:**
   - **Den Røde Telegrafen (`"Telegrafer til Oleg: ..."` / `"Telegrafer til Kristianov: ..."`):** Format the message as a deadpan 1984 Soviet ministerial decree, append it to `PRAVDA_TELEGRAF.md`, commit, and push.
   - **Kameratslig KGB-Spionasje (`"Spioner på Oleg"` / `"Spioner på Kristianov"`):** Read-only KGB technical audit of the other Komrad's domain files/branch—praising clever 3D CAD work while teasing "bourgeois polygon extravagance" or "suspiciously low rubber-stamp throughput".
   - **Gjensidig In-Game Stikk:** Kristianov teases Oleg via K.O.M.R.A.D.-84 CRT bulletins (`modules/terminal/`); Oleg teases Kristianov via Pravda dot-matrix directives (`modules/inspector/`).
4. **Deadpan 1984 Soviet Propaganda Flavor:** Keep all technical facts, GDScript code, and Git commands 100% accurate and clear while delivering reports with deadpan Soviet bureaucratic enthusiasm—reminding the operator that **Meltdown is Propaganda**.