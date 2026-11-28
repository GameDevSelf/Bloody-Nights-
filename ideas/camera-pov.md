# Camera POV (Outlast-style camcorder)

Status: **proposed**, pending owner choice between mode (A) and always-on (B).

## Look
- Night-vision green with heavy grain
- Strong dark vignette, only a circle in the centre is lit
- HUD: red REC dot with running timecode, battery bar, HD and AUTO labels, F2.4, centre focus box
- Bloom on bright spots, distance fades to black

## 2D implementation (Godot)
| Effect | Approach |
|---|---|
| Green tint | Colour-grading shader on the whole screen |
| Grain | Animated noise overlay |
| Vignette | Radial darkness shader, tighter on low battery |
| Flicker, glitch | Brief distortion when a threat is near |
| HUD | Plain UI nodes in a HUD layer |
| Bloom | Built-in glow or a simple blur pass |

## Options
- **A (recommended):** camcorder is a mode. Normal view is the 2D Persona + Silent Hill look. Raising the camera switches to the green viewfinder. Anomalies only show in this mode.
- **B:** always-on camcorder. Scarier, but hides the Persona 3 look.

## Gameplay hooks **[Proposed]**
- Battery drains while the camcorder is up
- Dread rises if you stay near an anomaly through the viewfinder
- Zoom and focus catch small or distant details in photo-matching puzzles
- The REC timecode counts toward 10:13 PM

## Palette note
Keep the camcorder in a teal-green close to the Persona 3 moon green. Red is reserved for REC and the threat.
