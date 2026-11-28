# Art References

Visual targets for the Persona 3 + Silent Hill direction (see [art-direction.md](art-direction.md)).
Screenshots are not committed (public repo, third-party game art). Keep local copies in a shared folder if the team needs them.

## 1. Persona 3: Dark Hour boss scene (green moon, bridge)
- **Palette:** sickly green and teal with a huge pale moon as the focal light, red streaks in the sky.
- **Takeaways:** one dominant hue plus one accent. A giant light source behind the subject gives a strong silhouette. Dense overhead structure (chains, rings, cables) frames the scene.
- **For us:** the "bloody hour" sky. Swap the green for desaturated teal and keep blood red as the accent.

## 2. Persona 3 movie: masked face close-up
- **Style:** flat, cel-shaded shapes with hard shadow edges, jagged spiky outlines, a blank mask face with black eye holes and one bright highlight.
- **Takeaways:** very few tones. The face reads from three shapes (eyes, nose highlight, grin). Fog or smoke background keeps the focus on the subject.
- **For us:** enemy and ghost design. A simple mask-like face with black eyes is cheap to draw in 2D and stays unsettling.

## 3. Silent Hill: rusted corridor
- **Palette:** brown, rust and near-black, with one distant light at the end of the corridor.
- **Texture:** heavy grime, corroded metal grating on both walls, stained tile floor.
- **Takeaways:** strong one-point perspective pulls the eye to the dark end. Visibility drops off into black. Texture noise does most of the work.
- **For us:** otherworld areas. Overlay grime and rust textures on the flat 2D scenes, and use a flashlight cone against darkness.

## How the references combine
| Source | Used for |
|---|---|
| Persona 3 (boss scene) | Sky, color blocking, giant backlight |
| Persona 3 (movie) | Character and enemy shapes, hard cel shadows |
| Silent Hill | Surface texture, grime, darkness and depth |

## Notes for 2D production
- The Silent Hill corridor depth can be faked with a painted background plus fog and vignette shaders.
- Cel-shaded Persona looks translate directly to flat 2D sprites with hard-edged shadow shapes.
- Texture grime can be a shared overlay layer instead of per-asset work.
