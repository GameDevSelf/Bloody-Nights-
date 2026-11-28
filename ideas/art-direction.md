# Art Direction

Status: **chosen direction** (set by the repo owner). Style: Persona 3 + Silent Hill. The game is 2D and made to look 3D, so no 3D assets are needed.

## Concept
A normal town at night that slips into a "bloody hour": a hidden time (Persona 3's Dark Hour) with Silent Hill's fog and decay.

## What we take from each
**Persona 3:** bold flat UI with sharp angular menus, strong typography, a limited two-tone palette, clean silhouettes, a hidden hour where the world changes.
**Silent Hill:** fog that hides draw distance, decay (rust, peeling paint, grime), film grain and noise, radio static as a proximity warning, industrial ambient sound.

## Direction
| Element | Direction |
|---|---|
| World | Normal night, then a "bloody hour" with decay and fog |
| Palette | Near-black and desaturated teal, **blood red as the single accent** |
| UI | Persona-style sharp, graphic menus, stained or glitching in the bloody hour |
| Environment | Fog, heavy shadow, flashlight, rust and blood spreading as the night goes on |
| Screen | Film grain, slight distortion, color grading (post-process shader) |
| Audio | Radio static near threats, industrial ambient tracks |

## Faking 3D in 2D
Goal: 3D look without building or sourcing 3D assets.

- **View:** top-down 3/4 or fixed-angle scenes. Pick one angle early and keep it.
- **Depth:** y-sorted sprites plus parallax layers.
- **Backgrounds:** painted or pre-rendered scenes with sprites on top.
- **Lighting:** 2D lights with shadow occluders for the flashlight. Normal maps are optional polish, not MVP.
- **Atmosphere:** fog and darkness overlays hide flat edges and sell the mood.
- **Trade-off:** no free camera rotation. Acceptable for this game.

## Engine note
See [art-references.md](art-references.md) for visual targets.

Godot covers all of the above natively (`PointLight2D`, `LightOccluder2D`, y-sort, shaders). Final engine call belongs to issue #2.
