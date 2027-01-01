# The Pianist — New Beginning / Milestone 1

An **original-from-zero** Godot 4.4.1 top-down RPG prototype for Android and desktop. No code, art, or signing identity from the former The Pianist project has been reused. Completely new app package: `com.thepianist.newbeginning` (installs separately).

## Fixed art contracts

- 320×180 game canvas, pixel-perfect nearest-neighbor upscaling.
- 16×16 tile grid; 24×32 character frames; 96×96 dialogue portraits.
- 8 movement directions; 4 distinctly drawn walk frames per direction; one original rig shared between both characters.
- Two original locations use the same palette, edges, lighting logic, and camera.
- Objects block walking by logical footprints, never by giant transparent foreground patches.
- Source art generated reproducibly from `make_art.py` (requires Python + Pillow), assets committed for builds.

## Play

- On keyboard: arrows or WASD to move, E/Space/Enter to interact, Esc to show help, M to toggle sound setting.
- On Android: drag left-side joystick; ACT button at right; help at upper-right.
- Walk through the south doorway to change between apartment and courtyard.
- Sit on sofa or bench, approach piano to sit at it, and speak to Belén near courtyard.

## Build

- Godot version: **4.4.1 stable**, renderer: GL Compatibility.
- Open `project.godot` in Godot 4.4.1 and run. `export_presets.cfg` defines Android.
- GitHub Actions uses `barichello/godot-ci:4.4.1` with debug signing.
- Local runtime Godot is not preinstalled in the authoring environment; GitHub Actions validates imports, GDScript and exports the actual Android APK.

## Acceptance checks

1. Both actors animate using the same directions/frame grid; alternating legs across all walk frames.
2. Actor and portrait palette match the same base character art rules.
3. Room and courtyard use identical tile and palette rules.
4. Sofa and bench use the same sitting action and share animation layout.
5. Dialogue can show Belén's matching portrait and prevent movement while open.
6. Android APK installs as a separate clean-room app.

The character designs are **new prototype art**, not final likenesses. Refine both from this single rig after device testing.
