# Restoration diary · dev/overnight-interaction-qa

Starting from 53b20e6. Main untouched. Godot 4.8 headless reproduced the station lock. Starting at the station spawn, move right for 28 × 16 ms, talk, dismiss and wait 650 ticks. Belén closed to 15.24 px. Walking left for 20 ticks moved 0 px. After reciprocal clearance and a separation-only recovery check the same run held 28.04 px and moved 36.16 px.
 
The former bounds excluded the balcony and an entire bathroom. Layout now describes foot limits, fixtures, seating anchors and openings. F3 displays geometry. Pose owns rest, sleep and piano. R advances rest and Act exits. Two joystick laps including 82 station conversations passed locally alongside smoke and interaction_regression. Run godot --headless -s tests/journey.gd after import. Add -- --capture with a real display instead of headless for rendered frames.

No new artwork integrated. C01 remains the master. Existing M2 art and transformed poses are blocking only. Pending visual review, authored poses, environment layers, physical Android tests and export evidence. No new approvals or rejections.

## 59d6935 · first capture review

GitHub Actions runs 53285720012 and 53285720034 passed. Inspected 16 Godot frames. Fixed the contaminated threshold strip, eased bed and kitchen clearance, added local light, contact shadows, station sign and foreground railing. Extended journey with pause, walking into dialogue and a sofa rear view. Review F01 v1 (156 × 75 teal sofa) in tests/review only. Excluded from import with .gdignore. C01 standing is the supplied comparison sheet. F01 needs manual pixel cleanup and front/back separation before integration. No approval inferred. M2 backgrounds are still the base, M2 actors remain visibly different from C01. The temporary back-facing piano stand-in, rotated sofa pose and upright bed pose need new rigs. Sound toggle has no sound engine attached. No device or installation test yet.

## ccef920 · second review

Actions 53286101241 and 53286101319 succeeded. Inspected 17 normal and debug frames plus a separate F01 comparison. Verified the downloaded 0.3.1 debug APK checksum and absence of review assets. Doorway floor corrected. C01 and the proposed sofa have stronger definition than the M2 placeholders. The station is still sparse. No physical Android run.

## 0.3.2 changes under test

Add wrap and pagination with Back cancellation, a short synthesized UI click controlled by Sound, keyboard input and two-pixel reachability checks. No music. Local 4.8 headless reached 19,589 home and 15,515 outside samples, all eight keyboard vectors passed. Staged F02 v1 upright and F03 v1 blue bed in ignored review folder only. Need individual decisions, keyboard and stool registration, bedding masks, palette and pixel cleanup. No production substitutions.

## f795075 · 0.3.2-dev · version code 5 · 2 January 2027

[QA and frames](https://github.com/juanjoblaga/The-Pianist/actions/runs/53286398994) · [Android export](https://github.com/juanjoblaga/The-Pianist/actions/runs/53286399003) · [artifact ZIP with APK](https://github.com/juanjoblaga/The-Pianist/actions/runs/53286399003/artifacts/18460428652). Artifacts expire. A separate APK copy was delivered in chat.

SHA-256 69046ad85a8b3e5ec052e22f925d36ec51ed573287fbe61abd32db9a46885e49. Exported archive CRCs and hash verified. Binary manifest com.thepianist.newbeginning, version 5, 0.3.2-dev. Debug certificate fingerprint matches CI 0.2.0 (version 2) from run 53249692576. Did not install. ARM64. No candidate images or review folder in APK.

Godot 4.4.1 on CI and local 4.8 passed smoke, interaction_regression, access and journey. QA used Xvfb for real Godot viewport capture. Driver reported unavailable VSync. Simulated ScreenTouch/Drag events were dispatched to the game's input handler with controlled time steps, not physical touches. Two laps from spawn, no position injection in journey. Bathroom, balcony, chairs, beanbag, sofa, bed, duvet, piano, kitchen and dining perimeter, street, bench, Belén, return. 82 conversations with four approaches, rapid repeat, cancellation, walking away and patrol wait. Separate long text and Android Back notification checks. Access checks static 2-pixel flood fill and parsed keyboard events. Automated results do not establish device performance, subjective control feel or real OS behavior. Audio driver was dummy.

Reviewed 18 native gameplay/debug captures and a separate F01/F02/F03 C01 composition. The long-text continuation label is close to the last line. Balcony rail reads more clearly but chair clearance remains tight. The low layer behind the piano stool is visible in the review. The M2 exterior is sparse and the M2 portraits, actors and baked rooms remain far below the reference. The static review is more convincing but is not playable art. C01 remains the master reference. No new asset approved or rejected.

### Next work

1. Test the direct APK on Android with simultaneous fingers, Back, suspend/resume and screen insets. Verify both thresholds and walking away from the NPC. Check sound feedback on a real driver.
2. Review each furniture direction separately. Rebuild background into modular floor, walls, actors and cutouts. Separate seat backs, lips and duvet. Clean key spacing and align stool, shoulders and hands.
3. Produce C01-matched walk and action frames and matching Belén and portrait candidates. Replace placeholder posture transforms only after approval. Rebuild station architecture, street depth and atmosphere, then retest.
4. Keep this branch isolated. No release approval, no merge. Visual milestone remains open.

## Visual preview 0.4.1 · isolated branch dev/visual-preview-04

See [VISUAL_PREVIEW.md](VISUAL_PREVIEW.md) for all changes since b8322bf, candidate inventory, Android and QA links, replay evidence, remaining work and limitations. Playable commit c5b86f9. No approval or merge.

## 0.5.0 refinement preview

See [REFINEMENT.md](REFINEMENT.md) for current branch, player-reported fixes, candidate-art inventory, screenshots and export/replay evidence. The preview is still isolated and awaits device playtesting and asset approval.
