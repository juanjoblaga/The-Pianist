# The Pianist · 0.4.1 visual preview

Branch `dev/visual-preview-04` starts at b8322bf on the isolated 0.3.2 line. First visual pass e0229b1. Second pass 3269273. Third pass c5b86f9. No main-branch change. Individual approvals remain open.

## What's in this candidate

All named regions are native pixels in the independently drawn atlas in visual/objects.png. The indexed coordinates live in visual/regions.gd. The old game screenshots informed the placement only. Original concepts generated for this preview were colour-keyed, trimmed, resized, sharpened, alpha-cleaned, palette reduced and packed alongside procedural pixel textures. The supplied clean-room C01 standing sheet is the sole master for movement. This is a preview of the complete composition and does not approve any individual region.

| ID | Version | Regions and purpose |
| --- | --- | --- |
| C01-P | 1 | C01 at 36 × 48 with eight headings and six motion phases per heading. Foot pivot (18,46). Derived stepping still needs bespoke contacts and arm swing. |
| C01-A | 1 | sit, keys, chairpose, relax, recline, awake, sleep. Bed edge and bench share the seated frame. Key contact is a small programmatic gesture. |
| C02-P | 1 | front, angle, side, west, back, side0–5, west0–5. Belén patrol with left/right step phases. |
| D01 / D02 | 1 | Pianist and Belén dialogue portraits on visual/faces.png, 108 px each. One expression per person. |
| F01 | 2 | sectional, coffee, lamp, books, rug. Left chaise replaces the straight sofa proposal. |
| F02 | 2 | piano, stool. Vertical keyboard faces left. Miniature keys are illustrative. |
| F03 | 2 | bed, runner, night, armoire. Pillow and quilt layers use a clipped bed region over the resting sprite. |
| F04 | 1 | dining, counter, sink, fridge, clock, volumes |
| F05 | 1 | tile, vanity, toilet, bath, glass and bathmat |
| F06 | 1 | deck, chair, bistro, bag, railing and sliding glass |
| E01 | 1 | oak, walls, glazing, curtains, landscape, ficus, pot, ivy, evening lamps, daylight and shadows |
| E02 | 1 | visual/facade.png, iron balconies, paving, tram, tree, flowers, shelter, bench, machine, light, tracks and platform details |
| U01 | 1 | Opening, sound, daylight switch, help, action, rest, dialogue and navigation controls |

Unplaced atlas variations include robe and score. No previous F01–03 v1 concept is used in the active scene. The former clean-room files remain available on their source branch.

## Playtest

Tap to begin. Tap the upper-right lighting control beside Help to alternate day and evening. Walk through the central glass opening above the living room for the balcony. The bathroom entrance faces left. Move toward a seat and use Sit, then Lie down or Sleep where offered. Walk or press Stand to leave. Exit south at the centre. Talk to Belén near the stop, dismiss and walk away. Return through the lower centre.

On desktop use arrows or WASD, E to interact, R to rest, Escape to cancel, F3 to see foot-space geometry. Use tests/journey.gd with -- --capture on a real display for the two-lap sequence. Navigation fixtures follow the revised kitchen footprint, dining table edge and upper-left balcony. Tests use controlled inputs and timestamps.

## Build and evidence · 2 January 2027

[Playable revision c5b86f9](https://github.com/juanjoblaga/The-Pianist/commit/c5b86f93b2ba6d57a8a5f930c04b0b23b3f9043e) · [Android export and packaged replay](https://github.com/juanjoblaga/The-Pianist/actions/runs/53289550001) · [QA](https://github.com/juanjoblaga/The-Pianist/actions/runs/53289550078)

[APK artifact](https://github.com/juanjoblaga/The-Pianist/actions/runs/53289550001/artifacts/18463030140) expires after 30 days. Direct copy delivered separately. ARM64, com.thepianist.newbeginning version 0.4.1-preview code 7. ZIP CRC, certificate fingerprint against 0.3.2 and CI SHA-256 verified. SHA-256 5c2d7b5a11398f73f6027ffd1c61c7caaab48b19fce48dd4611c413d868107f6.

Inspected successive Godot captures and corrected dusk highlights, balcony furniture, stool, NPC stride, hand position and dining clearance. All 23 final captures of the exported scene, compiled scripts and resources extracted from the APK match the source build byte for byte. The replay used desktop Godot 4.4.1 with the project's configuration and external journey driver on Xvfb. No physical phone or emulator was used. The driver reported unsupported VSync. Audio, Android touch scaling, insets, frame pacing and installation remain unverified.

Godot 4.8 locally and 4.4.1 in CI passed smoke, interaction regression, access and journey. Static connectivity at two-pixel intervals reached 14,989 interior points and 15,515 exterior points. Each journey ran two laps including bathroom, balcony, chair, beanbag, sofa, bed, duvet, piano, bench, scene transitions, dialogue, rapid repeat and 82 station conversations.

## Remaining work

Check physical Android play first. Refine toe contacts, gestures and seat transitions, add distinct bench and bed poses, finish expression sets and improve occlusion for narrow furniture. The street is one compact platform with repeated architectural modules. The day switch changes illumination without a time simulation. No additional music. All new art is for temporary preview. Nothing merged.
