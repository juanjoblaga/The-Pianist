# The Pianist: New Beginning — Milestone 2 (v0.2.0)

Original Godot 4.4.1 Android pixel-art RPG. This is a **new game**, not a copy or derivative of the abandoned WebView application; no previous game's files, code, art or sprites are imported. Older screenshots informed the *brief* only.

## Production art contract

- Perspective: coherent top-down, slightly front-facing 2D RPG in every location.
- World native viewport: **640×360** landscape, nearest-neighbour scaling (Godot gl_compatibility).
- Reusable floor tiles **32×32**, all drawn from one indexed palette in `make_art.py`.
- Both actors: **48×64 per frame**, six walk frames for eight directions in 288×512 atlases; 48×512 idle atlases and 48×64 seated poses. Same foot position, bounding box, animation tempo and lighting language.
- Portraits: **192×192**, built from the same head/face traits and pigment set as world sprites. Expressions use the same head template instead of independently generated faces.
- Eight modular prop PNGs in `assets/props/`, five tiles in `assets/tiles/`; their deterministic generator composes the two scene backdrops without relying on photographic textures or image pastes.
- Canonical character traits: Pianist has short dark-brown curly hair and black open-collar clothing (does not smoke); Belén has long dark-auburn curls, rounder face, faint freckles, light cream coat, yellow measuring tape, muted checked skirt and pale patterned boots.
- Asset QA asserts exact image dimensions, transparency, source generation repeatability, no missing alpha frame rows and consistent frame orientation.

## Interactive features

- Full eight-direction touch + keyboard walking with diagonals and obstacle collisions.
- Apartment visual-quality scene: balcony, teal sofa, blue-patterned bed, upright piano, kitchenette, bathroom, bookshelves, planting, lamps and wood-grain flooring.
- New Islington courtyard: original buildings, trees, a tram, covered shelter, ticket machine, bench and pedestrian floor, painted in exactly the same material/pixel language.
- Talk to Belén in **either** scene using portraits that match the same sprites.
- Sit or stand at the sofa, bench or bed; play the piano; travel between locations by south doorway.
- Portrait UI, controls and interaction all use shared colours and scale; all game data remains local.

## Android installation

- Package `com.thepianist.newbeginning` (separate app from the old abandoned game).
- Version `0.2.0` / versionCode `2`; CI exports a debug-signed APK with the same container signing identity as v0.1.0, intended to update the M1 reboot app without uninstalling.
- GitHub Actions `.github/workflows/android.yml` automatically checks the scene and exports APK.

## Test

`python make_art.py` regenerates all assets.

`godot --headless --path . --editor --quit`

`godot --headless --path . --script tests/smoke.gd`

Check real Android visuals, diagonal animation, sprite collisions, UI and seating; CI smoke tests are not physical-device acceptance.
