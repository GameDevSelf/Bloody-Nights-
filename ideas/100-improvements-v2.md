# Bloody Nights — 100 Concrete Improvements (UI, UX, Art Style & 3D Assets)

> [!IMPORTANT]
> Every item below targets the actual **Bloody Nights** architecture ([first_person_view.gd](../scripts/first_person_view.gd), [camcorder_overlay.gd](../scripts/camcorder_overlay.gd), [screens.gd](../scripts/screens.gd), [corridor.gd](../scripts/corridor.gd), [vhs_outlast.gdshader](../shaders/vhs_outlast.gdshader), [stage_data.gd](../scripts/stage_data.gd)) and the **Menara Sultan Abdul Samad (10:13 PM / 25th Hour)** aesthetic pillars: **Persona 3 Reload** kinetic UI, **Outlast** camcorder telemetry, **Silent Hill** Otherworld decay, and **TOEM** photo-journalism loops.

---

## Pillar 1: UI Architecture & Diegetic HUD (1–25)

1. **Custom Horror & Editorial Typography System**: Replace `ThemeDB.fallback_font` across `first_person_view.gd`, `viewfinder.gd`, `screens.gd`, and `dialogue.gd` with three purposeful `.ttf/.otf` font roles: a sharp condensed geometric sans (Persona 3 headers), a monospaced VCR/LCD typeface (Outlast camcorder OSD), and a distressed serif (Silent Hill archival notes).
2. **Unified Godot `.tres` Theme Resource**: Consolidate repeated inline `StyleBoxFlat` overrides in `screens.gd`, `pause_menu.gd`, `settings_menu.gd`, and `save_screen.gd` into a single `res://assets/ui/bloody_nights_theme.tres` with consistent hover, pressed, disabled, and focus rings.
3. **Persona 3 Kinetic Menu Slide-In Choreography**: Animate the 7 dashboard buttons in `screens.gd` with staggered 35 ms `Tween` slide-ins (`TRANS_EXPO`, `EASE_OUT`) and skewed highlight bars that snap aggressively on hover/selection.
4. **Live Animated Title Backdrop**: Layer slow-drifting rain streaks, faint clock-hand ticks stuck trembling at `10:13`, and subtle red lightning flashes behind `title_backdrop.png` on the title dashboard.
5. **Authored Title Logo Treatment**: Render `assets/art/key_art/title_logo.png` with clean alpha-compositing in place of the plain text `"BLOODY NIGHTS"` `Label` in `screens.gd`.
6. **True Outlast Viewfinder Focus-Box Locking**: Animate the four corner focus brackets in `viewfinder.gd` so they smoothly contract and turn amber-green with an audible autofocus servo whirr when an uncaptured anomaly enters `PhotoRules.FRAME_RADIUS`.
7. **Functional Camcorder Optical Zoom (`W ---- T`)**: Wire the scroll wheel (and `+`/`-`) to smoothly adjust `FOV` between `1.15` (wide) and `0.55` (telephoto) while moving the `W ---- T` indicator bar in `viewfinder.gd` dynamically.
8. **Diegetic Battery Voltage & Low-Power Warning Banner**: Below `20%` battery, show a pulsing `LOW BATTERY — REPLACE CELL` amber bar with subtle LCD dimming, and at `0%` play a brief tape-eject static burst before dropping the camcorder.
9. **TOEM Real-Thumbnail Polaroid Snap Cards**: Replace the solid green `ColorRect` inside `_card` (`camcorder_overlay.gd:81`) with an actual captured crop of `get_viewport().get_texture().get_image()` frozen at the moment of the shutter flash.
10. **Persistent Photo Album / Contact Sheet Sub-Screen**: Store snapped thumbnails in memory (and save metadata per slot) so opening `Tab` lets players flip between the 9-slot **Case File** and a **Contact Sheet** of their actual photographs.
11. **Evidence Board Red-String Relationship Graph**: Upgrade `case_file.gd` into an investigative corkboard view connecting the 9 evidence items (`crew_photo`, `capsule`, `torn_log`, `night_worker_belongings`, `clock_mechanism`, `cell_register`, `verdict_recording`, `official_signature`, `original_photo`) to the two erased workers and The Official.
12. **Character Portrait Busts in Persona 3 Dialogue**: Display cropped portrait frames (`art_char_caretaker`, `art_char_player`, `art_char_official`) on the left edge of `dialogue.gd`'s skewed cobalt box with speaker-specific border colors and subtle slide-in entrances.
13. **Stage Card Cinema Banner**: Replace the raw top-center `Label` in `screens.gd:_build_stage_card()` with a letterboxed horizontal crimson/teal rule, stage number watermark (`STAGE 01`), and typewriter subtitle reveal positioned cleanly clear of the exit compass.
14. **Real-Time Threat Proximity Audio Meter**: Add a tiny 6-bar vertical decibel/EMF meter on the left edge of `viewfinder.gd` that spikes into red as `CameraState.proximity` rises, giving deaf/hard-of-hearing players visual tension cues.
15. **Cold Spot Thermometer / Frost Readout**: When entering `ColdRules` zones in Stages 2 and 4, drop a diegetic camcorder sensor readout from `27.4°C` down to `4.1°C` alongside the frosted lens rim (`overlay_sh_frost`).
16. **Keybind Remapping Tab in Settings Menu**: Add a 5th `CONTROLS` tab to `settings_menu.gd` that binds `InputMap` actions (`move_up`, `camera_raise`, `photo`, `interact`, `case_file`) and persists custom keys in `ConfigMgr`.
17. **Save Slot Stage Thumbnail Previews**: Render the corresponding architectural art (`cutscene_intro`, `cutscene_hall`, `cutscene_exhibition`, `cutscene_clock`, `cutscene_tunnel`, `cutscene_sealed`) as a left-side thumbnail inside each of the 4 cards in `save_screen.gd`.
18. **Save/Load Overwrite & Delete Confirmation Modal**: Wire `_confirm_dialog` (currently declared unused at `save_screen.gd:16`) as a styled custom dark-panel confirmation modal before overwriting an existing save slot or deleting a file.
19. **Item Inspection 360° Zoom & Flip Toggle**: Allow players inside `item_inspection.gd` to zoom (`Mouse Wheel`) and flip evidence documents (`F` key) to read handwritten back-of-photo notes and redacted stamps.
20. **Ending Screen Rank Stamp Animation**: Animate the final `S / A / B / C / D` rank in `screens.gd:_build_ending_ui()` as a heavy vermilion ink-stamp slam with particle dust and a breakdown table (Time, Photos Hit/Miss, Times Caught, Corridor Ghosts).
21. **Non-Blocking Objective Toast Queue**: Replace single-overwrite `_message` in `camcorder_overlay.gd` with a clean 2-item FIFO toast stack so picking up a battery right after taking a photo never hides the evidence lore note.
22. **Responsive Aspect-Ratio Safe Margins**: Replace remaining fixed pixel offsets in `screens.gd` (`left_box.position = Vector2(80, 110)`) with proportional anchor-based margins so `16:9`, `16:10` (Steam Deck / laptops), and `21:9` ultrawide viewports stay balanced.
23. **Colorblind & High-Contrast HUD Presets**: Add a `HUD Palette` option in `settings_menu.gd` switching camcorder night-vision UI between Classic Phosphor Green, White Phosphor (MIL-SPEC), and High-Contrast Amber.
24. **Gamepad Icon Auto-Swapping**: Detect the last active input device (`InputEventJoypadButton` vs `InputEventKey`) and dynamically swap inline prompts (`[Q]` -> `[LT]`, `[SPACE]` -> `[RT]`, `[E]` -> `[A]`, `[TAB]` -> `[BACK]`).
25. **Subtitles & Sound Captioning Overlay**: Add an optional closed-caption bar at the bottom of the screen for non-verbal audio cues (`[HEAVY FOOTSTEPS — RIGHT]`, `[CLOCK BELL TOLLS]`, `[GLASS SHATTERS BEHIND YOU]`).

---

## Pillar 2: UX, Controls, Stealth & Investigation Flow (26–50)

26. **Diegetic Minimap Fog-of-War Discovery**: Reveal walls and rooms on the `first_person_view.gd` minimap progressively as the player explores them, rather than showing unvisited rooms behind solid walls.
27. **View-Angle Cone Gating on Photography (Optional Realism Mode)**: Add a soft center-cone check (while preserving a generous assist radius so play feels responsive) plus a crosshair tick indicator showing *which* subject will be captured before pressing `Space`.
28. **Stage 1 Interactive Onboarding Beat**: Turn Stage 1 Courtyard into a frictionless 45-second micro-tutorial with contextual one-time prompts: raise camcorder -> snap security log -> collect battery -> test hiding locker -> enter Main Hall.
29. **Locker Interior Peephole View**: While `player.is_hiding` is `true`, render horizontal rusted locker louver slats across the viewport so the player peers through narrow slits at passing threats while holding their breath.
30. **Breath-Hold / Panic Heartbeat Mechanic**: While hiding with a threat within `90 px`, allow holding `Shift` to quiet breathing (steadying screen sway and reducing `SEARCH_FIND_RANGE`) at the cost of a short stamina bar.
31. **Camcorder Raise/Lower Transition Animation**: Add a `0.18 s` vertical lift tween with a soft lens-cap click and brief autofocus blur when toggling `CameraState.raised` instead of an instant hard cut.
32. **Quick-Peek Lean (`Z`/`C` or `Q`/`E` contextual)**: Let players lean slightly left/right around Stage 2/4/5 corridor corners to scout The Official's patrol route without stepping into its sight cone.
33. **Spatialized 3D Threat Audio Panning**: Compute stereo pan (`sin(angle_to_threat)`) and distance attenuation for threat footsteps, whispering `voices`, and metallic drags so players can track enemies by ear even with the camcorder lowered.
34. **Clear Threat Telegraphing & Chase Music Crossfade**: Add a 0.35 s visual eye-glint + sharp violin sting when a threat transitions `PATROL -> CHASE`, and crossfade `sp_lost` <-> `sp_horroraction` smoothly over `0.8 s` instead of abrupt stream swaps in `sfx.gd`.
35. **Stamina & Exhaustion Feedback for Sprinting**: Pair `Shift` running with subtle peripheral breathing vignette and footsteps scaling, plus a brief recovery cadence so running feels physical and tense rather than binary speed switching.
36. **Doorway Interaction & Transition Wipe**: Instead of teleporting abruptly when touching `data.exit`, display `[E] OPEN: <STAGE NAME>` (or smooth walk-through) followed by a 0.4 s black shutter wipe and heavy timber door latch sound.
37. **Stage 3 Puzzle Diegetic Audio-Visual Feedback**: Play distinct pitched chime tones when photographing frames `III`, `I`, and `II` in sequence, and flash a faint gold hairline fracture connecting the three portraits when solved.
38. **Smart Checkpoint & Auto-Save on Stage Entry**: Automatically write to a dedicated `AUTOSAVE` slot whenever entering a new stage or solving the Stage 3 puzzle so players never lose 20 minutes of progress if they close the window.
39. **Caught Recovery Transition (No Instant Snap)**: Replace the instant `_on_caught()` position teleport with a 0.9 s jumpscare lunge flash, VHS tape-rewind static effect, and brief heartbeat recovery at the checkpoint.
40. **Corridor Pacing & Sidestep Dodge Payoff**: Reward dodging falling vases and stepping around lunging samurai armour in `corridor.gd` with bonus rank score (`No-Hit Corridor` bonus) and subtle controller/camera rumble.
41. **Interactive Stage 6 Finale Framing Alignment**: Make recreating `original_photo` in Stage 6 require aligning a translucent ghost viewfinder stencil over the sealed cornerstone before snapping the shutter.
42. **In-Game Case Hint System (Anti-Softlock)**: If the player reaches a stage exit with uncollected key evidence in that stage, show a subtle optional warning (`1 UNDOCUMENTED ANOMALY REMAINS IN THIS WING — PROCEED ANYWAY?`).
43. **Battery Conservation Tactile Feedback**: Briefly pulse the camcorder battery icon when `ProximityRules.drain_multiplier` accelerates near a threat so players immediately notice their power draining faster.
44. **Head-Bob & FOV Accessibility Sliders**: Expose `Head Bob Intensity (0%–100%)` and `Field of View (60°–90°)` in `settings_menu.gd` to eliminate motion sickness for sensitive players.
45. **Consistent Mouse Capture Lifecycle**: Automatically release mouse capture on `NOTIFICATION_APPLICATION_FOCUS_OUT` (Alt+Tab) and auto-pause the game so threats never kill a player who switched desktop windows.
46. **One-Button Quick-Switch Between Lowered & Snap**: Allow holding `Right-Click` to aim and pressing `Left-Click` to snap in Hold Mode without fighting between toggle/hold ergonomics.
47. **Context-Sensitive Cursor Glow on Hoverable UI**: Add crisp hover sound attenuation (cooldown `40 ms`) and visual focus arrows on all sub-menus (`Dossier`, `Records`, `Controls`, `PauseMenu`, `SettingsMenu`).
48. **Post-Photo Evidence Auto-Dismiss Option**: Let returning/speedrun players toggle `Auto-Inspect New Evidence` off in `Game System` settings so `item_inspection.gd` doesn't interrupt Stage 5/6 chases.
49. **Stage Select / Chapter Replay After First Clear**: Unlock a `CHAPTER ARCHIVE` dashboard option after seeing any ending so players can hunt missing evidence for `Break the Cycle` and `S` Rank without replaying Stage 1.
50. **Telemetry-Backed Difficulty Modes**: Wire the `difficulty` field already defined in `ConfigMgr.defaults` (`STORY`, `NORMAL`, `NIGHTMARE`) to scale battery drain (`0.6× / 1.0× / 1.4×`), threat sight range, and checkpoint generosity.

---

## Pillar 3: Art Direction, Shaders & Colonial Horror Atmosphere (51–75)

51. **Authentic Menara Sultan Abdul Samad Architectural Identity**: Differentiate all 6 stages visually around real Kuala Lumpur colonial Moorish motifs—horseshoe arches, red-and-white banded brickwork, copper onion domes, teak veranda shutters, brass clockwork, and damp masonry tunnels.
52. **Otherworld Decay Transition Shader (`10:13 PM` Shift)**: Author a world-space dissolve shader that peels clean colonial white plaster into rust, mold, and exposed blood-red brick dynamically as threats approach or when crossing into Stage 4–6.
53. **True Textured Floor & Ceiling Raycasting / Shader Plane**: Upgrade `first_person_view.gd`'s banded gradient ceiling/floor with a single screen-space `CanvasItem` perspective plane shader sampling `tex_floor_veranda_marble.png` and coffered dark timber ceiling tiles at full 60 FPS on the GPU.
54. **Hand-Painted Transparent Threat Sprite Sheets (4-Frame Walk + Idle + Lunge)**: Replace single static procedural sprites with `256×256` alpha-cutout painted sprite sheets generated directly from the authored designs (`threat_the_official.png`, `threat_foundation_worker.png`, `threat_night_worker.png`, `threat_tunnel_voices.png`, `entity_corridor_phantom.png`) with 4-frame gait cycles and directional facing (front/side/back).
55. **Directional Billboard Specular & Rim Lighting**: Add a subtle rim-light pass on billboards in camcorder mode so entities catch the IR illuminator beam sharply on their foreground edges against pitch-black hallways.
56. **Physical IR Flashlight Cone in `vhs_outlast.gdshader`**: Shape the night-vision brightness falloff into a realistic oval IR LED emitter cone with slight lens chromatic aberration (`R/G/B` channel shift at screen edges) and center hot-spot bloom.
57. **VHS Head-Switching Noise & Tracking Bars**: Enhance `vhs_outlast.gdshader` with realistic bottom-edge VHS head-switching jitter (4 px horizontal tear strip), occasional white magnetic dropouts, and tape-wear horizontal tracking bands when `proximity_glitch > 0.4`.
58. **Barrel Lens Distortion & Camcorder Dust Specks**: Add subtle `2%` optical pincushion/barrel curvature and faint static lens dust/scratches visible only when bright lights or camera flashes hit the lens.
59. **Stage-Specific Color Scripting**: Give each stage a signature grading LUT/palette:
    - Stage 1 (Courtyard): Indigo monsoon dusk + warm sodium streetlamp glow
    - Stage 2 (Veranda & Cafe): Sickly fluorescent amber + damp teal shadow
    - Stage 3 (Exhibition Halls): Archival sepia + dried vermilion lacquer
    - Stage 4 (Clock Tower): Tarnished bronze + cold moonlight shafts
    - Stage 5 (Holding Cells): Sodium-vapor sulfur + wet slate concrete
    - Stage 6 (Foundation): Deep blood rust + ash-white spotlight contrast
60. **Atmospheric Dust Motes & Monsoon Rain Particles**: Add a `GPUParticles2D` (or lightweight shader particle layer) rendering drifting dust motes in Stage 3–4, rain streaks outside Stage 1 courtyard arches, and floating ash in Stage 6.
61. **Flickering Corridor Ceiling Lamps**: Synchronize periodic lamp flicker dips in Stages 2 and 5 with faint ballast buzz audio (`SoundSynth`) and momentary darkness spikes.
62. **Shadow-Cast Wall Pillars & Archway Silhouettes**: Render dark overhead Moorish arch cut-outs at periodic corridor intervals in `first_person_view.gd` / `corridor.gd` to break up long rectangular tunnels into dramatic framed vignettes.
63. **Blood-Drip & Portrait-Eye Animation in Corridors**: Animate slow vertical specular drips on `portrait_king_s.png` / `portrait_queen_s.png` and subtly track the player's horizontal `px` offset with the painted eyes in `corridor.gd`.
64. **Corridor Jumpscare Climax Art Integration**: Composite `assets/art/silent_hill/sh_armour_lunge_jumpscare.png` into `corridor.gd`'s `S.LUNGE` and `S.HIT` states with rapid zoom-shake and red flash inversion.
65. **Curated Evidence Close-Up Art Cropping**: Split the 4 multi-item evidence contact sheets (`evidence_sheet_foundation.png`, `evidence_sheet_clock_tower.png`, `evidence_sheet_tunnel_cells.png`, `props_and_camcorder.png`) into dedicated `AtlasTexture` crops per evidence ID in `item_inspection.gd` so inspecting `capsule` shows only the bronze capsule rather than the whole sheet.
66. **Photographic Shutter Afterimage Freeze**: On taking a photo, hold a `90 ms` desaturated negative/sepia freeze-frame flash before fading back to live night-vision, reinforcing the camera's physical shutter mechanism.
67. **Diegetic Wall Markings & Environmental Storytelling Decals**: Project archival stencils (`"SECTOR B — 1974"`, `"10:13"`, scratched tally marks, peeling warning posters) onto specific wall segments in Stages 2–6.
68. **Dynamic Floor Reflections in Wet Corridors**: In Stage 1 (rain-slicked courtyard) and Stage 5 (flooded basement tunnel), mirror billboards vertically at `18%` alpha with horizontal ripple distortion on the lower floor band.
69. **Silent Hill Volumetric Fog Drift**: Layer two scrolling simplex-noise fog sheets at parallax depths over the horizon band so hallways feel choked with shifting humid Kuala Lumpur night mist.
70. **Diegetic Camcorder Model in Lower-Right Corner**: Render a subtle dark silhouette of the camcorder's handgrip/LCD edge when transitioning up/down, grounding the camera as a physical 1990s/2000s handheld unit.
71. **Unique Visual Signatures for All 4 Threat Archetypes**:
    - *The Official*: Crisp colonial crimson coat, cracked porcelain mask, stiff gliding posture.
    - *Foundation Worker*: Concrete-encrusted silhouette trailing falling plaster dust particles.
    - *Night Worker*: Swinging amber brass lantern casting a real warm glow radius even when camcorder is lowered.
    - *Tunnel Voices*: Translucent acoustic wave rings + floating whispered typography fragments along walls.
72. **Tinted Vignette & Heartbeat Pulse Grading**: Modulate peripheral crimson desaturation rhythmically with `_heart` BPM during chases so visual panic locks to the heartbeat audio.
73. **Consistent Anti-Aliased Texture Filtering Strategy**: Enable `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` on authored paintings/wall textures (`assets/art/`) to eliminate shimmering Moiré noise on distant walls, while keeping sharp filtering on crisp UI icons.
74. **Cutscene Ken Burns Camera Motion**: Add slow `1.0 -> 1.06` zoom and subtle horizontal pan tweens to every slide in `screens.gd` (Prologue) and `cutscene.gd` (Endings) so still illustrations feel cinematic and alive.
75. **Unify Art Style Palette Across Legacy & New Assets**: Retouch or replace legacy assets (`palace_hall.png`, `portrait_king.png`, `armour_s_trans.png`, `vase_s_trans.png`) with consistent muted Malaysian colonial grime palettes matching the 42 new `assets/art/` plates.

---

## Pillar 4: 3D Assets, True Godot 3D Pipeline & Environment Architecture (76–100)

```mermaid
flowchart LR
    A["Current: 2D CanvasItem Raycaster\n(first_person_view.gd)"] --> B["StageData 2D Grid & Bounds\n(Single Source of Truth)"]
    B --> C["Hybrid Procedural 3D Builder\n(Node3D + MultiMesh / CSG)"]
    C --> D["Modular Menara glTF Kit\n(Arches, Columns, Doors, Clocks)"]
    D --> E["GL Compatibility Lighting\n(OmniLight3D, SpotLight3D IR, Fog)"]
    E --> F["World-Space 3D SubViewport\n+ Outlast VHS Post-Process Shader"]
```

76. **Migrate Stage Rendering to Native Godot 4 `Node3D` (`SubViewport` + `Camera3D`)**: Keep `StageData` (`scripts/stage_data.gd`) as the pure 2D logical layout so all 212 headless unit tests stay green, while extruding walls, floors, and ceilings into real `MeshInstance3D` geometry rendered by a `Camera3D` in `gl_compatibility`.
77. **Modular Menara Sultan Abdul Samad `.glb` Architectural Kit**: Author a reusable 2 m × 3.5 m modular glTF 2.0 tile kit in Blender:
    - Red-brick colonial wall bay with dado rail
    - Horseshoe Moorish archway opening (`Veranda` & `Courtyard`)
    - Recessed wooden louvered colonial window shutters
    - Fluted masonry corner pilasters & ceiling cornices
78. **Shared Architectural Trim Sheet (2048×2048 PBR)**: Pack brickwork, carved teak trim, weathered plaster, rusted iron grates, brass hardware, and stone plinths into two shared trim sheets (`albedo`, `normal`, `roughness/metallic/AO` ORM packed) to keep draw calls minimal under `gl_compatibility`.
79. **Hero 3D Landmark: Clock Tower Gear Chamber (Stage 4)**: Model an animated rotating 3D bronze escapement gear assembly, hanging counterweights, iron spiral catwalk, and backlit translucent clock face jammed at `10:13` with moonlight shafts.
80. **Hero 3D Prop: Vintage MiniDV Camcorder Viewmodel**: Build a low-poly (`~1,200 tris`) 3D handheld camcorder mesh attached to `Camera3D` that raises smoothly to the eye with a glowing red tally LED and articulated flip-out LCD screen.
81. **Hero 3D Hiding Lockers with Animated Doors**: Replace billboard lockers with real 3D steel locker cabinets featuring hinged doors (`AnimationPlayer`) that swing open when pressing `E` and expose modeled interior vents you peer through.
82. **3D Moorish Arched Double Doors for Stage Exits**: Model ornate teak double doors with brass ring handles, transom fanlights, and a warm volumetric light spill underneath so exits read unmistakably as architectural thresholds.
83. **3D Exhibition Hall Display Cases & Pedestals (Stage 3)**: Replace floating Stage 3 frames with glass museum vitrines, brass stanchions with velvet ropes, and spotlight-lit wall-mounted portraits bearing carved Roman numeral plaques (`I`, `II`, `III`).
84. **3D Cafe Furniture & Clutter Set (Stage 2)**: Author low-poly colonial kopitiam/archive cafe props—marble-topped bistro tables, bentwood chairs (some overturned), chipped porcelain cups, and a closed brass service counter.
85. **3D Underground Holding Cell Bars & Tunnel Pipes (Stage 5)**: Build modular rusted iron cell gates, dripping cast-iron ceiling pipes, concrete floor drainage grates, and flickering caged bulkhead lights.
86. **3D Sealed Foundation Cornerstone & Formwork (Stage 6)**: Model timber concrete-pouring formwork, exposed rusted rebar cages, stacked archive crates, and the hollow cornerstone niche where the original 1974 photograph is recreated.
87. **3D Interactive Evidence Meshes for `item_inspection.gd`**: Render actual rotating 3D `.glb` evidence props (brass time capsule, jammed bronze clock gear, microcassette tape, vermilion *inkan* seal, kerosene lamp) inside a dedicated `SubViewport` in `item_inspection.gd` with mouse-drag orbit rotation!
88. **3D Collectible Battery Packs with Emissive Charge Strip**: Replace flat battery billboards with small 3D camcorder NP-F battery bricks lying on floors/tables with a faint pulsing amber/green indicator LED.
89. **Real `SpotLight3D` Camcorder IR Illuminator**: Attach a `SpotLight3D` (`spot_range = 18.0`, `spot_angle = 36°`, cool green-white tint) to `Camera3D` that switches on only when `CameraState.raised == true`, casting real inverse-square illumination across normal-mapped walls.
90. **True 3D Volumetric Distance Fog (`Environment` Fog)**: Configure `WorldEnvironment` exponential depth fog per stage (`fog_density` scaling with `StageData` zone darkness `0 / 1 / 2`) so pitch-black rooms genuinely swallow corridor depth.
91. **PS1 / Silent Hill Vertex-Lit & Normal-Map Horror Materials**: Use crisp normal maps (`tex_wall_bloody_brick_n.png`, `tex_sh_corroded_concrete_n.png`) and roughness maps (damp specular water streaks vs matte dry plaster) so the IR light reveals tactile grime.
92. **3D Ceiling Beam Grids, Hanging Lanterns & Chandeliers**: Populate stage ceilings with swaying colonial wrought-iron lanterns (`AnimationPlayer` gentle pendulum sway) and exposed timber trusses so looking slightly up feels claustrophobic and architectural.
93. **3D Decals for Blood Trails, Footprints & Peeling Plaster**: Place `Decal` nodes (or offset alpha quads for `gl_compatibility`) along patrol paths and near evidence anomalies to guide player eye-lines organically without heavy HUD arrows.
94. **Hybrid 3D Animated Threat Rigs (or 8-Angle Sprite3D Billboards)**: Upgrade The Official, Foundation Worker, and Night Worker either to rigged low-poly PS2/Silent Hill 2-style 3D skeletal meshes (`~2,500 tris`, cloth coattails, Mixamo/hand-keyed walk/chase/search animations) OR 8-directional `Sprite3D` billboards with baked normal maps so they react to 3D lighting!
95. **3D Corridor Transition Scene Replacement**: Rebuild `corridor.gd` as a native 3D hallway using the modular arch kit, 3D porcelain vases with real rigid-body shatter pieces, swinging lantern physics, and a full 3D samurai armour lunge animation.
96. **Baked `LightmapGI` + Dynamic Shadow Budget**: Bake static ambient occlusion and moody indirect colonial moonlight into lightmaps for all 6 stages, reserving dynamic shadows strictly for the player's IR `SpotLight3D` and the Night Worker's lantern to lock `60 FPS` on integrated AMD/Intel GPUs.
97. **`MultiMeshInstance3D` Instancing for Repeated Props**: Batch repeated pillars, wall molding, floor tiles, ceiling pipes, and debris rubble via `MultiMeshInstance3D` to keep total draw calls under `80` per frame.
98. **Occluder3D Portal Culling Between Stage Wings**: Place `OccluderInstance3D` quads inside every `StageData` interior partition wall so unseen rooms, props, and particle systems behind walls are culled cleanly before rasterization.
99. **LOD & Texture Compression Pipeline (`.ctex` / VRAM Budgeting)**: Configure `Basis Universal` / `VRAM Compressed` import presets with mipmaps and 2-tier LODs (`LOD0` < 12 m, `LOD1` >= 12 m) for hero 3D props so total VRAM stays under `350 MB` for instant stage transitions.
100. **Automated 3D Asset & Scene Validation Harness**: Extend `tests/run_tests.gd` with a glTF/mesh asset check verifying every referenced `.glb` loads cleanly, has valid collision/bounds within `StageData.bounds`, maintains triangle/draw-call budgets, and renders non-blank frames under `tools/capture.tscn`.
