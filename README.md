# Project Meltdown — *Meltdown is Propaganda*

**1984 Soviet Sector 84 RBMK-1000 Night Shift Simulator** built in **Godot 4.7 (Forward+)** and **Jolt Physics 3D**.

> *"A Soviet reactor cannot fail. Any anomaly is Western disinformation."*

---

## Showcase

| Entry Through `DRUCKSCHOTT-84` | `K-500-65/3000` Turbogenerator & Exciter |
| :---: | :---: |
| ![Turbine Hall Entry](docs/screenshots/turbine_hall_entry.jpg) | ![K-500 Exciter](docs/screenshots/k500_exciter.jpg) |

| Spent Fuel Cooling Pool (`DEPTH_TEXTURE` Water) | Reactor Hall `ОПЕРАТОРСКАЯ РЗМ` Booth & Stairs |
| :---: | :---: |
| ![Spent Fuel Pool](docs/screenshots/spent_fuel_pool.jpg) | ![Reactor Hall Booth](docs/screenshots/reactor_hall_booth.jpg) |

| `ТАШ-1319` Wall Phone & Shift Logbook (`148` CAD Parts) | South Approach Hallway (`Golden Corridor`) |
| :---: | :---: |
| ![Dispatcher Phone CAD](docs/screenshots/dispatcher_phone_cad.jpg) | ![Approach Hallway](docs/screenshots/approach_hallway.jpg) |

---

## Setting & Core Gameplay Pillars

You are the lone night-shift operator inside the subterranean bunker of **People's Automated Nuclear Plant No. 4 (Sector 84)**, an alternate-1984 Soviet RBMK-1000 complex rendered at native **4K (`3840x2160`)** with **zero 2D `Control` or `CanvasLayer` gameplay overlays**—every control, gauge, valve, dial, document, and telephone is a real 3D physical mesh in the world interacted with via `PhysicsRayQueryParameters3D`.

### Subterranean Complex (`res://modules/`)
- **South Approach Hallway & Dosimetry Vestibule (`modules/turbine_hall/approach_hallway_3d.gd`):** 24.25 m Soviet sea-green dado corridor (`#283a31` / `#3b4636`) with flaking oil-paint shader (`plastered_wall_04`), `РЗБ-04` dosimetry portal, `ПК-4` fire hydrant, `ЩР-84` & `ЩО-4` breaker panels, `ДП-6 • ДОЗИМЕТР` cabinet (`146` CAD parts), `ТАШ-1319` armored dispatcher phone (`148` CAD parts), relocated `АПТЕЧКА` cabinet, changing bench with overboots, galvanized decon bucket & mop, caged `НББ` bulkhead lights, and leading to the `DRUCKSCHOTT-84` pressure bulkhead.
- **Basement Turbine Hall (`modules/turbine_hall/`):** 56 m x 24 m subterranean turbine hall housing the 645-part **`К-500-65/3000 • ТВВ-500`** coaxial steam turbine & hydrogen-cooled generator train, 3 auxiliary turbine units (`ПТН-1`, `ПТН-2`, `ТГ-СН`), foil-lagged 800 mm steam header gallery (`SteamPipeGallery3D`), interactive **6 kV High-Voltage Switchgear**, pressurized `GPUParticles3D` relief steam plumes, dark oil-stained concrete & puddle shaders, and 48 kHz spatial audio.
- **North Radiation Airlock & RBMK-1000 Central Reactor Hall (`modules/reactor_hall/` + `modules/reactor/`):** Synchronized twin-leaf interlocking airlock blast doors opening onto the 26 m x 38 m x 18.5 m cathedral reactor hall featuring:
  - **Upper Biological Shield `"Schema E"` (`«Схема Е»`):** 2,053 machined `0.246 m` cast-steel shield plugs (`2,049` `MultiMeshInstance3D` plugs + `4` interactive channels including open Cherenkov bore `CH 24-41`), Shield-Plug Dolly, and T-Bar Bayonet Wrench.
  - **Interactive Revolving-Cask Refueling Loop (`RZM-488`):** Full physical loop from `[F]` Fresh Fuel Well -> `70.0 BAR` equalized core swap -> `[P]` Spent Fuel Pool drop, controlled from the elevated **`ОПЕРАТОРСКАЯ РЗМ-488`** observation booth console (`VT323` `TEXTURE_FILTER_NEAREST` phosphor CRT & 3D push-buttons).
  - **Spent Fuel Cooling Pool (`БАССЕЙН ВЫДЕРЖКИ`):** Forward+ `DEPTH_TEXTURE` Beer-Lambert refractive water (`cherenkov_pool_water.gdshader`), underwater caustics, welded stainless liner, 140 submerged hexagonal RBMK canisters, railed gantry service bridge, and dynamic quench steam/boil response.
- **Control Room Systems (`modules/reactor/`, `modules/terminal/`, `modules/inspector/`):** Zero-sum `[SHIFT]` Bakelite power clutch (`COOLING` / `DEFENSE` / `FACILITY` MW), `K.O.M.R.A.D.-84` ideological phosphor CRT terminal, and `Pravda-84` tractor-feed inspection desk.

---

## Visual & Technical Architecture

- **Engine & Physics:** **Godot 4.7.2 Forward+** (`forward_plus`) + **Jolt Physics 3D** using analytical `BoxShape3D` / `CylinderShape3D` / `SphereShape3D` collision proxies only (zero runtime `create_trimesh_collision()`).
- **100% Static GDScript Typing:** `gdscript/warnings/untyped_declaration=2` enforced project-wide with zero untyped warnings or shutdown leaks.
- **1984 Soviet Film Post-Processing Pack (`shared/post_processing/`):**
  - Fixed-exposure `AgX` tonemapping (`tonemap_exposure = 0.82`) + baked `32x32x32` 1984 Sovcolor/Svema 3D LUT (`sovcolor_84_lut.png`) + tightly calibrated tri-tone chiaroscuro (`auto_exposure_enabled = false`).
  - Native Vulkan **`SovietFilmCompositorEffect`** compute shader (`EFFECT_CALLBACK_TYPE_POST_TRANSPARENT`): FidelityFX-style CAS sharpening (`0.35`), 24 fps shadow-weighted 35mm film grain, edge-only radial chromatic aberration (`<= 0.5 px` strictly outside inner 70% radius), subtle vignette (`0.18`), and dynamic ionizing radiation *"Chernobyl Film Snow"* driven by proximity zones.
  - Multi-level optical halation (`glow_hdr_threshold = 1.35`) with hotspot-free `visor_lens_dirt_glow_map.png` and raycast-focused RMB zoom Depth of Field (`CameraAttributesPractical`).
- **Sector 84 Volumetrics (`shared/volumetrics/`):** Baked 3D curl/Billow fog noise (`fog_noise_3d_64.png`), Soviet clerestory mullion god-ray shafts, dynamic `FogVolume` pool quench haze, and volumetric dust motes.
- **80–140+ Part Blender 5.3 CAD & BasisU PBR Pipeline:** Hard-surface Blender CLI scripts (`TriangulateNgons`, `WeightedNormal`, `TEXCOORD_0`, `TANGENT`, `doubleSided=0`), `gltf/embedded_image_handling=2` Basis Universal VRAM compression, paired with 2K Poly Haven CC0 (`nor_gl` + `arm`) triplanar weathering shaders.

---

## Project Structure

```text
.
├── addons/mcp_loop/              # Godot 4.7 MCP Loop runtime & editor bridge
├── assets/
│   ├── audio/                    # 48 kHz mono spatial WAV stems (reactor, turbine_hall)
│   ├── fonts/                    # Kremlin, VT323, Courier Prime
│   ├── materials/polyhaven/      # 2K CC0 PBR texture packs (nor_gl, arm, diff)
│   └── models/                   # Blender 5.3 CAD forge scripts & BasisU .glb assemblies
├── docs/screenshots/             # 1280x720 showcase captures for README
├── modules/
│   ├── reactor/                  # RBMK refueling rig, RZM console, gantry kinematics & SFX
│   ├── reactor_hall/             # Central Reactor Hall, Schema E shield, Pool & RZM-488
│   ├── turbine_hall/             # K-500, Aux turbines, Pipe Gallery, 6kV HV & Approach Hallway
│   ├── terminal/                 # K.O.M.R.A.D.-84 CRT scripts
│   └── inspector/                # Pravda inspection desk module
├── shared/
│   ├── post_processing/          # Sovcolor LUT, Vulkan CompositorEffect & CameraAttributes
│   ├── volumetrics/              # 3D fog shaders, clerestory shafts & baked noise textures
│   ├── game_state.gd             # Shared facility MW / temperature / state autoload
│   ├── signal_bus.gd             # Cross-module event bus
│   └── ControlRoomScene.tscn     # Bunker control room scene
├── tools/                        # Foley Forge & Poly Haven Forge MCP servers
├── CAD_BUILD_QUEUE.md            # Hard-surface CAD assembly checklist & standards
└── project.godot                 # Godot 4.7 Forward+ + Jolt 4K project configuration
```

---

## Running & Verification

### Requirements
- **Godot Engine 4.7.2+** (Vulkan Forward+ capable GPU)
- *(Optional for regenerating CAD `.glb`s)* **Blender 5.3+**

### Launch the Simulator
Open the project in Godot 4.7.2 or run from CLI (use `--windowed --resolution 1920x1080` if overriding the default 4K fullscreen `3840x2160` display mode):

```powershell
godot --path . --windowed --resolution 1920x1080
```

**Default Controls:**
- `WASD` — Move (`C` crouch / `F` flashlight)
- `Mouse` — Look around (`ESC` release mouse cursor, `F11` toggle fullscreen)
- `LMB` (Hold & Drag / Click) — Physical 3D lever (`spaker`), valve wheel, handwheel, button & tool interaction
- `RMB` (Hold) — Inspection zoom with raycast-focused Depth of Field
- `Shift` — Mechanical power clutch engagement

### Automated QA & Headless Zero-Leak Lint
```powershell
# Headless zero-leak & static-type lint gate
godot --path . --headless --quit res://modules/turbine_hall/TurbineHallScene.tscn
godot --path . --headless --quit res://shared/ControlRoomScene.tscn

# Live Vulkan Forward+ automated screenshot & sensor verification (--qa-smoke)
godot --path . --no-focus --windowed --resolution 1920x1080 -- --qa-smoke
```

---

## Asset Attribution

- **PBR Surface Materials:** [Poly Haven](https://polyhaven.com/) CC0 2K texture sets (OpenGL `nor_gl` normals, `arm` ORM maps, Basis Universal compressed).
- **Audio Stems:** CC0 foley and custom-synthesized 48 kHz mono industrial soundscapes via `tools/foley_forge_mcp/`.
