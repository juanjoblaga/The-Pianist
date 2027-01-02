# Apartment pose integration contract

Status: technical specification only; no artwork approved or integrated.

Use approved C01 as character reference. Existing clean-room actor renderer uses 48x64 frames; extended horizontal poses may require separate canvas dimensions and explicit anchors. Do not rotate sitting art as a substitute.

| Candidate | Pose | Anchor | Occlusion |
|---|---|---|---|
| C03 | Sofa lying | hips on sofa cushion | sofa front edge |
| C04 | Bed edge sitting | hips on mattress edge | mattress edge |
| C05 | Bed sleeping | head on pillow | separate duvet foreground |
| C06 | Piano playing | hips on stool | piano foreground, hands visible |
| C07 | Balcony chair sitting | hips on seat | chair arms |
| C08 | Beanbag reclining | hips at cushion center | cushion foreground |

Each candidate needs individual visual approval before integration. Keep candidate files separate from runtime assets. Preserve C01 proportions, palette, lighting and camera. Validate anchors against actual scene screenshots before assigning coordinates.

Interaction lifecycle: walkable approach -> save return position -> enter pose -> optional dialogue -> exit by ACT or movement -> restore walkable position. Clear pose, piano and input state on scene transition. Do not expose unavailable poses in the player-facing UI.

Layer order: background, depth-sorted actors and furniture foreground slices, pose-specific occluders, HUD/dialogue. Never redraw opaque rectangular background patches over actors. Foreground slices must be transparent and approved.

Acceptance: inspect actual screenshots for each pose and entry/exit; repeat 20 times; test interruption, rapid ACT, movement exit, scene reset. No legacy code or artwork.
