# The Pianist: New Beginning — 0.5.0 refinement preview

Date: 2 January 2027. Source branch `dev/refinement-05`. Previous visual preview `dev/visual-preview-04` at `2aacc6f89100098494109672dbdbfb9a605c7db1` (0.4.1). Exported revision `71b867ce5a9f8d010e579a9b613c7ada2b9be00a`. Main and the previous preview branch remain untouched. Candidate art is authorised for this temporary preview only.

## Player-reported issues and changes

- Bathroom: the former gap between the wall and fixtures admitted a foot point even though the fixture appeared solid. Extended footprints to meet the wall and cover the vanity, toilet and bath. Left entrance and open floor remain reachable. Test now walks in and pushes into each fixture from the real approach side, walks back out and checks for interactions through the bathroom wall.
- Action discovery: reachable object edges with per-object reach, a facing-aware score, obstruction checks and separate visible hitboxes for taps. Context label and discreet gold marker appear when in range. Tap the furniture or use the action control. Bed and sofa use the extra button for successive poses. Exit cue and F3 geometry display added.
- Scale: compared 48, 54, 58 and 62 pixel rig cells in the running scene. Selected 58 (20.8% higher than 48) for both characters. New 44 × 58 player frames; consistent foot anchors. Candidate rig uses the approved C01 direction. Belén retains the clean-room coat/skirt/boots and curls.
- Poses: dedicated sofa sitting and reclining, edge of bed, on-bed, sleeping under patterned duvet, chair, occupied beanbag, bench and side-facing piano player. Separate forearm strips provide a restrained alternating loop. Added contact shadows, occupancy layering, a short sofa recline entry and seated rise frames.
- Apartment: preserve original preview layout and key furniture, with refined full-height balcony glass, additional music details, more coherent shadows, lighting and foreground layering. Preserve portraits. Compact dark and gold dialogue with separated facing characters, paginated long dialogue and return to normal input.
- Station: replace duplicated residential façade with a new brick mill, prominent brick chimney, grass, layered industrial skyline and contrasting day/evening skies. Keep the existing yellow tram. Refine pavement seams and drain details. Retain open walk space and shelter.

## Preview artwork inventory

All items are new or modified clean-room candidates; no approval inferred. Original pre-reboot artwork and code were not used. Prior approved C01 visual design remains the reference. Existing preview furniture, portrait and tram files retained.

| ID | Version | Path | Native dimensions / content |
|---|---|---|---|
| R05-C01 | 1 | refinement/walk.png | 308 × 464, eight headings, each seven 44 × 58 cells (idle + six walking frames) |
| R05-C02 | 1 | refinement/belen.png | 308 × 232, four rows of seven 44 × 58 cells; runtime uses two side-facing directions |
| R05-P01 | 1 | refinement/poses.png | 320 × 160 modular atlas of authored candidate poses, duvet and compressed beanbag |
| R05-S01 | 1 | refinement/millday.png | 640 × 160 daytime industrial vista |
| R05-S02 | 1 | refinement/mill.png | 640 × 160 sunset industrial vista |
| R05-L01 | 1 | scripts/game.gd | balcony glass, shadows, music details, station details, interface, pose layer draw code |

Atlas pixel regions in `refinement/regions.gd` include sofa, edge, bench, chair, play, rise, bag, elbow, recline, onbed, asleep, doze, duvet and occupied. The industrial vistas and multi-pose concepts were generated as new candidate art and cropped, cleaned and palette-adjusted for the native grid. The walking rig, pose alignment, overlays and furniture layers were refined programmatically. No candidate production approval has been given.

## Verification

Godot 4.8 headless smoke, interaction regression, access and journey executed locally. Godot 4.4.1 source and exported-content runs both green in GitHub Actions:

- [Source visual and gameplay QA](https://github.com/juanjoblaga/The-Pianist/actions/runs/53292705552), job 165040552802.
- [Android export and replay](https://github.com/juanjoblaga/The-Pianist/actions/runs/53292705598), job 165040552947.
- CI logged MILESTONE2_SMOKE_OK, INTERACTION_REGRESSION_OK, ACCESS_OK and JOURNEY_OK. Access found 14,774 reachable apartment samples and 15,486 station samples.
- Journey drove touch event handlers and normal collision movement over two complete laps through apartment and station. Includes eight headings, bathroom fixture pushes, balcony, every seat, sofa lying, playing piano, lying in bed, duvet/sleep, conversation at home and 82 station conversations. Second pass selects furniture through direct touch rather than the action button. Includes press during movement, pause, Back, Escape, long dialogue, cancellation, repeat conversations and actual walking away. Tests use controlled simulation ticks, not manual human play.
- The APK was extracted and its bundled Godot bytecode and resources replayed through the same test under desktop rendering. The 70 PNG outputs were byte-identical to source QA. Actual captures inspected for the apartment, both station lighting modes, motion headings, furniture interactions, conversation, reach prompts, shadows and geometry.
- APK ZIP integrity and actual binary manifest checked. Package `com.thepianist.newbeginning`, versionName `0.5.0-preview`, versionCode 8 (previous code 7). The debug signing certificate SHA-256 matches 0.4.1. Export size 27,629,227 bytes. SHA-256 `d096576686c257985c07bce3a1d88a6992d21443a3c06c13ad0fba42cd4d311c`. APK download provided directly in chat as a saved file, not dependent on Actions authentication.

## Remaining work

This is a visual and gameplay preview. Real Android installation, device performance and touchscreen ergonomics remain untested. The rendering replay used a desktop Godot runtime with the APK's scene content; it is not Android emulation. The station is substantially changed; the apartment retains most of its previous furniture artwork. More variation in residential façades, crafted rugs/wood materials, and true multi-frame furniture transitions and character gestures would improve it. In particular, bed-edge anatomy, piano finger/pedal articulation, Belén's additional facing directions, furniture compression and some foreground overlap require further art refinement. Piano motion is a subtle graphical loop, not a fully articulated hand rig. No new audio or music added. No assets permanently approved. Keep work on the preview branch. Next priorities are actual Android playtest, refinement of walking and seated transitions, and environmental material/architecture polish.
