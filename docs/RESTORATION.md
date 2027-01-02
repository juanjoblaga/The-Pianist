# Restoration diary · dev/overnight-interaction-qa

Starting from 53b20e6. Main untouched. Godot 4.8 headless reproduced the station lock. Starting at the station spawn, move right for 28 × 16 ms, talk, dismiss and wait 650 ticks. Belén closed to 15.24 px. Walking left for 20 ticks moved 0 px. After reciprocal clearance and a separation-only recovery check the same run held 28.04 px and moved 36.16 px.
 
The former bounds excluded the balcony and an entire bathroom. Layout now describes foot limits, fixtures, seating anchors and openings. F3 displays geometry. Pose owns rest, sleep and piano. R advances rest and Act exits. Two joystick laps including 82 station conversations passed locally alongside smoke and interaction_regression. Run godot --headless -s tests/journey.gd after import. Add -- --capture with a real display instead of headless for rendered frames.

No new artwork integrated. C01 remains the master. Existing M2 art and transformed poses are blocking only. Pending visual review, authored poses, environment layers, physical Android tests and export evidence. No new approvals or rejections.
