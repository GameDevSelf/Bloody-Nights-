# Story and Gameplay

Status: **draft**. Items marked **[Proposed]** are suggestions, not decisions. Combines the photo loop (TOEM-style), the Persona 3 + Silent Hill look, the camcorder view, the Sultan Abdul Samad storyboard and the building's local folklore.

## Premise
You are a freelance documentation photographer hired to photograph the Sultan Abdul Samad Building one evening for a heritage archive. The building has a hidden hour at **10:13 PM**, a repeating event from its past. Once you start photographing, you get pulled into it.

## Folklore source
Local legend says workers were buried alive in the foundations during construction (1894 to 1897). The written record says a time capsule (Straits coins and a piece of Selangor tin) was placed under the foundation stone, with no human remains. Source text supplied by the repo owner; verify against real sources before shipping and keep the game clearly fictional.

**How the game uses it:** the gap between the *legend* and the *record* is the mystery. The official archive says "time capsule". The photographs say otherwise.

## Backstory **[Proposed]**
- During construction, a worker was sealed into the foundation. The official record replaced him with a time capsule.
- Decades later, a night-shift worker in the clock tower was caught in an incident at 10:13 PM and also left out of the records.
- The building **replays that moment** every night and pulls in a new witness each loop. Its foundation holds the first victim, and the clock tower holds the latest.
- Old photographs keep showing a figure where nobody should be. That figure is the trapped worker.
- Twist: you are the next witness, so your own photo ends up in the archive.

## Core loop
Explore, photograph, collect evidence, unlock the next area.

## Camera (see camera-pov.md)
- **Normal photo:** fills the assignment checklist.
- **Camcorder mode:** shows anomalies, ghosts and evidence that the eye cannot see. Grainy green night-vision look.
- **Battery** limits camcorder use **[Proposed]**. Batteries can be found in the building.
- **Flash** stuns the threat, costs a charge **[Proposed]**.

## Evidence and case file
- Evidence photos go into a case file (the Stampbook equivalent).
- Each area needs a set evidence count to unlock the next.
- **Record vs legend:** the case file has two columns, "Official record" and "What the photos show". Collecting evidence moves entries from one to the other **[Proposed]**.

## Fear and fail state **[Proposed]**
- A dread meter rises near anomalies and in the dark, and falls in lit safe spots.
- At maximum the screen distorts and you return to the last safe point, losing some battery.
- No combat. You solve, hide or flash.

## Stages

### Stage 1: Courtyard (normal, evening)
Arrive at dusk. A caretaker briefs you: photograph the building before restoration. Tutorial for walking, interacting and photographing. The caretaker avoids looking at the clock tower. Clean Persona-style UI, warm light.

### Stage 2: Arched corridors and cafe (first anomaly)
A sound comes from an empty corridor. Nothing is there. It repeats, and a door left open is now closed. First anomaly photo through the camcorder. Light fades, first floor-level fog.

### Stage 3: Exhibition halls (something is wrong)
An old photo shows a figure where nobody should be. The real room is empty. **Core puzzle:** match the old photo's angle in the room, and the camcorder reveals the figure. The figure appears in photos across several years. Display text claims a time capsule sits under the foundation stone. A photo of the original construction crew has one man too many **[Proposed]**. Cooler palette, heavier grain, rust appears.

### Stage 4: Clock tower (the truth begins)
Records all point to **10:13 PM**. As you reach the top, the clock stops and the hidden hour begins. The sky turns Dark Hour colour and blood red appears for the first time. A note here links the tower incident to the foundation: the same figure, the same hour **[Proposed]**.

### Stage 5: The building changes (horror begins)
Rooms are empty, doors locked, layouts wrong, sounds come from places you cannot reach. The exit is locked. Same rooms reused in an altered state, which keeps asset cost low. The figure appears and can only be seen through the camcorder. Stealth, hiding, flash. Full Silent Hill otherworld: fog, rust, grime overlay, red accent, radio static near the threat.

### Stage 6: Break the cycle (finale)
**[Proposed]** Reach the foundation level, a basement area that only exists in the changed building. Find the sealed place where the first worker was buried, and the time capsule that replaced him in the record. Photograph the scene exactly as the original construction photo shows it. Return to the clock tower and trigger the clock while the figure chases you, using the flash.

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
