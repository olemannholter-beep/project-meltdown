# Sector 84 Diegetic 3D Inventory System — Decision Record

| Decision | Choice | Why | Revisit when |
| :--- | :--- | :--- | :--- |
| Presentation | 100% Physical 3D Soviet Satchel (`I`) + 3D Hands (`1–4` / scroll) | Honors Sector 84's zero-2D-UI rule with tactile 3D equipment | Faster mass-sorting > 20 items is needed |
| Capacity model | `4` Quick-Belt + `8` Satchel + `1` Heavy Two-Handed Carry + `2` Lada Trunk Slots | Balances pocket utility with heavy-haul trips between racks and car | Weight/stamina simulation is added |
| 3D Satchel UX | Raised 3D canvas/leather satchel in front of camera (`I`), penlight + DoF, pauses walking, frees cursor | Fast, readable 3D slot interaction without losing room context | World-dropped physical bags are wanted |
| Pickup / Place | `E` picks up loose `WorldItem3D`s & places held items into sockets/racks/scrap bin/Lada trunk; `LMB` stays free for dragging `spaker` levers | Zero conflict with pointer-dragged 3D levers and doors | Legacy click-to-pickup is requested |
| Drop & Throw | Tap `Q` drops gently ahead; Hold `Q` charges throw arc (`RigidBody3D` Jolt impulse) w/ impact SFX & fragile porcelain breakage | Tactile Jolt physics with genuine risk when throwing porcelain fuses | Non-breakable arcade throws are preferred |
| Stacking & Auto-Equip | Smart stacking (`ПК-6` intact fuses `×2` w/ stamped brass tag; blown separate; tools/cards `×1`; heavy items hands-only); auto-equips when empty-handed | Keeps pockets uncluttered while preserving physical 3D items | Strict 1-item-per-slot is wanted |
| Keybinds | Reclaim `1–4` + Mouse Wheel for Quick-Belt (removing duplicate `1/2/3` raw warps already in `F2`) | Standard FPS hotbar ergonomics with zero conflicts | Dedicated key-rebinding UI is added |
| Scope | Full foundational `Resource` system + migrate `ПК-6` / `К500` fuses, Clearance Card, starter props & Lada trunk | Single unified item contract across Sector 84 from day one | Cross-shift `user://` persistence is needed |

## Open / Deferred
- Cross-shift `user://` save/load serialization (`ItemRegistry` `{id, qty}`) — deferred until shift save/load milestone.
- Phase 2 Blender 5.3 100+ part `soviet_field_satchel_3d.glb` + 5 dedicated starter item GLBs + `SovietSatchel3D` raised 3D interface — scheduled immediately after Phase 1 core passes lint and `--qa-inventory-test`.
