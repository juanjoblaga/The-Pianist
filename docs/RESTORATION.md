# Restoration diary · dev/overnight-interaction-qa

Starting from 53b20e6. Main untouched. Godot 4.8 headless reproduced the station lock. Starting at the station spawn, move right for 28 × 16 ms, talk, dismiss and wait 650 ticks. Belén closed to 15.24 px. Walking left for 20 ticks moved 0 px. After reciprocal clearance and a separation-only recovery check the same run held 28.04 px and moved 36.16 px.
 
The former bounds excluded the balcony and an entire bathroom. Layout now describes foot limits, fixtures, seating anchors and openings. F3 displays geometry. Pose owns rest, sleep and piano. R advances rest and Act exits. Two joystick laps including 82 station conversations passed locally alongside smoke and interaction_regression. Run godot --headless -s tests/journey.gd after import. Add -- --capture with a real display instead of headless for rendered frames.

No new artwork integrated. C01 remains the master. Existing M2 art and transformed poses are blocking only. Pending visual review, authored poses, environment layers, physical Android tests and export evidence. No new approvals or rejections.

## 59d6935 · first capture review

GitHub Actions runs 53285720012 and 53285720034 passed. Inspected 16 Godot frames. Fixed the contaminated threshold strip, eased bed and kitchen clearance, added local light, contact shadows, station sign and foreground railing. Extended journey with pause, walking into dialogue and a sofa rear view. Review F01 v1 (156 × 75 teal sofa) in tests/review only. Excluded from import with .gdignore. C01 standing is the supplied comparison sheet. F01 needs manual pixel cleanup and front/back separation before integration. No approval inferred. M2 backgrounds are still the base, M2 actors remain visibly different from C01. The temporary back-facing piano stand-in, rotated sofa pose and upright bed pose need new rigs. Sound toggle has no sound engine attached. No device or installation test yet.
