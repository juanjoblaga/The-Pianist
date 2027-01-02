# The Pianist: New Beginning — individual asset approvals (proposal)

Status: **C01 design direction selected; no production-ready graphics approved**.
This plan replaces bulk scene illustration as the driver of visual development.
It does not authorize importing previous-game code or artwork.

## Rules
- **One asset at a time.** Present an isolated concept on a neutral/checkerboard background, its in-game-size preview beside a fixed reference character, and the intended scene position. Do not mix multiple unapproved assets in one scene.
- **Approval states:** NOT STARTED → DRAFT FOR REVIEW → REVISION REQUESTED or APPROVED → IMPLEMENTED → IN-GAME QA PASSED.
- An approval covers exactly one named asset and revision. No automatic approval of related props, scenes, variants or portraits.
- Never integrate or overwrite a previously approved asset without another explicit approval.
- All new designs must be original. Old-game visuals and the current prototype screenshots may inform *preferences*, never be copied as files or traced.
- The style must be consistent across character sprites, portraits, props, floor/wall tiles, architectural backgrounds, perspective and lighting.
- Tentative technical contract from M2: 640×360 virtual viewport; 32×32 tile grid; 48×64 directional actor frames; 192×192 portrait source. **These numbers are not final until a reference character and scale test are approved.**
- For every furniture item, check rear/front draw layers and transparent occlusion, footprint collision, accessible sit/act anchor, and a valid stand-up destination.
- Final acceptance includes a real-device check of world position/feet anchor, depth sorting, animation directions, and interaction.

## Review queue
| ID | Asset | Status | Notes |
|---|---|---|---|
| C01 | Pianist world character and proportions (front/side/back) | DESIGN DIRECTION APPROVED | User selected second concept sheet (2027-01-02). Curly dark-brown hair, black open-collar clothing, rounded expressive proportions. This approval is for the visual concept only; final 48×64 directional pixel frames and engine integration are not yet approved. |
| C02 | Pianist movement and seated animations | NOT STARTED | After C01. |
| C03 | Pianist facial portrait | NOT STARTED | Must match C01. |
| C04 | Belén world character and proportions | NOT STARTED | Auburn curls, coat, measuring tape, skirt, boots. |
| C05 | Belén movement and seated animations | NOT STARTED | After C04. |
| C06 | Belén facial portraits/expressions | NOT STARTED | Must match C04. |
| E01 | Apartment floor tiles | NOT STARTED | Scale, wood grain, perspective. |
| E02 | Apartment walls/window/doors | NOT STARTED | Depth rules. |
| P01 | Teal sofa | NOT STARTED | Front and back occlusion; sitting. |
| P02 | Upright piano and bench | NOT STARTED | Play animation and collision. |
| P03 | Blue-patterned bed | NOT STARTED | Sitting and standing. |
| P04 | Coffee table | NOT STARTED | Original detail and scale. |
| P05 | Dining table and chairs | NOT STARTED | Seating logic. |
| P06 | Kitchenette | NOT STARTED | Modular object, not painted into floor. |
| P07 | Shelves, lamps, plants | NOT STARTED | Review separately within this group. |
| E03 | Apartment assembled scene | NOT STARTED | Only approved parts; depth test. |
| E04 | New Islington ground/streetscape | NOT STARTED | Perspective matches E03. |
| P08 | Exterior bench | NOT STARTED | Sitting/standing. |
| P09 | Tram stop, machine, trees and facades | NOT STARTED | Review each separately. |
| E05 | New Islington assembled scene | NOT STARTED | Only approved assets. |
| U01 | HUD and dialogue interface | NOT STARTED | Review after character/palette reference. |

## Approved direction and outstanding C01 review
- User selected the **second** character-design concept: curly brown hair, black open-collar clothing, expressive but natural proportions.
- A follow-up visual review board shows eight facings, a rightward walk concept, sofa/piano/bed poses, and expressive portraits. This is **concept artwork only**. It must not be used directly as a spritesheet: source frame dimensions, transparency, exact tile alignment, alpha, repeated facial identity, orientation and physical animation have not been verified.
- Review and separately approve movement and sitting frames before producing/importing final 48×64 directional sprites.

## QA checklist for each approved asset
1. Exact native dimensions and transparent pixel edges.
2. Same outline size, pixel density, perspective, palette and direction of light.
3. Foot/contact point where expected; collision fits visible geometry.
4. No actor hovering in front of furniture that should occlude them.
5. Art and collision tested in the game and on Android.
6. Asset ID, version, screenshot, approval and implementation commit recorded.

## Known technical blocker
Sitting currently places the actor inside furniture collision geometry. The separate draft PR #11 fixes stand-up by restoring the pre-sitting valid world position and adds regression tests. No change to artwork is part of that PR.
