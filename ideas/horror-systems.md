# Horror Systems

Status: **decided** (owner chose to use all ten ideas). Built in phases so the game stays shippable at every step. Inspired by Outlast-style design: no combat, hiding, noise, chases, and a camera bound to survival.

## Design rules
- **No combat and no way to stop a threat (decided).** The player can only run or hide. Photos and the camera never harm or stun anything.
- **No health bar.** A catch sends the player back to the last safe point.
- **Sound is the main warning.** Little or no background music.
- **Fair helplessness.** With no active defence, fairness comes from clear sound warnings, reachable hiding spots and generous checkpoints, not from a defensive tool.

## The ten systems
| # | System | Summary |
|---|---|---|
| 1 | Hiding spots | Lockers, under desks, behind display cases. Hold to hide. The figure searches. A raised camera glows and gives you away. |
| 2 | Noise | Running, opening doors and knocking objects make noise. The figure investigates it. Walking while raised is already quiet. |
| 3 | Look-to-survive | Threats are visible only through the camcorder, but a raised camera near them raises their attention. Using the photo flash raises it more. |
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

## Threats (decided: several)
There are several threats, each tied to one of the legends. They share the same four AI states and noise system, and differ in how they sense the player and where they appear. The roster below is **[Proposed]**.

| Threat | Legend | Behaviour | Where |
|---|---|---|---|
| **The Foundation Worker** | Buried workers | Slow, relentless, follows noise. Visible only through the camcorder. Cannot be outrun for long, but loses track if you hide well. | Stages 3 to 6, main chaser in the finale |
| **The Official** | Phantom Prime Minister, cold spots | Paces fixed routes along corridors and verandas. Does not chase, but a cold spot marks his path and bumping into him sends you back to a checkpoint. Predictable by design, so he teaches the player. | Stage 2 onward |
| **The Tunnel Voices** | Murmurs in the holding cells | Not a body. Voices that call the other threats toward the player's position when you make noise. Quiet movement and hiding avoid it. | Stage 5 tunnel and cells |
| **The Night Worker** | Clock tower | Appears after the clock stops. Fast but only hunts within the tower and the stairs. | Stage 4 and the finale |

Only the Official needs to exist in the MVP. Add the others one at a time, and do not add the next threat until the previous one is fun.

## Figure AI
Keep the chasing threats unpredictable. Outlast is criticized for AI that becomes predictable after a few hours. The Official is the exception and stays predictable on purpose.
- Four states for every threat: **patrol, investigate noise, search hiding spots, chase.**
- Randomize patrol routes within a set of waypoints.
- Sometimes check a hiding spot the player is not in, so hiding never feels fully safe.
- Short pauses and turns so it is not a perfect pathfinder.

## Safe room **[Proposed]**
Owner said this can be considered. One lit room where no threat enters, so tension can reset.
- **Where:** the caretaker's office near the courtyard (stage 1), reachable again from stage 2 onward, with one more safe spot after the tunnel.
- **What it does:** saves progress and holds the case file. It does not refill battery (batteries are found only as pickups), so it never becomes a free refill.
- **Why:** a place to read notes and look at evidence. It sets up the dread when the player leaves.
- **Risk:** an always-reachable safe room takes away fear. Keep it far from dark areas, and have it lock or go dark in stage 5.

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
1. Is the threat roster above right, and should any be added or cut?
2. Which threat is in the MVP? Recommended: the Official.
3. Safe room (see above): where and how often?
