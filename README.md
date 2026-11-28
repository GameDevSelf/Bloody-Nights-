# Bloody Nights

A 2D horror game made to look 3D. You are an anonymous freelance photographer hired to document a historic government building one evening. At **10:13 PM** the building starts replaying an event from its past, and you get pulled into the loop. Your camera is how you survive and how you uncover the truth.

**Influences:** TOEM (photo-collecting loop), Persona 3 (hidden hour, colour blocking, UI), Silent Hill (fog, decay, otherworld), Outlast (night-vision camcorder, hiding, no combat).

## Status
Build phase started. Engine: **Godot 4.7** (GL Compatibility renderer). The project is a prototype with placeholder art: a lit courtyard, one pitch-black room, the camcorder and the evidence counter. Items marked **[Proposed]** below are drafts, not decisions.

## Core loop
Explore, **photograph**, collect **evidence** into the case file, unlock the next area.
- Fixed-angle or top-down 3/4 view, with light puzzles only.
- No combat and no way to stop a threat. You hide or run.

## Camera: two views
| | Normal view | Camcorder view |
|---|---|---|
| Look | Persona 3 + Silent Hill: flat colour blocks, fog, rust, blood-red accent | Green night-vision, grain, dark vignette, bloom |
| HUD | Persona-style menus | Red REC dot with timecode, battery bar, HD, AUTO, F2.4, focus box |
| Used for | Exploring, reading, puzzles | Seeing anomalies and threats, taking evidence photos |

- **Raise** the camera by hold or toggle, the player's choice.
- **Lowered:** walk and run. **Raised:** walk only.
- **Battery** is the only cost. Spare batteries are found as pickups.
- **Photo flash [Proposed]:** lights a dark shot, costs extra battery and draws nearby threats. It stuns nothing.
- **No flashlight.**
- **Dark areas:** some are pitch black (nothing visible without the camcorder), some are faintly dark (rough shapes visible). Every dark section has a battery pickup within reach.
- Anomalies, threats and evidence exist only in camcorder view.

## Story
The official record and the photographs disagree. Two people were erased from the record, and the building replays the moment until someone documents it.

| Who | The record says | The photos show |
|---|---|---|
| Foundation worker | A time capsule was sealed under the cornerstone | A man was sealed in with it |
| Night worker | No entry for that night | A man was caught in the clock tower at 10:13 |
| You | A freelancer on a job | The next witness |

- The player and both victims are **unnamed**. The victims are recorded only by made-up dates.
- **Visual rule:** red brick under white plaster. The clean surface is the official record, and the red underneath is what it covers.
- **Case file:** two columns, "Official record" and "What the photos show".
- The setting draws on local urban legends, which are unverified. The building and the official character are to be fictionalized. No real person appears in the game.

## Stages
| Stage | Setting | What happens |
|---|---|---|
| 1. Courtyard | Evening, normal | Tutorial. The caretaker briefs you and avoids the clock tower. The caretaker's office is a safe room. |
| 2. Corridors and cafe | Light fading, floor fog | Footsteps in an empty veranda, a cold spot, a door that closes itself. The Official paces the far end. |
| 3. Exhibition halls | Cooler, grainier, rust | An old photo shows a figure who isn't there. **Core puzzle:** match the photo's angle in the real room to reveal them. |
| 4. Clock tower | Dark Hour sky, first red | Records point to 10:13 PM. The clock stops. A log entry is torn out. |
| 5. The building changes | Full otherworld | Rooms empty, doors locked, layouts wrong, the exit sealed. Plaster peels to red brick. Below: holding cells and a tunnel, the hardest stealth section. |
| 6. Finale | Foundation level | Find the sealed place, recreate the original construction photo, return to the clock tower with threats chasing you. |

## Threats and horror systems
No combat, no health bar, little background music. Sound is the main warning.

| Threat [Proposed roster] | Behaviour | Where |
|---|---|---|
| Foundation Worker | Slow, relentless, follows noise, camcorder-only. The main chaser. | Stages 3 to 6 |
| The Official | Paces fixed routes, does not chase. Touching him sends you to a checkpoint. Predictable on purpose. | Stage 2 onward |
| Tunnel Voices | Not a body. Voices that call the others toward you when you make noise. | Stage 5 |
| Night Worker | Fast, but only hunts inside the clock tower. | Stage 4 and the finale |

Ten systems, built in three phases:
1. **MVP:** hiding spots, noise, look-to-survive (a raised camera near a threat raises its attention), chases, sound warnings.
2. **Story and feedback:** found-footage notes, camera glitches, cold spots.
3. **Polish:** fake-outs (some anomalies are harmless), door rules, more chases.

Shared systems keep this cheap: one noise-event system, one four-state AI (patrol, investigate noise, search hiding spots, chase) and one proximity value.

## Evidence and endings
**Nine key items** [Proposed], three per area:
- **Foundation:** crew photo, the capsule, the recreated original photo.
- **Clock tower:** torn log entry, stopped mechanism, the night worker's belongings.
- **Tunnel and cells:** verdict recording, holding cell register, the Official's signature.

The case file shows nine slots from the start, greyed out until found, with a "7 of 9" count and a vague hint for each missing item. Getting caught before the finale only sends you to a checkpoint.

| | All 9 items | Missing any |
|---|---|---|
| **Reach the clock tower alive** | Break the Cycle | The Official Record |
| **Caught in the finale** | Sealed | Sealed |

1. **Break the Cycle (true):** the clock reaches 10:13 and the building returns to normal. Both victims are in the archive with a date and a blank name line. The figures are gone from the old photos, and you stand in one as the photographer.
2. **Sealed (bad):** the building keeps you. You are walled into the foundation while the camcorder records, until the timecode hits 10:13 and cuts out. A new photographer arrives at dusk. You can **retry from stage 6**: evidence is kept, battery and threat state reset.
3. **The Official Record:** you take the clean exit and get paid. In the credits, the figures appear one by one in your published photos.

## Art and audio
- **Palette:** near-black and desaturated teal, with **blood red as the single accent** (Persona 3 high-contrast meets Silent Hill grime and Outlast night vision).
- **2.5D Pseudo-3D Billboard Engine:** y-sorted directional billboard sprites (`Sprite2D`), procedural in-engine cel-shaded textures (`scripts/assets.gd`), ray-projected first-person Japanese corridors (`scripts/corridor.gd`), drop shadows, and 3D beveled peeling walls.
- **Camcorder & Photo Loop:** Outlast night-vision canvas shader, battery degradation, timecode, polaroid photo card animations, and TOEM album task counters.
- **Audio:** procedural 16-bit PCM audio synthesis (`scripts/sound_synth.gd`), radio static, industrial drone, heartbeat, footsteps, camera shutter, and shattering ceramics.

## MVP scope
1. Stages 1 to 3 and one version of stage 5.
2. Camcorder mode with the shader, HUD and battery.
3. The evidence case file and gating.
4. One threat (the Official) and one puzzle type (photo matching).
5. One pitch-black room, hiding, noise and one chase.
6. Stage 4, the foundation level and the three endings come after the vertical slice works.

## Running the prototype
Requires Godot 4.7.

```
godot --path .                                          # run the game
godot --headless --path . --script res://tests/run_tests.gd   # run the tests
```

| Key | Action |
|---|---|
| WASD or arrows | Move |
| Shift | Run (only while the camcorder is lowered) |
| Q or right mouse | Raise or lower the camcorder (toggle) |
| E | Hide in a nearby locker, press again to come out |
| Space / left mouse | Take a photo (camcorder raised) |
| Tab | Open or close the case file |
| T | Collect the next test evidence item |

Code layout: `scripts/` (autoloads `camera_state.gd` and `evidence.gd`, plus player and overlay), `shaders/` (night vision and dark zone), `scenes/main.tscn` (test scene), `tests/` (headless checks).

## Design docs
Full detail is in [`ideas/`](ideas/):
- [references-and-tropes.md](ideas/references-and-tropes.md): TV Tropes & Game UI Database mapping (TOEM, Persona 3, Silent Hill, Outlast)
- [gameplay-direction.md](ideas/gameplay-direction.md): the photo loop
- [story-and-gameplay.md](ideas/story-and-gameplay.md): premise, folklore, stages
- [story-and-endings.md](ideas/story-and-endings.md): story spine, evidence, the three endings
- [camera-pov.md](ideas/camera-pov.md): camcorder mode, controls, dark areas, implementation notes
- [horror-systems.md](ideas/horror-systems.md): threats, ten systems, phases, safe room
- [art-direction.md](ideas/art-direction.md) and [art-references.md](ideas/art-references.md): visual style

## Workflow
- Never push straight to `main`. Work on a branch and open a pull request.
- Design output goes in `ideas/` as markdown.
- Tasks are tracked as GitHub issues: #1 threat design, #2 engine and technical plan, #3 MVP approval.
