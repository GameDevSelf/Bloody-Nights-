# Game Design References & Cross-Matrix

This document catalogues the foundational reference materials, URLs, media links, and design tropes for **Bloody Nights**, mapping each reference to its direct implementation in code, systems, and UI architecture.

---

## 1. Primary References & Source URLs

### A. TOEM: A Photo Adventure
- **TV Tropes**: [TOEM on TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/VideoGame/Toem)
- **Game UI Database**: [TOEM UI ID #1731](https://www.gameuidatabase.com/gameData.php?id=1731)
- **Role in Bloody Nights**: Core photography game loop, compendium/album collecting, viewfinder feedback, and objective verification.

### B. Persona 3 / Persona 3 Reload
- **Megami Tensei Wiki**: [Persona 3 Reload Wiki](https://megamitensei.fandom.com/wiki/Persona_3_Reload)
- **Game UI Database**: [Persona 3 Reload UI ID #1884](https://www.gameuidatabase.com/gameData.php?id=1884)
- **Role in Bloody Nights**: Stylized graphic UI/UX, sharp skewed text boxes, stark high-contrast typography, two-tone color identity, and the "Hidden Hour" concept (10:13 PM anomaly vs Dark Hour).

### C. Silent Hill
- **Silent Hill Wiki**: [Silent Hill Fandom Wiki](https://silenthill.fandom.com/wiki/Silent_Hill_Wiki)
- **Game UI Database**: [Silent Hill UI ID #2188](https://www.gameuidatabase.com/gameData.php?id=2188)
- **Role in Bloody Nights**: First-person transition corridors, atmospheric decay, flashlight vignette, grime/rust shaders, disorienting soundscapes, and Japanese traditional elements (tatami, shoji lattices, sliding vases, living samurai armour).

### D. Outlast
- **Outlast Wiki**: [Outlast Fandom Wiki](https://outlast.fandom.com/wiki/Outlast_Wiki)
- **Role in Bloody Nights**: Night-vision camcorder HUD, battery economy, inability to attack (run or hide only), pitch-black navigation, breathing/sound-driven proximity alerts, and camcorder-only spectral anomalies.

---

## 2. TOEM Tropes & Bloody Nights Adaptation Matrix

From the TV Tropes breakdown of TOEM:

| TOEM Trope | Definition / Original Usage | Bloody Nights Horror Adaptation | Code Implementation |
|---|---|---|---|
| **First-Person Snapshooter** | Progress is made by taking photos of people, animals, and objects from a camera view. | The core mechanic: player uses camcorder mode (`Q`) to frame and snap anomalies (`Space`) that reveal erased history. | `scripts/photographer.gd`, `scripts/photo_rules.gd` |
| **Gotta Catch Them All / Stampbook** | Collect stamps on community cards by completing photography tasks to unlock new bus stations. | 9 Key Evidence items needed to break the cycle. Areas require specific anomaly captures to unlock next stage exits. Case file tracks 9 slots. | `scripts/evidence.gd`, `scripts/case_file.gd` |
| **Monster Compendium** | Photo album tracks photographed creatures, wild animals, and pets. | Case file + Album counter `[CAM] n/9` tracks documented anomalies, figures, and artifacts with evidence cards. | `scripts/camcorder_overlay.gd`, `scripts/evidence.gd` |
| **Deliberately Monochrome & Splash of Color** | Black & white hand-drawn world; colorful aurora appears solely at the peak when TOEM activates. | Monochrome / desaturated teal night-vision and fog; stark blood-red accents (`#c01818`) flare exclusively during threats, chaser eyes, and shock frames. | `shaders/night_vision.gdshader`, `scripts/corridor.gd` |
| **Ambiguous Gender / Blank Slate** | Unnamed, ungendered protagonist on a personal journey. | Anonymous freelance documentation photographer. No backstory or name; purely a lens uncovering erased history. | `ideas/story-and-endings.md`, `scripts/story_rules.gd` |
| **Post-End Game / Objective Hunting** | Post-credits quests and compendium entries left to photograph. | Missing evidence prompts vague hints in ending 3 ("The Official Record"), pushing the player to replay and complete the archive. | `scripts/ending_rules.gd`, `scripts/main.gd` |
| **Excuse Plot $\rightarrow$ Dark Inversion** | Simple quest to see a mythical mountaintop light. | Simple corporate photography gig that descends into a closed-loop supernatural execution of erased workers. | `scripts/story_rules.gd`, `ideas/story-and-gameplay.md` |

---

## 3. UI / UX Design Specifications

### Persona 3 Graphic Language
- **Dialogue Boxes**: Skewed parallelogram panel container (`skew = Vector2(-0.08, 0.0)`), dark cobalt navy fill (`#081e73f0`), cyan/electric blue border (`#73d9ff`), dynamic character typewriting sound (`SoundSynth.blip(1320.0)`).
- **Speaker Hierarchy**:
  - `ARCHIVIST` (Cyan / `#99f2ff`)
  - `YOU` (Pale Yellow / `#f2f2b3`)
  - `VOICE` / `THE OFFICIAL` (Crimson / `#ff7373`)
- **End-of-Run Rank Screen**: Persona-style letter rating (`S`, `A`, `B`, `C`, `D`) based on evidence discovered, clear times, misses, and caught penalties, saved permanently to user records.

### Outlast Camcorder Layout
- **Upper Left**: Blinking red recording circle + `REC 00:00:00` frame-rate timecode.
- **Upper Right**: Segmented 4-bar battery glyph with contact terminal, turning warning red below 15% charge.
- **Center**: Four corner-bracket focus reticles (`arm = 26px`, `half = (110, 70)`).
- **Left Margin**: `HD`, `AUTO`, `F2.4` technical telemetry stack.
- **Lower Left**: Aperture indicator `F2.8` and Case Evidence tally.
- **Lower Center**: Zoom axis scale `W ──|── T`.
- **Lower Right**: Video stream rate `50Mbps 1920x1080` + TOEM-style `[CAM] n/9` album counter.
- **Post-Snap Polaroid Card**: 4-degree tilted card popping in lower-right displaying `PHOTO 00N: SAVED TO ALBUM` or `NOTHING THERE`.

### Silent Hill First-Person Corridor Experience
- **Perspective**: 2.5D pseudo-3D ray-cast corridor engine rendered natively in Godot CanvasLayer (`scripts/corridor.gd`).
- **Atmospheric Palette**: Dark tatami flooring, shoji screen wall lattices, low-hung lanterns casting localized dynamic falloff light.
- **Psychological Horror Props**:
  - *Samurai Armour*: Statues that turn heads, step toward center-hallway, and illuminate crimson eyes as player approaches.
  - *Ceramic Vases*: Decorative pots that shake, slide across the tatami, and shatter into geometric shards.
  - *Paper Lanterns*: Flickering lanterns that snuff out sequentially, dropping room ambient illumination.
  - *Wall Scrolls*: Painted kanji scrolls whose ink blossoms into glaring eyes and a hollow mouth.
  - *Spectral Figure*: Camcorder-only apparition of a woman in white at $Z=21.0$; vanishes if touched, awards $+20\%$ battery charge if photographed.
  - *Final Lunge*: Total light blackout at $Z=29.0$; armour lunges forward into screen with audio stinger and full-frame blood pulse.

---

## 4. Systems Architecture Mapping

```
                                  +-------------------+
                                  |    Player Loop    |
                                  | (WASD / Shift/ E) |
                                  +---------+---------+
                                            |
                         +------------------+------------------+
                         |                                     |
                [Q] Camcorder Toggle                   [Space] Shutter
                         |                                     |
               +---------v---------+                 +---------v---------+
               |  CameraState.gd   |                 |  Photographer.gd  |
               | - battery drain   |                 | - PhotoRules.gd   |
               | - night vision fx |                 | - NoiseBus.make   |
               +---------+---------+                 +---------+---------+
                         |                                     |
             +-----------v-----------+               +---------v---------+
             | camcorder_overlay.gd  |               |    Evidence.gd    |
             | - Outlast HUD chrome  |               | - 9 Key Items     |
             | - TOEM photo card     |               | - CaseFile screen |
             +-----------------------+               +---------+---------+
                         |                                     |
         +---------------+---------------+                     |
         |                               |                     |
+--------v---------+           +---------v---------+           |
| Silent Hill POV  |           |   Persona 3 UI    |           |
| (corridor.gd)    |           | (dialogue.gd)     |           |
| - Armour / Vases |           | - Skewed Blue Box |           |
| - Lunge Jumpscare|           | - Rank S..D Score |           |
+--------+---------+           +---------+---------+           |
         |                               |                     |
         +---------------+---------------+---------------------+
                         |
               +---------v---------+
               |      Sfx.gd       |
               | (SoundSynth PCM)  |
               | - 16-bit synths   |
               | - heart/drone loop|
               +-------------------+
```

---

## 5. Summary of Asset Policies & Zero External Dependencies

All implementation conforms strictly to clean-room engineering:
- **No external audio files**: All sound effects (shutter, footsteps, heartbeats, glass breaking, stingers, ambience) are procedurally synthesized using mathematical waveform generation (`SoundSynth.gd`).
- **No external 3D meshes**: First-person perspective is projected dynamically via CanvasItem matrix math (`_draw_hall`, `_quad`, `_draw_armour`).
- **No copyright infringement**: All iconography, UI themes, narrative scripts, and shaders are original implementations built according to the functional mechanics and art directions documented above.
