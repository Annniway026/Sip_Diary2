---
from: tech
to: qa
column: release
date: 2026-12-16
---

## Scope

The creator requested a held-cup display polish to match the current native UI. The sources are the [T22 spec](../../design/HELD-CUP-PANEL-SPEC.md) v2 with the accepted CP-18 shadow constraint and the [Resin UI integration](2026-12-16-tech-to-qa-resin-ui.md). The base is `61786da4e3414d22bbed0af558cc7eef4555b26c`. The working tree already contained the Resin assets and UI integration, including changes to `main.gd` and `held_cup_ui.gd` and the untracked `held_cup_art.gd`.

The display borrows the service HUD's dark teal header and player badges and the recipe book's cream paper and gold edging. Each ingredient icon has a swatch matching its segment. The 9 px icons move from local x 44 to x 56 to accommodate the swatches. The glass keeps its v2 dimensions and ingredient art palette. The shaker uses one taper for the interior, portions, dividers and outline. The formed drink name sits on a framed paper footer. The existing working copy omits guest numbers in the header and return flag. `cup_customer_number()` attributes that decision to the creator on December 16, and the existing CP-06 and CP-13 tests assert the omission. This polish uses that working-copy wording. Section 7.0's deferred layout, palette and rim proposals are outside this polish.

## Source inputs

| File | Working-copy SHA-256 |
|---|---|
| [main.gd](../../godot/scripts/main.gd) | `12c2c0685e2b2108b27807091a9fef8ddf4b5eedb2e4649275af1ef0113c3516` |
| [held_cup_art.gd](../../godot/scripts/held_cup_art.gd) | `ccc7a72317a2d27afa9e2db2c847e2719854994e994747aac15bd964997ec877` |
| [held_cup_ui.gd](../../godot/tests/held_cup_ui.gd) | `cc8ca6a03fcccf8f0a3f16a5cb10e1cb56350155e2b444fbadbac5e4f7884a43` |

Review the held-cup constants and drawing functions in `main.gd`, including the icon position, text fit and paint bounds. Compare the shaft fills and lines with `shaker_band()` in `held_cup_art.gd`. `held_cup_view()` still supplies the same item-derived view to the drawing layer. The six-group fixture in `held_cup_ui.gd` checks non-overlap and an adjacent swatch with the matching ingredient colour.

## Independent review

The fresh, read-only QA reviewer reported no blocking findings after inspecting the view and draw paths, tests and seven captures. QA noted the pre-existing mismatch between the spec's guest-number wording and the Resin working copy, documented above. QA also confirmed that a shaker garnish can still overlap the cap in the existing v2 rim positions. That case is covered by the deferred CP-20 proposal. The reviewer did not run the native suite.

## Capture evidence

Godot 4.5.2 regenerated all ten [T22 screenshots](../../godot/test-output/t22/) at 960×540 with the compatibility renderer and an authored guest session. Capture flags were `--resolution 960x540 --audio-driver Dummy --path godot --log-file <absolute-path> -- --capture=<png> --screen=<screen>`. On the freshly captured Table 1 pair, the adjacent rows and columns had zero differing pixels, and the comparison across the dialogue card's top edge had zero differing pixels. The region inside the panel changed in the held frame.

## Native verification

`pwsh -NoProfile -File tools/test-godot.ps1` exited 0 under Godot 4.5.2. Native passed 878 checks, UI passed 253, and pressure review passed 21. The UI run read the fresh Table 1 pair and reported `y213 x80=8ee9c9 x200=8ee9c9`. The three week runs reproduced ticks and cash of 16887/140 (21 payments), 17067/161 and 17040/177. The fake-provider week accepted 39 of 39 requests, and scripted and no-key outcomes matched. Live models, physical input devices, human playtesting and remote CI were outside this run.
