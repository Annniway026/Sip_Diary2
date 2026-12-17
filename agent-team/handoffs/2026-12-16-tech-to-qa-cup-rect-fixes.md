---
from: tech
to: qa
column: release
date: 2026-12-16
---
## Use
Task T22 v2.4: fixes for the independent QA review [2026-12-16-qa-cup-rect-review.md](2026-12-16-qa-cup-rect-review.md). That covers Finding 1 (blocking), Finding 2 (should fix) and coverage gaps a, b, d and f, plus the README note and the dead `cup_label_size()`. The creator asked for the blocking finding and the should-fix items to be fixed together.

Rules: [design/HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2.4**, approved with V2-A, V3-A, R1-B, R2-A and R3-A. Sections used: 7.5a, CP-04b, CP-11b, CP-21, 7.6 items 3, 7 and 9, and the 7.8 rationale. The spec was not changed. The CP-04b "Interior … y 29" wording is left to Design. The earlier Tech notes are [2026-12-16-tech-to-qa-cup-rect.md](2026-12-16-tech-to-qa-cup-rect.md) and [2026-12-16-tech-to-qa-cup-menu.md](2026-12-16-tech-to-qa-cup-menu.md).

**Base and working tree:**
- Base: `main` at `61786da4e3414d22bbed0af558cc7eef4555b26c`. Nothing is committed.
- The tree already held a lot of uncommitted work (T20–T22, RB, service labels, resin UI, v2.3/v2.4 panel, `docs/status/G4-POST-DRAFT.md`, `evidence/UPDATE-PLAYTEST-LOG.md` and others). Only the five files below were edited.
- Hashes before this change match the QA review target: `game.gd` `f6b9a06d…a20a22`, `main.gd` `69f5a73e…39ce`, `held_cup_art.gd` `946792b4…5e76`, `held_cup_ui.gd` `1659487e…d41b`, `README.md` `9affe9bb…79f1`.
- **The tests below were written by the implementing agent (Tech), not by QA.** Please review them as part of the target.

### Changes (sha256 of the working copy)
| File | sha256 |
|---|---|
| `godot/scripts/game.gd` | `8a4ba7d7a19460f5e3fb52019fd7d4b02bc475e4ce677ced74ac1c82810741a2` |
| `godot/scripts/main.gd` | `b8585fa845726414a068ad223f38eaa8e1e4553320095c30c49d6932a4d1fc45` |
| `godot/scripts/held_cup_art.gd` | `2704efd346d92dee26f6b0b20b14e25a8659d12fcc581481aafd1d0bc3a83c66` |
| `godot/tests/held_cup_ui.gd` | `8e087a27e536aee3f30f3690aad374740298a9448906cc68e57a688eec63014d` |
| `godot/README.md` | `c186a53b7517ed98b5befa9827b5812d670a2e698170b9c5c96c1375a5a3d800` |

**Finding 1 (blocking): Standard Sparkling Water named before its last bench step.** `game.gd` `held_cup_exact_recipe()`: `min_step` is now `3 if guessing() else 7`. It was 6.
- Rule: 7.5a "In Standard require the legacy bench prep steps to have completed". CP-11b "the mode's preparation complete". CP-21 "No footer until" preparation is done.
- Standard finishes at prepStep 7: `resolve_order` index 6 is the third bench press, and only that press adds the Standard garnish.
- Pilot recommend also finishes at 7. `set_step(…,6)` becomes 7 when the finishing stage is empty, and the last finishing portion calls `set_step(…,7)`. So a correctly staged recommend glass at prepStep 6 always lacks a finishing portion, and moving the threshold from 6 to 7 changes no correctly staged recommend name. The engine-staged Margarita test below shows this.
- Guess mode is unchanged (3).
- Nothing else in `game.gd` changed. Delivery, tips, stock, unlocks, ledger and model inputs are as before, and the WEEK lines are identical.

**Finding 2 (should fix): rectangle outline in columns 9/51 and rows 27/84.**
- `main.gd`: `cup_vessel_edge()` has a rectangle branch. `cup_rectangle_outline()` paints the 1 px edge as four pixel-aligned `draw_rect` strips:
  - pixel columns **10 and 52**;
  - rows **28 and bottom − 1** (84 for an order glass, 74 for a courtesy glass), panel-local.
  - It is drawn last, so nothing paints over it. It is still recorded as one closed `"polyline"` primitive with painted bounds `Rect2(10,28,43,bottom−28)`.
- `cup_rectangle_glints()` puts the same lip, base and side marks on pixel centres: row 29, row bottom − 2, columns 12 and 50. Before, a 1 px line on integer coordinates landed one pixel up or left, and the lip glint painted over the top outline.
- `held_cup_art.gd`: new `mirror_x(profile)`. It returns 63 for `rectangle` and 62 for everything else. So the rectangle's outer pixel boundary is x 10–53, and fills at inset 1 cover x 11–52, which is **pixel columns 11–51**. Both sides now meet the outline with no well gap.
- Decoded from the new `cap-cup-both.png`:
  - P1: columns 10 and 52 are `668789` on every row 28–84. Columns 9 and 53 are the well `f5e5c1` on rows 28–83. Column 11 and column 51 hold the same fill (`fffbed` at rows 29–30, ice `c1e5f4` at rows 75–80). Row 85 is unpainted, so the well border pixels `e7ca98` at (10,85) and (51,85) are intact.
  - P2 (water): the same columns, rows 28 and 74, and water `428cbe` from column 11 to column 51.
- **Rows: decision recorded for review.** I put the bottom edge on row 84, not row 85. A first pass painted row 85, and the decode showed it overwrote the well's border pixels at (10,85) and (52,85) at the bottom corners. That is the contact spec 7.8 rejects ("antialiasing could touch the well edge"). Row 84 also matches CP-04b's stated height (y 28–85 = 57 px) and item 7 (no vessel ink at y 86–88).
- **Columns: alternative recorded for Design/creator.** I followed the task instruction: outline in columns 10 and 52, fills in 11–51. The well `Rect2(4,18,54,70)` covers columns 4–57, so its centre is column 30.5, while the rectangle's centre is column 31. As a result, at row 84 the right outline pixel (52,84) lands on the well's corner antialias pixel (`ebd1a3` in the empty frame). The mirror pixel (9,84) on the left stays untouched.
  - The alternative is outline columns **10 and 51** with fills in columns 11–50. It would sit exactly on the well's centre, match CP-04b's "42 × 57 px" and 7.8's "mirror about x 31, ~1.9 px clear on each side", and need no `mirror_x` change. It also meets item 7 as written.
  - It is a 1-pixel cosmetic choice. I did not take it because the instruction named column 52.
- **Confirmed CP-04a profiles and the shaker were not changed.** The same convention would move their recorded cross-section coordinates (for example, the rocks and shaker `vessel_edges` 7–55 assertions) and the centred stem and foot. The condition "only if it keeps their CP-04a cross-section values" was not met, so they keep the v2.3 polyline: 1 px lines on integer coordinates, as QA described for the old rectangle. Their pixel columns are still uninspected (see Not verified).

**Gap a.** New `recommend_shaken(drink)` stages a real Pilot recommend shaker pour through engine inputs: glass to the bench, shaker picked up, each `shaker_remaining` ingredient added with R, 8 shakes, pour, shaker home, glass picked up. The tests assert that the engine sets `heldCupShakePoured`. The QA-cited fixture at ~384 still sets the flag by hand on purpose. It is the "same counts without the engine pour stay unnamed" rejected case, now at prepStep 7.

**Gap d.** New `check_legend_group_limit()` for the 7 px icon limit. It uses the 9-slot catalog case, so the segment limit (more than 11.75) cannot be the cause.

**Gap f.** The recommend Daiquiri invariance fixture (~925) now uses `recommend_shaken("daiquiri")` and asserts the engine's prepStep 7. The check_labels Daiquiri fixture (~383) also moved from 6 to 7.

**Gap b and fixtures.**
- The engine-illegal Standard fixtures (prepStep 5 on a finished Gin & Tonic that already holds the leaf, ~389 and ~911) are gone.
- New `standard_bench(drink,presses)` and `standard_press(n)` use the `cup-standard-finished` input sequence: glass, ice, Ingredients, slot-1 put down, n bench presses, pick up.
- The recommend Negroni fixture now sets prepStep 7 when the orange (its last finishing portion) is added, as the engine does.
- The mislabelled "step 6" message now reads "rectangle at prepStep 6 … balloon and name at prepStep 7", and the check stages both states.

**README** (`godot/README.md` ~105):
- Legend icons are now "up to 10×10", with the "Layout limit" rule (more than 8 visible groups or more than 11 segments).
- Grow capacity reads "as many slots as the largest recipe body in the current catalog (6 today)".
- The rectangle's pixel columns are stated, and the exact fact names prepStep 7 for Standard and recommend.
- The capture list adds `cup-standard-finished`, `cup-overflow` and `cup-table1-empty`. `cup-handed-back-partial` was already listed.

**Dead code:** `cup_label_size()` is removed from `main.gd`. Grep found no callers in `godot/`. Only the handoff texts mention it.

### Tests added or changed (`held_cup_ui.gd`, UI runner 312 → 328, +16 checks)
| Check | What it distinguishes | Rejected or distinguishing case |
|---|---|---|
| Finding 1, Standard Sparkling Water (3 checks, `check_standard_water_steps`) | Engine-staged Standard water after 2 bench presses: prepStep 6, `consumed=={soda:1}`, `recipe=="water"`, `held_cup_exact_recipe==""`, no label, the rectangle (passes `rectangle_issues`), no footer. | **Rejected action:** delivering at that state is refused: the order stays `preparing`, the glass stays in hand at prepStep 6 and unnamed. **Distinguishing:** the third press gives prepStep 7, `"water"`, "Sparkling Water", the highball and one footer text. |
| Standard Gin & Tonic at prepStep 6 (replaces the step-5 checks in check_labels and check_vessel_by_state) | Engine staging: prepStep 6, `recipe=="gin"`, no garnish yet, unnamed rectangle with 2 filled. | One more engine press gives prepStep 7 with the leaf, the balloon and "Gin & Tonic". |
| Finding 2, item 7 on capture pixels (7 checks + 1 rejected, `check_rectangle_pixels`) | Reads `cap-cup-recommend-half`, `-standard`, `-guess-half`, `-handed-back-partial` (coral), `-both` P1 and P2 (water, bottom 75) and `-table1-card` (spare). Each must show: outline colour in columns 10 and 52 on every row 28..bottom−1 and across rows 28 and bottom−1; no outline-coloured pixel in columns 6–9 or 53–56, on row 27, or on rows bottom..88; and the same non-well, non-edge colour at columns 11 and 51 on fill rows. A missing capture prints `SKIPPED`, never a pass. | **Rejected:** the same checker on the recommend-half vessel moved one pixel up and left (the v2.4 raster QA decoded: column 9 and row 27). It reports "outline ink at x 9" and a side-row failure. Separately, before regenerating, the old captures failed all 7 checks with `outline ink at x 9 y 27` and `x10=f5e5c1`. |
| Item 7 primitive checker (`rectangle_issues`, updated for the new convention) | Outer edges are now x 10 and 53 (pixel boundary). The outline record is `Rect2(10,28,43,bottom−28)`. Fills and line endpoints are in x 11–52 (columns 11–51). Ink is refused at x < 10 or x > 53. The two Standard bands end at x 52, the water polygon is `Rect2(11,28,41,47)` and the cube lane is x 11.5–51.5. | As before: the balloon, rocks and courtesy-ice rejected cases are unchanged. |
| Gap a (3 checks, `check_recommend_pour`) | A real recommend Daiquiri pour: the flag is absent before the pour and `true` after it, prepStep 7 on order and glass, `consumed==recipe`, "Daiquiri", coupe. Recommend Margarita: after the pour, prepStep 6 with the flag set but salt missing, so an unnamed rectangle; the engine's salt add gives prepStep 7 and "Margarita". | **Distinguishing:** the same engine glass with the flag erased is an unnamed rectangle, and restoring it names it again. |
| Gap d (2 checks, `check_legend_group_limit`) | 9-slot capacity (mutated catalog). 8 distinct portions: 8 visible groups, no `layoutLimit`, 8 icons, no notice. | 9 distinct portions (more than 60/7): `layoutLimit`, a "Layout limit" text, no icon rects and no icon primitives, all inside the panel. 9 slots are within the segment limit. |

**Mutation checks (run by me, then reverted; hashes re-verified as listed above):** UI runner only.
- `min_step` back to 6: **2 failures**, both Finding 1 water checks. The G&T step-6 check still passes, as expected (leaf missing).
- `glass.heldCupShakePoured=true` removed from `resolve_shaker`: **3 failures** (gap a Daiquiri, gap a Margarita, item 9 recommend Daiquiri).
- `visible_groups>CUP_LEGEND.size.y/7.0` removed from `layoutLimit`: **1 failure** (gap d over-limit).
- Rectangle drawn with the old v2.3 polyline: **11 failures** (all item 7 primitive cases plus the coral rectangle).
- Pixel checks against the pre-fix captures (saved before regeneration): **7 failures**, 328 checks.

These are Tech checks, not an independent review.

### Results
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` (pwsh is not installed). **Exit 0.**

| Runner | Before (QA review) | Now |
|---|---|---|
| Native (`run_tests.gd`) | 879 / 0 | 879 / 0 |
| UI (`ui_smoke.gd`) | 312 / 0 | **328 / 0** |
| Pressure (`pressure_review.gd`) | 21 / 0 | 21 / 0 |

- WEEK lines are unchanged: pilot=false cash 140; pilot=true guess=false cash 161; guess cash 177; fake-provider requests 39 accepted 39, maxInputBytes 2105 (under the 2,400 bound); scripted vs no-key equal=true; delayed 2.5 s accepted 39, interrupted 0. No customer-model request field changed.
- Printed: `T22 PIXEL CHECK y213 x80=8ee9c9 x200=8ee9c9`. The `T22 BARE NAME WIDTHS` values are unchanged.
- No `SKIPPED` lines. Both earlier capture checks and the new rectangle pixel check ran on the regenerated captures.

**Captures:** all 13 in `godot/test-output/t22/` (git-ignored) were regenerated at 960×540.
- Command: `.tools/godot/Godot_v4.5.2-stable_win64_console.exe --path godot --resolution 960x540 -- --screen=<screen> --capture=<abs>/godot/test-output/t22/cap-<screen>.png`, with `APPDATA=<repo>/.tools/user-data`.
- Each printed `WINDOW (960, 540) / VIEWPORT (960.0, 540.0)` and exited 0.
- They were regenerated three times during the work: after the first outline change, after the glint fix, and after moving the bottom row to 84. The suite above ran on the final set.
- sha256 prefixes: book `4c6baf457e02`, both `40932c52cebb`, guess-formed `364fb8bf3b84`, guess-half `097c1058bcf3`, handed-back-partial `50c359099812`, handed-back `e5474235d8d6`, overflow `5502c02c6c9e`, recommend-half `cd065309a70d`, shaker `e316acfaf967`, standard-finished `22548b5b53e9`, standard `ee6f986dfbd7`, table1-card `79c6697a04e3`, table1-empty `fd4cfda380ab`.
- `cup-profiles-sheet.png` was not regenerated (there is no generator).

### Not verified
- **No independent review yet.** Every check above was run by the implementing agent.
- **Column choice (10/52 vs 10/51)**, recorded above. The current raster touches the well's corner antialias pixel at (52,84) on the right only. Design or the creator should decide whether to keep it or take the well-centred 10/51 alternative.
- The confirmed CP-04a shapes and the shaker keep the v2.3 polyline outline, so they presumably still land one column left and one row up. Their pixels were not decoded.
- `cup-both` P1 in the capture shows the gin band (`438e8a`, rows ~67–74) in grow mode. I did not otherwise re-inspect the captures by eye beyond the decoded rows quoted above.
- Physical keyboard or gamepad, human readability, playtest, live model and remote CI were not checked. Everything is offline and synthetic, from one Windows machine (Compatibility renderer).
- The native runner has no new check. The Finding 1 regression lives in the UI runner, which drives the real engine through `main.gd` capture inputs.

### Request
Please do a fresh-context independent QA re-review of these fixes against spec v2.4 (7.5a, CP-04b, CP-11b, CP-21, 7.6 items 3, 7 and 9):
- whether Finding 1 is closed in Standard and Pilot recommend without changing delivery, tips, stock, unlocks or model inputs;
- whether the pixel-level item 7 check and its rejected case distinguish the old and new rasters;
- whether the new engine-staged fixtures replace every engine-illegal fixture QA cited;
- the rows and columns decision above.

Return blocking findings for correction. QA should not patch the review target.

## Student decision

2026-12-16, creator, in the development chat, asked whether the rectangle's right outline should sit in column 51 (centred) or column 52 (spec text as written): "Our goal now is to finish G4 quickly. Don't change it for now; this can be discussed later." (translated from Chinese).
Recorded as: the outline stays at columns 10 and 52 as implemented. The 10/51 alternative is deferred, not rejected. No QA re-review decision is recorded here.

2026-12-16, creator, asked whether to run the fresh-context QA re-review of these fixes now or skip it for G4: "Skip it for now" (translated from Chinese).
Recorded as: the fixes are accepted on the implementer's results and the coordinator's re-run (native 879/0, UI 328/0, pressure 21/0, exit 0) without an independent QA re-review. The earlier fresh-context review ([2026-12-16-qa-cup-rect-review.md](2026-12-16-qa-cup-rect-review.md)) covered v2.3 + v2.4 before these fixes. Not reviewed independently: the step-7 threshold change, the pixel-aligned rectangle outline, the 16 new checks, and whether the confirmed CP-04a shapes and the shaker also paint one pixel left and up.
