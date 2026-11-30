<p align="center">
  <img src="assets/art/key_art/game_cover.png" alt="Bloody Nights Cover Art" width="640" />
</p>

# Bloody Nights (`v2.0.0`)

A first-person Malaysian colonial survival-horror game set inside **Menara Sultan Abdul Samad** during the **25th Hour (`10:13 PM`)**. Built in **Godot 4.7.2 (`GL Compatibility`)** with a native `Node3D` + Blender PBR `.glb` architectural pipeline.

You play an unnamed freelance photographer hired to document the building before archival closure. At **10:13 PM**, the clock tower jams, white plaster peels away into century-old blood-red brick, and the erased victims of the 1974 foundation pour begin replaying their final moments. You have no weapons and no health bar—only a handheld night-vision camcorder, hiding lockers, and the photographs you take.

**Core Aesthetic Pillars:**
- **Outlast** — night-vision IR camcorder optics, battery management, locker stealth, zero combat.
- **Silent Hill** — colonial decay, Otherworld plaster-to-brick transition, volumetric fog, acoustic dread.
- **Persona 3 Reload** — skewed midnight-cobalt kinetic menus, Dark Hour `10:13` calendar HUD, portrait dialogue.
- **TOEM** — Polaroid snapshot cards, live Photo Contact Sheet, and Corkboard evidence reconstruction.

---

## Live v2.0.0 Showcase

| Title Dashboard & 25th Hour Dossier | Stage 1 — Courtyard (Native 3D + Wet Marble) |
|---|---|
| ![Title Dashboard](screenshots/title_dashboard.png) | ![Stage 1 Courtyard 3D](screenshots/stage1_normal.png) |

| Stage 1 — Camcorder Night-Vision & IR Cone | Stage 2 — The Official & 3D Locker |
|---|---|
| ![Stage 1 Night Vision](screenshots/stage1_raised.png) | ![Stage 2 Threat](screenshots/stage2_threat.png) |

| Case File — Corkboard Links & Photo Album | 3D Rotating Evidence Inspection (`[F]` Flip) |
|---|---|
| ![Case File Corkboard](screenshots/case_file_corkboard.png) | ![3D Item Inspection](screenshots/item_inspection_3d.png) |

| Stage 4 — Clock Tower & 3D Pickups | Inter-Stage Corridor Scare Sequence |
|---|---|
| ![Stage 4 Clock Tower](screenshots/stage4_clock_3d.png) | ![Corridor Scare](screenshots/corridor_scare.png) |

---

## Status & Verification

- **Release:** `v2.0.0` (Full 6-stage campaign, 3 inter-stage corridors, 3 cinematic endings, native Godot 4 `Node3D` renderer, 12 Blender PBR `.glb` models, 42 authored art plates, 4 bundled `.ttf` fonts).
- **Automated Verification:**
  - `tests/run_tests.gd`: **225 checks, 0 failed** (rules, reachability, audio synthesis/samples, 12 `.glb` meshes, 5 Sobel normal maps, cropped evidence plates, animated threat strips, difficulty scaling, autosave round-trip).
  - `tests/photo_integration.tscn`: **all passed** (full title -> gameplay -> hiding -> Stage 3 photo puzzle -> corridor -> finale retry -> 3 endings -> pause/settings).

---

## Core Survival Loop

1. **Explore & Orient:** Navigate six interconnected wings using the fog-of-war tactical minimap, exit bearing compass, and `Z / C` corner peek lean.
2. **Look-to-Survive:** Threats, notes, and key evidence only manifest through the camcorder (`Q / RMB`). Raising it illuminates pitch-black zones via a real `SpotLight3D` IR cone, but drains battery and increases threat sight range (`1.4×`).
3. **Document & Reconstruct:** Snap anomalies (`Space / LMB`) to capture real viewport Polaroid thumbnails into your Contact Sheet, inspect 3D evidence artifacts (`[F]` to read reverse-side redacted stamps), and link all **9 key evidence items** on the Case File Corkboard (`Tab`).
4. **Hide or Run:** Lower the camcorder to sprint (`Shift`, louder footsteps) or slip into 3D steel lockers (`E`) to peer through rusted louver slats while holding your breath (`Shift`).

---

## Stages, Threats & Endings

### Six Playable Wings
| Stage | Wing | Signature Systems & 3D Landmarks |
|---|---|---|
| **1** | **Courtyard** | Monsoon rain particles, wet reflective marble floor, Moorish horseshoe arches, onboarding beats, harmless ghost fake-out. |
| **2** | **Corridors & Cafe** | Colonial bistro clutter, flickering lamps, cold spots (`°C` sensor drop + lens frost), first encounter with **The Official**. |
| **3** | **Exhibition Halls** | Tatami/shoji archival walls, 3D museum vitrines, **`III -> I -> II`** photographic order puzzle unlocking the Sealed Time Capsule. |
| **4** | **Clock Tower** | Rusted grating walls, rotating 3D bronze escapement gears jammed at `10:13 PM`, **Night Worker** with dynamic lantern light. |
| **5** | **Holding Cells & Tunnel** | Flooded corroded concrete tunnel, 3D iron cell bars, **Tunnel Voices** (acoustic detection) + **The Official**. |
| **6** | **Sealed Foundation (Finale)** | Concrete formwork & rebar cornerstone, alignment stencil to recreate the 1974 **Original Photograph** (requires all 8 prior items), escape to the clock. |

*Inter-stage first-person horror corridors run after Stages 2, 4, and 5 (photographing the Corridor Phantom refills `+20%` battery).*

### Three Endings
| Outcome | All 9 Evidence Items | Missing Any Evidence |
|---|---|---|
| **Reach the Clock Alive** | **Ending 1: Break the Cycle (True)** | **Ending 3: The Official Record** |
| **Caught in Finale (Stage 6)** | **Ending 2: Sealed** *(retry from Stage 6 keeping evidence)* | **Ending 2: Sealed** |

---

## Controls & Accessibility

| Input | Action |
|---|---|
| `WASD` / `Arrow Keys` | Move (Corridors: `W` walk forward, `A / D` sidestep) |
| `Mouse` or `J / L` | Look / Turn 3D camera (gamepad right stick supported) |
| `Shift` | Sprint (camcorder lowered) / Hold breath (inside locker) |
| `Q` or `Right-Click` | Raise / lower camcorder (Toggle or Hold mode in Config) |
| `Space` or `Left-Click` | Take photograph (while camcorder raised) |
| `Scroll Wheel` or `+ / -` | Camcorder optical zoom (`1.0x – 3.2x`, `W ---- T`) |
| `Z / C` | Lean left / right to peek around corridor corners |
| `E` | Enter / leave hiding locker (animated 3D hinged door + louver view) |
| `Tab` | Toggle Case File (`[1]` Evidence Corkboard, `[2]` Photo Contact Sheet) |
| `F` | Flip evidence artifact to inspect reverse-side notes (during inspection) |
| `Esc` | Pause menu / close overlays / skip dialogue |
| `F2 / F3 / F4` *(debug)* | Skip stage / Grant all 9 evidence / Toggle screen shake |

**Built-in Settings (`System Config`):**
- **5 Tabs:** `GAME SYSTEM`, `SOUND` (Master/BGM/SE live sliders), `GRAPHICS` (3D Render Scale, VHS Grain, 30/60/120 FPS), `DISPLAY` (Windowed/Borderless/Fullscreen, VSync), and `CONTROLS` (live keybind remapping).
- **Accessibility & Modes:** `STORY / NORMAL / NIGHTMARE` difficulty scaling, 3 night-vision/HUD palettes (`Phosphor Green`, `MIL-SPEC White`, `High-Contrast Amber`), adjustable `FOV (60°–90°)` and `Head Bob (0%–150%)`, closed captions for audio cues, auto-inspect toggle, and auto-pause on window focus loss.

---

## Running, Testing & Rebuilding Assets

Requires **Godot 4.7+** (and optional **Blender 5.2+** to regenerate `.glb` models).

```bash
# Play the game live
godot --path .

# Run headless unit & asset validation suite (225 checks)
godot --headless --path . --script res://tests/run_tests.gd

# Run full scene integration test suite
godot --headless --path . res://tests/photo_integration.tscn

# Capture a live OpenGL frame (stage 0=title, 1-6=stages; raised 0|1; optional: threat|inspect|case|prologue|corr0-3|pause|end0-2)
godot --audio-driver Dummy --path . res://tools/capture.tscn -- 1 0 /tmp/shot.png

# Rebuild all 12 Blender PBR .glb models & Sobel normal/crop/sprite derivatives
blender --background --python tools/build_3d_assets.py
godot --headless --path . --script res://tools/build_art_derivatives.gd
godot --headless --import --path .
```

---

## Architecture & Project Layout

- `scripts/world_3d_view.gd` — Native Godot 4 `Node3D` stage builder (`40 px = 1.0 m`, triplanar normal maps, `MultiMeshInstance3D` beams, `OccluderInstance3D` culling, `SpotLight3D` IR cone, particles, `.glb` props, animated 4-frame `Sprite3D` entities).
- `scripts/first_person_view.gd` — `SubViewport` host, optical zoom, `Z/C` lean, locker peephole overlay, fog-of-war minimap, onboarding & finale stencils.
- `scripts/stage_data.gd` & `scripts/stage.gd` — Pure 2D authoritative stage geometry, collision, cold zones, pickups, puzzle state, and threat AI simulation.
- `scripts/ui_theme.gd`, `scripts/viewfinder.gd`, `scripts/camcorder_overlay.gd`, `scripts/case_file.gd`, `scripts/item_inspection.gd`, `scripts/screens.gd`, `scripts/settings_menu.gd`, `scripts/save_screen.gd` — Complete UI/UX suite.
- `shaders/vhs_outlast.gdshader` — Outlast/VHS post-processing (barrel curvature, IR hotspot, chromatic aberration, VHS head-switching jitter, tape dropouts, 3 HUD palettes, shutter freeze, heartbeat rim).
- `assets/models/` — 12 modular Blender PBR `.glb` 3D assets.
- `assets/art/` — 42 authored plates, 5 Sobel normal maps, 24 cropped front/back evidence plates, 5 4-frame animated threat strips, and [ASSET_CATALOG.md](assets/art/ASSET_CATALOG.md).
- `assets/fonts/` — Bundled Noto Sans, Adwaita Mono, and Noto Serif `.ttf` font roles.

---

## Design Docs & Roadmap

Full design documentation lives in [`ideas/`](ideas/):
- [100-improvements-v2.md](ideas/100-improvements-v2.md): Complete 100-item UI, UX, Art Style, and 3D Asset architecture spec implemented in `v2.0.0`
- [references-and-tropes.md](ideas/references-and-tropes.md): TOEM, Persona 3, Silent Hill, and Outlast pillar mapping
- [gameplay-direction.md](ideas/gameplay-direction.md): Photo-collecting & survival loop
- [story-and-gameplay.md](ideas/story-and-gameplay.md) & [story-and-endings.md](ideas/story-and-endings.md): Menara lore, 9 evidence items, and 3 endings
- [camera-pov.md](ideas/camera-pov.md) & [horror-systems.md](ideas/horror-systems.md): Camcorder rules, threat AI, noise & cold spots
- [art-direction.md](ideas/art-direction.md) & [art-references.md](ideas/art-references.md): Visual language & palette rules

## Workflow
- Never push straight to `main`. Work on a feature branch, verify both headless test suites (`run_tests.gd` and `photo_integration.tscn`), and open a pull request.
- Release history is tracked in [CHANGELOG.md](CHANGELOG.md).
