# Story and Gameplay

Status: **draft**. Items marked **[Proposed]** are suggestions, not decisions. Decided so far: camcorder as a mode. Combines the photo loop (TOEM-style), the Persona 3 + Silent Hill look, the camcorder view, the Sultan Abdul Samad storyboard and the building's local folklore.

## Premise
You are a freelance documentation photographer hired to photograph the Sultan Abdul Samad Building one evening for a heritage archive. The building has a hidden hour at **10:13 PM**, a repeating event from its past. Once you start photographing, you get pulled into it.

## Folklore source
Four local urban legends about the building, supplied by the repo owner. They are word-of-mouth rumours, not verified history. Check real sources before shipping and keep the game clearly fictional.

| # | Legend | What the record says | How the game uses it |
|---|---|---|---|
| 1 | **Foundation sacrifice.** Workers buried alive under the foundation (1894 to 1897), a "tumbal" superstition. | A time capsule (Straits coins, Selangor tin, a copy of the Selangor Journal) was sealed under the cornerstone. | The central mystery: the official record says capsule, the photographs say otherwise. Stage 3 and the Stage 6 finale. |
| 2 | **Phantom official.** A former Prime Minister's spirit, cold spots on the long arched verandas, footsteps in empty corridors, a shadowy figure pacing at night. | Unverified. | The first anomalies in Stage 2: footsteps, cold spots, a pacing figure. The figure becomes a fictional official. See the note below. |
| 3 | **Underground tunnel.** A 1980s tunnel linking the building to a nearby courtroom, used to move accused people out of public sight. Murmurs in basements, holding areas and closed courtroom wings. | Built when the building housed the superior courts. | The Stage 5 level: a basement and tunnel that only exist in the changed building. |
| 4 | **Blood-coloured bricks and colonial echoes.** The red-and-white facade is nicknamed "darah yang dibalut" (blood wrapped in white plaster). The clock tower stopped once, in a 1941 air raid. Heavy boots are heard at the tower base after midnight. | The clock stopping in 1941 is a claim from the supplied text, not checked. | The colour identity (red under white) and the Stage 4 clock tower. The 10:13 stop echoes the 1941 stop. |

**Note on the "former Prime Minister" legend.** Do not use a real politician as a ghost. Use an invented senior official, unnamed or with a made-up name, so the game does not make claims about a real person.

## Backstory **[Proposed]**
- During construction, a worker was sealed into the foundation. The official record replaced him with a time capsule.
- Decades later, a night-shift worker in the clock tower was caught in an incident at 10:13 PM and also left out of the records.
- The building **replays that moment** every night and pulls in a new witness each loop. Its foundation holds the first victim, and the clock tower holds the latest.
- Old photographs keep showing a figure where nobody should be. That figure is the trapped worker.
- A fictional senior official also walks the verandas at night. He was a judge or minister who signed off on the foundation record and on what happened in the courts' holding cells **[Proposed]**. He is a witness, not a threat, and his cold spots mark where evidence is.
- Under the building, the old courtroom tunnel keeps replaying the voices of the people moved through it.
- The red brick under white plaster is the visual rule: the clean surface is the official record, and the red underneath is what it covers.
- Twist: you are the next witness, so your own photo ends up in the archive.

## Core loop
Explore, photograph, collect evidence, unlock the next area.

## Camera (see camera-pov.md)
**Decided:** camcorder is a mode. Normal view keeps the Persona 3 + Silent Hill look. Raising the camera switches to a green night-vision viewfinder, and anomalies exist only there.
- **Normal photo:** fills the assignment checklist.
- **Camcorder mode:** shows anomalies, ghosts and evidence that the eye cannot see. Grainy green night-vision look.
- **Battery** is the only cost of using the camcorder (decided, no photo limit). Batteries can be found in the building.
- **Movement (decided):** walk and run when the camera is lowered, walk only when raised. Raising is hold or toggle, player's choice.
- **Dark areas (decided):** some places are pitch black and only readable through the camcorder's night vision, like Outlast.
- **Camera flash (restored) [Proposed]:** a photo flash that lights dark shots, costs extra battery and draws nearby threats. It does not stun anything.
- **No flashlight and no way to stop a threat (decided).** The player can only hide or run.

## Evidence and case file
- Evidence photos go into a case file (the Stampbook equivalent).
- Each area needs a set evidence count to unlock the next.
- **Record vs legend:** the case file has two columns, "Official record" and "What the photos show". Collecting evidence moves entries from one to the other **[Proposed]**.

## Fear and fail state **[Proposed]**
- A dread meter rises near anomalies and in the dark, and falls in lit safe spots.
- At maximum the screen distorts and you return to the last safe point, losing some battery.
- No combat and no way to stop a threat. You solve, hide or run.

## Stages

### Stage 1: Courtyard (normal, evening)
Arrive at dusk. A caretaker briefs you: photograph the building before restoration. Tutorial for walking, interacting and photographing. The caretaker avoids looking at the clock tower and calls the bricks "blood wrapped in white" as a joke, then stops talking. White-plastered facade with a hint of red where the plaster has chipped. Clean Persona-style UI, warm light.

### Stage 2: Arched corridors and cafe (first anomaly)
Footsteps come from an empty arched veranda. Nothing is there. It repeats, you walk into a **cold spot** (the screen tints cooler and the breath shows), and a door left open is now closed. Late in the stage a shadowy figure paces at the far end of the veranda and is gone when you look through the camera. First anomaly photo through the camcorder. Light fades, first floor-level fog.

### Stage 3: Exhibition halls (something is wrong)
An old photo shows a figure where nobody should be. The real room is empty. **Core puzzle:** match the old photo's angle in the room, and the camcorder reveals the figure. The figure appears in photos across several years. Display text claims a time capsule sits under the foundation stone. A photo of the original construction crew has one man too many **[Proposed]**. Cooler palette, heavier grain, rust appears.

### Stage 4: Clock tower (the truth begins)
Records all point to **10:13 PM**. As you reach the top, the clock stops and the hidden hour begins. The sky turns Dark Hour colour and blood red appears for the first time. A note here links the tower incident to the foundation: the same figure, the same hour **[Proposed]**. A plaque says the clock stopped once before, in 1941 **[unverified]**, which makes 10:13 the second stop. Heavy rhythmic boots echo at the tower base before the hidden hour begins.

### Stage 5: The building changes (horror begins)
Rooms are empty, doors locked, layouts wrong, sounds come from places you cannot reach. The exit is locked. Same rooms reused in an altered state, which keeps asset cost low. The figure appears and can only be seen through the camcorder. Stealth, hiding, running. Full Silent Hill otherworld: fog, rust, grime overlay, red accent, radio static near the threat. The white plaster peels away and the red brick shows through.

**Tunnel level [Proposed]:** the way out leads down into a basement of holding cells and a long tunnel to a closed courtroom wing. It exists only in the changed building. Camera-only murmurs play from the cells, and a verdict-style voice repeats. This is the hardest stealth section. It also leads to the foundation level in Stage 6.

### Stage 6: Break the cycle (finale)
**[Proposed]** Reach the foundation level through the tunnel, a deeper basement area that only exists in the changed building. Find the sealed place where the first worker was buried, and the time capsule that replaced him in the record. Photograph the scene exactly as the original construction photo shows it. Return to the clock tower and trigger the clock while the threats chase you, with nothing to stop them but hiding and running.

**Ending:** the clock reaches 10:13 and everything returns to normal. You walk out and look back. The clock runs normally.
**Final shot:** in one of the old photographs, you are standing inside it. Cut to black.

## Endings **[Proposed]**
- **True ending:** recreate the original photograph and free the figure, as above.
- **Bad ending:** run out of battery or dread before finishing, and you become the figure in the next loop's photo.

## Look
Persona 3 + Silent Hill, 2D faked as 3D, camcorder overlay for the camera view. See art-direction.md and art-references.md.

## MVP scope
1. Stages 1 to 3 and one version of stage 5.
2. Camera, camcorder mode, evidence case file and gating.
3. One threat and one puzzle type (match the old photo).
4. Stage 4, the foundation level and the full ending come after the vertical slice works.

## Open decisions
1. Is the figure the threat, or no threat until stage 5?
2. Keep the dread meter and battery limit, or cut them for jam scope?
3. Single ending or true plus bad?
4. Fictionalize the building name and layout? Recommended, especially since the folklore involves real deaths in a real place.
5. Confirm the phantom official is a fictional character, not a real former Prime Minister.
6. Verify the 1941 clock stop, the "darah yang dibalut" nickname and the tunnel details before using them as fact.
