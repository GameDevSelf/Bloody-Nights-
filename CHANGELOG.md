# Changelog

All notable changes to **Bloody Nights** are documented in this file.

## [2.0.0] - 2026-11-30

### Added
- **Native Godot 4 `Node3D` Stage Renderer (`scripts/world_3d_view.gd`)**: Migrated stage presentation from flat 2D raycasting to a live `SubViewport` + `Camera3D` 3D engine with triplanar normal-mapped walls, wet reflective marble/concrete floors (Stages 1 & 5), `MultiMeshInstance3D` ceiling beams, `OccluderInstance3D` portal culling, stage-color-scripted `WorldEnvironment` exponential fog, flickering `OmniLight3D` lamps, `SpotLight3D` camcorder IR illuminator, swaying lanterns, `CPUParticles3D` rain/dust/ash, and animated 4-frame `Sprite3D` threats.
- **12 Blender PBR `.glb` 3D Assets (`assets/models/`, `tools/build_3d_assets.py`)**: `menara_arch`, `locker_cabinet` (hinged `Door`), `exit_double_door`, `clock_gear_assembly` (rotating `GearMain`/`GearSub`), `camcorder_viewmodel`, `exhibition_vitrine`, `cafe_furniture`, `tunnel_cell_bars`, `foundation_formwork`, `battery_pack`, `ceiling_lantern`, and `evidence_props`.
- **Art Derivatives Pipeline (`tools/build_art_derivatives.gd`)**: 5 Sobel normal maps (`*_n.png`), 24 single-item cropped front/reverse evidence plates, and 5 4-frame animated threat sprite strips (`strip_*.png`).
- **Typography & Unified UI Theme (`scripts/ui_theme.gd`, `assets/fonts/`)**: Bundled `header_sans.ttf`, `body_sans.ttf`, `hud_mono.ttf`, and `archive_serif.ttf` with keyboard/gamepad prompt auto-swapping and 3 colorblind HUD palettes (`Phosphor Green`, `MIL-SPEC White`, `High-Contrast Amber`).
- **Diegetic Camcorder Telemetry & Photo Album (`scripts/viewfinder.gd`, `scripts/camcorder_overlay.gd`)**: Contracting AF lock brackets + servo chirp, scroll-wheel optical zoom (`1.0x–3.2x`), pulsing `LOW BATTERY` banner & tape-eject static at `0%`, 6-bar EMF proximity meter, °C cold-spot thermometer, real viewport-cropped Polaroid thumbnails, 2-slot FIFO toast stack, 90 ms shutter negative freeze, and closed-caption subtitle bar.
- **Corkboard Case File & 3D Rotating Item Inspection (`scripts/case_file.gd`, `scripts/item_inspection.gd`)**: Tabbed Evidence Corkboard (with red-string relationship graph) + Photo Contact Sheet; interactive mouse-orbiting 3D `.glb` prop viewer, scroll zoom, and `[F]` reverse-side archival note flip.
- **Stealth, Controls, Menus, Autosave & Spatial Audio**: Fog-of-war minimap, `Z / C` corner peek lean, locker louver peephole slats + `Shift` breath-hold stamina, sprint breathing vignette, Stage 1 onboarding tip, Stage 6 cornerstone alignment stencil, authored `title_logo.png` + animated rain/clock title FX, staggered Persona 3 button animations, unlockable `CHAPTER ARCHIVE` wing select, Ken Burns cutscenes, speaker portrait busts in dialogue, letterboxed stage banner, ending rank stamp slam, 5th `CONTROLS` keybind remapping tab, `STORY / NORMAL / NIGHTMARE` difficulty scaling, slot `0` autosave + stage thumbnails + overwrite/delete confirmation modal, 0.8 s BGM crossfade, Stage 3 puzzle chimes, doorway/caught transition flashes, and auto-pause on focus loss.
- **Expanded Verification Suite (`tests/run_tests.gd`)**: Grew automated coverage from 212 to **225 checks** validating all 12 `.glb` models, 4 fonts, `UITheme`, 5 normal maps, crops, animated strips, difficulty scaling, and autosave round-trips.

### Changed
- Upgraded `shaders/vhs_outlast.gdshader` with barrel lens distortion, oval IR LED cone, edge chromatic aberration, bottom-edge VHS head-switching jitter, tape dropout bars, HUD palette uniforms, shutter freeze, and chase heartbeat crimson rim.
- Upgraded `scripts/corridor.gd` with Moorish overhead arch spandrels, dual-layer ground mist, animated portrait blood drips + player-tracking eyes, `sh_armour_lunge_jumpscare.png` lunge composite, and clean-dodge tracking.
- Updated `README.md` and `screenshots/` with live v2.0 native 3D captures and added `ideas/100-improvements-v2.md`.

### Fixed
- Eliminated dual fighting 3D renderers, opaque concept posters rendered as in-world billboards, broken `.ogg` audio sample paths in `sfx.gd`, mouse-capture/pause traps, title-screen camcorder input leaks, mouse-recapture photo misfires, unapplied BGM/SE/grain/render-scale sliders, and `autonomous_player.gd` / `capture.gd` harness defects.

---

## [1.2.0] - 2026-11-29
- Integrated 42 authored visual art assets (`assets/art/`) covering Menara Sultan Abdul Samad key art, architecture, characters, items, cutscenes, textures, Silent Hill, Outlast, and UI reference sheets (`PR #20`).

## [1.0.0] - 2026-11-29
- Initial complete 6-stage prototype with camcorder night vision, threat AI, hiding spots, noise bus, Stage 3 photo puzzle, inter-stage corridors, case file, procedural PCM audio synthesis, rankings, and 3 endings (`PR #18`, `PR #19`).
