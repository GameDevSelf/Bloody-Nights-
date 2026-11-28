# Horror Systems

Status: **decided** (owner chose to use all ten ideas). Built in phases so the game stays shippable at every step. Inspired by Outlast-style design: no combat, hiding, noise, chases, and a camera bound to survival.

## Design rules
- **No combat.** The player runs, hides, or uses the flash.
- **No health bar.** A catch sends the player back to the last safe point.
- **Sound is the main warning.** Little or no background music.
- **Fair helplessness.** Flash is the one active tool.

## The ten systems
| # | System | Summary |
|---|---|---|
| 1 | Hiding spots | Lockers, under desks, behind display cases. Hold to hide. The figure searches. A raised camera glows and gives you away. |
| 2 | Noise | Running, opening doors and knocking objects make noise. The figure investigates it. Walking while raised is already quiet. |
| 3 | Look-to-survive | The figure is visible only through the camcorder, but a raised camera near it raises its attention. |
| 4 | Chases | Fallen shelves, doors to close behind you, tight corridors. Music shifts when it spots you. |
| 5 | Found-footage notes | Recording specific scenes with the camcorder unlocks story notes in the case file. |
| 6 | Fake-outs | Some anomalies are harmless. The player cannot tell which. |
| 7 | Sound warnings | Radio static, footsteps, boots at the clock tower. Tells you where it is without showing it. |
| 8 | Door rules | The figure breaks through some doors but not others. The player learns safe routes. |
| 9 | Camera glitches | REC timecode jumps, image tears, battery drains faster near threats. |
| 10 | Cold spots | The screen cools and breath shows before the figure appears. Ties to the stage 2 legend. |

## Phases
**Phase 1: MVP (vertical slice).** Smallest set that makes the loop scary.
- 1 Hiding spots
- 2 Noise
- 3 Look-to-survive
- 4 Chases (one chase, one obstacle type)
- 7 Sound warnings (static and footsteps only)

**Phase 2: story and feedback.**
- 5 Found-footage notes (extends the case file)
- 9 Camera glitches
- 10 Cold spots

**Phase 3: polish and depth.**
- 6 Fake-outs
- 8 Door rules
- More chases and obstacle types

## Shared systems
These make the ten cheaper than they look.
| Shared system | Powers |
|---|---|
| Noise events (one event type with a position and loudness) | 2, 4, 7, 8 |
| Figure AI states: patrol, investigate, search hiding spot, chase | 1, 2, 3, 4, 8 |
| Camera state (raised, battery, glitch level) | 3, 5, 9 |
| Proximity value (distance to the figure) | 7, 9, 10 |
| Anomaly objects with a `harmless` flag | 6 |

Building the figure AI and the noise event system first covers most of the list.

## Figure AI
Keep it unpredictable. Outlast is criticized for AI that becomes predictable after a few hours.
- Four states: **patrol, investigate noise, search hiding spots, chase.**
- Randomize patrol routes within a set of waypoints.
- Sometimes check a hiding spot the player is not in, so hiding never feels fully safe.
- Short pauses and turns so it is not a perfect pathfinder.

## Dread meter
**Dropped** unless playtesting shows the game is too easy. Battery, the figure, noise and hiding already cover the pressure.

## Risks and tuning
| Risk | Mitigation |
|---|---|
| Battery drains too fast | Start generous, tune down after playtests |
| Repetitive chases | Few chases, each with a different obstacle |
| Too many systems at once | Phases above. Do not start phase 2 before phase 1 is playable |
| Fake-outs feel unfair | Harmless anomalies need a tell on a second look |
| Blind in the dark, no battery | A battery pickup within reach of each dark section |

## Open questions
1. Is there one figure, or several threats? (The legends suggest the foundation worker, the official and the tunnel voices.)
2. Does the flash fully stop the figure or only slow it?
3. Is there a stage where the player is safe, such as a lit office, so the tension can reset?
