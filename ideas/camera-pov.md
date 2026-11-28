# Camera POV: Camcorder Mode

Status: **decided** (owner chose option 1, camcorder as a mode). Items marked **[Proposed]** are still suggestions.

## Decision
The game has two views. The player switches between them.

| View | Look | Used for |
|---|---|---|
| **Normal view** | 2D Persona 3 + Silent Hill look: flat colour blocks, fog, rust, blood-red accent | Exploring, talking, reading, puzzles |
| **Camcorder view** | Green night-vision viewfinder with grain, vignette and a recording HUD | Seeing anomalies, taking evidence photos, matching old photos |

Why a mode and not always-on: the contrast makes the camera feel dangerous to use, and it keeps the Persona 3 style visible for most of the game. Anomalies, ghosts and evidence only exist in camcorder view.

## What the player sees in camcorder view
- Night-vision green (teal-green, close to the Persona 3 moon green) with heavy grain
- Strong dark vignette: only a circle in the centre is lit
- HUD: red REC dot with running timecode, battery bar, HD and AUTO labels, F2.4, centre focus box
- Bright spots bloom, distance fades to black

## Controls **[Proposed]**
| Action | Input |
|---|---|
| Raise or lower camcorder | Hold or toggle one button |
| Take photo | Confirm button while raised |
| Zoom | Shoulder buttons or mouse wheel |
| Flash | Separate button, costs a charge |
| Move while raised | Allowed, but slower |

## State machine
1. **Lowered:** normal view, no battery drain, anomalies invisible.
2. **Raising:** short transition (about 0.3 s): scanline wipe and a click sound.
3. **Raised:** camcorder view, battery drains, anomalies visible, dread can rise.
4. **Photo:** short freeze frame, flash, saved to the case file if it contains evidence.
5. **Out of battery:** forced back to Lowered. The camcorder stays dead until a battery is found.

## Gameplay rules **[Proposed]**
- **Battery** drains only while raised. Spare batteries are found in the building, which pushes the player to explore.
- **Dread** rises while the camera is up near an anomaly. It drops in lit safe spots. At maximum the screen distorts and the player returns to the last safe point.
- **Zoom and focus** reveal small or distant details, used in the photo-matching puzzle (stage 3 and the finale).
- **Timecode** counts toward 10:13 PM. This ties the HUD to the story.
- **Flash** stuns the figure for a few seconds and costs a charge.
- **Cold spots and footsteps** (stage 2) are audible in normal view, but the source only shows in camcorder view.

## Interaction with other systems
| System | Behaviour |
|---|---|
| Case file | Evidence photos are stored here, grouped "Official record" vs "What the photos show" |
| Fog | Fog thickens in camcorder view and limits the visible circle |
| Lights | The flashlight cone is replaced by the camcorder's own lit circle while raised |
| UI | The Persona-style menus are hidden while raised, and only the camcorder HUD shows |
| Audio | A low electronic whine while raised. Radio static near a threat in both views |

## 2D implementation (Godot)
| Effect | Approach |
|---|---|
| Green tint | Colour-grading shader on a full-screen `CanvasLayer` |
| Grain | Animated noise texture overlay |
| Vignette | Radial darkness shader, tighter as battery drops |
| Flicker, glitch | Short distortion burst when a threat is near |
| HUD | Plain `Control` nodes on a separate `CanvasLayer` |
| Bloom | `WorldEnvironment` glow or a simple blur pass |
| Anomaly visibility | Anomaly nodes on a visibility layer that the camcorder view turns on |

The visibility-layer approach means anomalies cost no extra scene work: they exist in the world and are hidden until the camcorder is raised.

## Palette
Camcorder green stays close to the Persona 3 moon green from the references. Red is reserved for the REC indicator and the threat, so it keeps its meaning.

## MVP scope
1. Raise, lower and photo with the green shader and HUD.
2. Battery drain and a forced lowering at zero.
3. One anomaly type that is visible only in camcorder view.
4. Evidence photo saved to the case file.
Later: zoom, flash, dread meter, glitch effects, batteries as pickups.

## Open questions
1. Toggle or hold to raise the camera?
2. Can the player move while the camcorder is raised, and at what speed?
3. Does taking a photo cost anything besides battery (for example limited photo count)?
