# The Pianist: New Beginning / Milestone 2 (v0.2.0)

Clean-room Godot 4.4.1 Android RPG made entirely from newly authored artwork and code. Screenshots from the historical game were used solely as references for warmth, furnishings and character personality. **No historical source, sprites or assets imported.**

## One visual production system

- Logical viewport **640 x 360**; 32px tiled location modules; nearest-neighbor pixel scaling.
- Shared character rig **48 x 64**, **eight directions x six distinct walking frames**, matching 48 x 64 idle and sitting states for both figures.
- Dialogue portraits all **192 x 192**, generated from the same distinctive face and hair palettes as actor sprites.
- Richer original modular furniture art: teal sofa, black upright piano, balcony, patterned blue bed, kitchen, dining table and bathroom.
- A stylized courtyard/tram stop follows the same grid, palette and lighting, rather than a separate illustration style.
- Character movement, foot sorting and collision are computed in shared Godot code.
- Reproducible art source in `make_art.py` (Python 3 + Pillow); use it to create coherent new NPCs or furnishings.

## Walkthrough

Walk around the apartment using the lower-left joystick (or WASD). Tap ACT near Belén to show her newly detailed portrait, or approach the sofa and piano to sit. Move through the lower exit to see the courtyard and tram stop in the same style.

The app installs separately as `com.thepianist.newbeginning` over v0.1.0; this is a visual-quality prototype, not a fully finished game. v0.2.0 has code 2 and is built/debug-signed in GitHub Actions.

## Build

`python make_art.py` (Pillow needed); Godot 4.4.1, run `tests/smoke.gd` to validate art dimensions, direction rig, scenes and gameplay; CI exports the Android APK.
