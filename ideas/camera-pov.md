# Camera POV: Camcorder Mode

Status: **decided** (owner chose option 1, camcorder as a mode, and answered the control questions). Items marked **[Proposed]** are still suggestions.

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

## Controls
| Action | Input |
|---|---|
| Raise or lower camcorder | **Hold or toggle**, the player picks in settings (default **[Proposed]**: toggle) |
| Take photo | Confirm button while raised |
| Zoom | Shoulder buttons or mouse wheel **[Proposed]** |
| Flash | Separate button while raised, costs extra battery **[Proposed]** |

## Movement
- **Camera lowered:** the player can **walk and run**.
- **Camera raised:** the player can **move, but only at walking speed**. No running.
- Running while lowered is the escape option. Raising the camera to see in the dark costs speed, so it is a real trade-off.

## State machine
1. **Lowered:** normal view, no battery drain, anomalies invisible.
2. **Raising:** short transition (about 0.3 s): scanline wipe and a click sound.
3. **Raised:** camcorder view, battery drains, anomalies visible, dread can rise.
4. **Photo:** short freeze frame, saved to the case file if it contains evidence. If the flash is on, it lights the shot.
5. **Out of battery:** forced back to Lowered. The camcorder stays dead until a battery is found. In a pitch-black area this leaves the player blind (see Dark areas).

## Dark areas (night vision is required)
Some places are **pitch black** in normal view. The player cannot see the room, the exits or any threat without raising the camcorder, so night vision works like Outlast.

- **Two darkness levels (decided):**
  - **Pitch black:** the player sees nothing without the camcorder. Used for the most dangerous areas.
  - **Faintly dark:** the player can see a little (shapes, doorways, large objects) without the camera. The camcorder adds detail and reveals anomalies. Used for transition areas and early dark rooms.
- **Normal view in a dark area:** pitch black shows only a very small radius around the player so the character is not lost. Faintly dark shows rough shapes. No flashlight in either.
- **Camcorder view in a dark area:** the green night-vision circle shows the room, doors, items and anomalies.
- **Lit areas:** readable without the camera. The camera is only needed for anomalies and evidence.
- **Pressure this creates:** battery drains while the player navigates dark rooms, so dark areas are where the battery limit matters most.
- **Planned placement:** the building changes in stage 5, and the tunnel, holding cells and foundation level are the main dark areas **[Proposed]**. Stages 1 to 3 stay mostly lit, with one short dark corridor to teach the idea **[Proposed]**.
- **Out of battery in the dark:** the player is blind and must move by memory and sound until they find a battery. Keep a battery pickup within reach of each dark section so this never becomes an unwinnable state **[Proposed]**.

## Gameplay rules **[Proposed]**
- **Battery** drains only while raised, and it is the only cost of using the camera. Spare batteries are found in the building, which pushes the player to explore.
- **Dread** rises while the camera is up near an anomaly. It drops in lit safe spots. At maximum the screen distorts and the player returns to the last safe point.
- **Zoom and focus** reveal small or distant details, used in the photo-matching puzzle (stage 3 and the finale).
- **Timecode** counts toward 10:13 PM. This ties the HUD to the story.
- **Flash is a photo tool, not a defence (restored).** It lights a dark scene so a photo captures more detail, such as a faint anomaly in a pitch-black room. It costs extra battery, and the bright burst and sound draw nearby threats **[Proposed]**.
- **No flashlight and no way to stop a threat.** The player can only hide or run. Neither the flash nor photos harm, stun or repel anything.
- **Cold spots and footsteps** (stage 2) are audible in normal view, but the source only shows in camcorder view.

## Interaction with other systems
| System | Behaviour |
|---|---|
| Case file | Evidence photos are stored here, grouped "Official record" vs "What the photos show" |
| Fog | Fog thickens in camcorder view and limits the visible circle |
| Lights | No flashlight. In dark areas the camcorder's night-vision circle is the only light. In lit areas normal lighting applies |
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
| Dark areas | Per-room ambient light level. Dark rooms use near-zero ambient light, and the camcorder view overrides it with the night-vision shader |
| Movement | One speed variable. Raised sets it to walk speed, lowered allows walk and run |

The visibility-layer approach means anomalies cost no extra scene work: they exist in the world and are hidden until the camcorder is raised.

## Palette
Camcorder green stays close to the Persona 3 moon green from the references. Red is reserved for the REC indicator and the threat, so it keeps its meaning.

## MVP scope
1. Raise, lower and photo with the green shader and HUD.
2. Battery drain and a forced lowering at zero.
3. One anomaly type that is visible only in camcorder view.
3b. One pitch-black room that can only be navigated with the camcorder raised.
4. Evidence photo saved to the case file.
Later: zoom, flash, glitch effects, batteries as pickups.

## Decisions log
| Question | Answer |
|---|---|
| Hold or toggle to raise? | Both, player chooses |
| Move while raised? | Yes, at walking speed |
| Run when lowered? | Yes, walk and run |
| Cost of using the camera? | Battery only (no photo limit) |
| Camera flash? | Yes, photo flash only. It lights dark shots and does not stun threats |
| Flashlight? | No |
| Way to stop threats? | None. The player can only hide or run |
| Dark areas? | Yes, camcorder night vision. Some places pitch black, some faintly dark (player sees a bit) |

## Open questions
1. What is the default, hold or toggle?
2. Horror elements are now in [horror-systems.md](horror-systems.md). The dread meter is dropped unless playtests show the game is too easy.
