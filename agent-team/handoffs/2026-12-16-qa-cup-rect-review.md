---
from: qa
to: student
column: release
date: 2026-12-16
---
# T22 held-cup panel v2.3 + v2.4 (Menu style, rectangle, bare name): independent QA review

From: QA (fresh context, did not write the code or tests). To: student. Date: 2026-12-16.
Saved by the coordinator from the QA reviewer's report, because the reviewer has no write permission. Content is the reviewer's; nothing was added.

The reviewer did not edit game code, tests, specs or captures. Scratch files only in the session scratchpad (a PNG decoder and one probe script, run with `--script` from the scratchpad; nothing was placed under `godot/`). Captures in `godot/test-output/t22/` were read, not regenerated.

Target: working tree on `main` @ 61786da4e3414d22bbed0af558cc7eef4555b26c. sha256 match both Tech notes: main.gd 69f5a73e…39ce, held_cup_art.gd 946792b4…5e76, game.gd f6b9a06d…a20a22, held_cup_ui.gd 1659487e…d41b, README.md 9affe9bb…79f1, menu.json 08b9004c…6075ad.

## Summary verdict
**One blocking finding** (Finding 1: Standard Sparkling Water is named before its last bench step). One should-fix/ratify (Finding 2: the rectangle outline's pixel columns). The knowledge boundary holds, standardDrinks equals the base MENU, capacity is catalog-derived, and the footer fit and CP-21 rows are otherwise correct.

## Test results (reproduced by QA)
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` (pwsh not installed). Exit 0.
- `GODOT NATIVE: 879 checks / 0 failures`
- `GODOT UI: 312 checks / 0 failures (synthetic input; physical devices pending)`
- `PRESSURE REVIEW: 21 checks / 0 failures`
- WEEK: pilot=false cash=140; pilot=true guess=false cash=161; guess cash=177; fake-provider requests=39 accepted=39 maxInputBytes=2104 (Tech reported 2105; both under the 2,400 bound); scripted vs agent no-key equal=true; delayed-2.5s accepted=39 interrupted=0.
- `T22 PIXEL CHECK y213 x80=8ee9c9 x200=8ee9c9`. `T22 BARE NAME WIDTHS` match the Tech note (Whiskey Highball 86.47@10 → drawn @9).
- No SKIPPED lines printed.
- QA probe (`probe_water.gd`, Standard, engine inputs; output quoted in Finding 1).
- QA pixel decode (pure-Python PNG reader) of cap-cup-handed-back-partial, cap-cup-recommend-half, cap-cup-both (P1 and P2), cap-cup-table1-card.

## Findings

### 1. BLOCKING — Standard Sparkling Water named before bench step 6 is done
- Code: `game.gd:1345` `var min_step=3 if guessing() else 6`. In Standard, `resolve_order` steps 4, 5 and 6 are all workbench presses (`geometry.gd:5` STEPS index 4–6 = "work"; `game.gd:838`). A drink is complete only at prepStep 7 (`game.gd:881`). Sparkling Water has no garnish, so its `consumed` already equals the recipe at prepStep 6. Gin & Tonic is safe only because the leaf portion is missing until 7.
- Rule: 7.5a "In Standard require the legacy bench prep steps to have completed for the exact name"; 7.6 item 4 rejected "stage unfinished preparation … The name disappears"; CP-11b "When: … the mode's preparation complete"; CP-21 "Partial glass, Standard … No footer until step 6".
- Failure case (QA probe, Standard, water order, engine inputs glass → ice → materials → slot-1 → 2 bench presses → pick up):
  `water bench press 2 prepStep=6 order=6 exact=water` / `water held=true prepStep=6 exact(held)=water` / `water deliver at prepStep 6 -> status=preparing` (delivery refused). Control: `gin … prepStep=6 exact=` (empty), then `prepStep=7 … exact=gin`.
- Effect: the held panel shows "Sparkling Water" and the highball (`main.gd:1705-1708`) on a glass that still needs a bench press and cannot be served. The same applies if a player measures the water recipe on any Standard order.
- Pilot recommend is not affected: `set_step` turns 6 into 7 when the finishing stage is empty (`game.gd:1120`). So a recommend glass at prepStep 6 always has garnish portions still missing.
- Why the tests miss it: the Standard checks put prepStep 5 on a finished Gin & Tonic that already holds the leaf, an engine-illegal state (`held_cup_ui.gd:389-390`, `:911`). Sparkling Water is only checked at prepStep 7 (`:846`). No test stages Standard prepStep 6.

### 2. SHOULD FIX (or Design amends CP-04b / 7.6 item 7) — rectangle outline is painted at columns 9/51 and rows 27/84
- Code: `cup_vessel_edge` draws a 1 px `draw_polyline` on integer coordinates x 10 / 52 and y 28 / bottom (`main.gd:1857-1860`, `held_cup_art.gd:39`). Godot puts each such line into the pixel to its left or above it.
- Evidence (decoded, panel-local; identical in cap-cup-recommend-half, cap-cup-handed-back-partial, cap-cup-both P1, cap-cup-table1-card):
  - Column 9 holds solid `668789` (coral `ae433d` when handed back) on every row 27–84. Column 10 shows the well `f5e5c1` on rows 28–76.
  - Column 51 holds solid edge colour and column 52 shows the well.
  - The top edge is on row 27, the bottom edge on row 84 (row 74 for courtesy).
  - So the left edge has a 1 px well-coloured gap between outline and fill and the right edge has none.
  - At row 84 the outline at (9,84) and (51,84) sits next to the well-arc antialias pixels at (8,84) `edd4a8` and (52,84) `ebd1a3`. Spec §7.8 rejected the x 9–53 extents for exactly this reason ("antialiasing could touch the well edge").
- Rule as written: 7.6 item 7 "Painted outline ink on every row y 28–85 lies in x 10–52 … within 0.5 px antialiasing"; rejected "outline ink at x ≤ 9". Column 9 is fully opaque, not antialiasing, so as written the rectangle does **not** meet item 7 / CP-04b. It meets them only on the recorded primitive bounds (9.5–52.5) that the test and the Tech note use (`held_cup_ui.gd:761-773`).
- Severity reasoning: cosmetic (no CP-18 breach: everything stays inside the well and panel). CP-04b's "1 px perimeter on the extents" leaves room for interpretation. Route to Tech for a half-pixel alignment, or to Design to restate the convention. The same convention probably applies to the v2.3 profiles; QA checked only rectangle captures.

### Test-coverage gaps (implementer-written tests; non-blocking unless noted)
- a. **Should fix.** Nothing checks that the engine's recommend pour sets `heldCupShakePoured` (`game.gd:1188`). Both tests set it by hand (`held_cup_ui.gd:384`, `:925`). From grep, this is the only write and the only read is `game.gd:1348`. Deleting line 1188 would leave the suite green, and recommend Daiquiri, Margarita and Espresso Martini would never be named. QA did not run the mutation (it would require editing game.gd).
- b. **Should fix (Finding 1).** No engine-legal Standard prepStep 6 case. The step-5 cases are engine-illegal (leaf present). The message "balloon and name at step 6" (`:913`) is actually staged at prepStep 7 (`main.gd:2008`).
- c. Item 7 is checked only through the `vessel_edges()` helper and recorded bounds, never against capture pixels, which is how Finding 2 got through. The rejected "fill outside x 11–51" has no fixture that fails it.
- d. Item 3: "Layout limit" is tested only for 12 segments (`:207-211`). More than 8 visible legend groups (the 7 px icon limit, `main.gd:1729`) has no test.
- e. Item 8: the expected size and ellipsis come from the renderer's own `cup_text_width` and `cup_ellipsize` (`:851-854`). That is partly self-referential, but it is acceptable because CP-11b defines width by that function. The independent part is the painted-ink lane check (`:860`).
- f. Recommend Daiquiri fixture sets prepStep 6 (`:925`), but the engine gives a Daiquiri prepStep 7. This is harmless, but it is not engine staging.
- Covered with distinguishing or rejected cases:
  - Item 7: Standard, recommend, guess, spare and filled courtesy, plus a rejected balloon, rocks and courtesy-ice.
  - Item 8: 11 names, prefix scan, ellipsis only when the name is too wide at 9 px, Negroni without the orange.
  - Item 9: guess gin → gin+tonic; order invariance in all three modes; overflow; both handed-back states; courtesy is not a highball; the shaker is not the rectangle.
  - Items 3–6 as before.

## Checks that passed (QA evidence)
- **Knowledge boundary.**
  - The guess path picks segments through `guess_cup_segments` (item.recipe only), `main.gd:1704`. Vessel and name come only from `held_cup_exact_recipe` (`main.gd:1705-1708`), which reads no order (`game.gd:1340-1358`). Courtesy is fixed to the rectangle (`:1689`).
  - The exact fact is called only at `main.gd:1705`. It changes no delivery, tip, stock, ledger, unlock or model input. The WEEK lines are unchanged. The CP-17 read-only test passes.
  - The guess-invariance tests pass.
- **Exact naming.** Full recipe including garnish portions (Mojito's `mint:2` includes its finishing mint; Old Fashioned's orange and cherry). The size check rejects extras. Pilot shake/pour is checked through `shaken` (guess) or `heldCupShakePoured` (recommend). All 11 names are nameable. The only misnaming is Finding 1.
- **standardDrinks** equals base `game.gd:18` (`git show 61786da`) byte for byte in names, prices and portions. The menu.json diff is +17 lines (one block added). No live ratio changed.
- **Grow capacity** is the catalog max (`main.gd:1640-1643`; 6 live, 8 for the mutated fixture). The "Layout limit" thresholds (`main.gd:1729`) match "segment ≥ 4 px" (more than 11.75 segments) and "icon ≥ 7 px" (more than 8.57 groups).
- **Footer fit** uses max(advance, ink) (`main.gd:1657-1661`). Order is 10, then 9, then 9 with an ellipsis (`:1672-1676`). It is painted at `labelSize` (`:1977`). There is no prefix path.
- **`_profile_left` linear** (`held_cup_art.gd:45-53`): every CP-04a cross-section value is exact at y 28/33/66/75/85. Tests assert rocks 7–55 at y 28 and 12–50 at y 85, and shaker 7–55. CP-04a's "short rounded transitions" are not met; spec §6 (line 503) already lists this as open.
- **CP-21 rows**: correct for every row except the Standard water case in Finding 1. The shaker is unchanged (R3-A). Courtesy is the rectangle with no ice band, filled with water from y 28 to 75 (R2-A).

## Notes
- README (`godot/README.md:105`):
  - "a 9×9 icon beside each group" is stale from v2. Legend icons are up to 10×10 (CP-04a; test `held_cup_ui.gd:324`).
  - "grows into 6 slots" should say catalog-derived.
  - The capture list omits `cup-overflow`, `cup-standard-finished` and `cup-table1-empty`.
  - The rest (rectangle, exact fact, bare name, shaker, courtesy) is accurate.
- `cup_label_size()` (`main.gd:1663`) is dead code.
- `heldCupShakePoured` now appears in `export_session` summary.service.items (`game.gd:1063`, schemaVersion still 22). It is not a model input. This is a telemetry note only.
- Spec text: CP-04b "Interior … y 29" conflicts with "Body y 28–75" and item 7 "fill in y 28–75". The implementation follows y 28–75. Design may want to tidy this.

## Not verified
- Physical keyboard or gamepad, human readability, any playtest, live model, remote CI.
- Which v2.3 assertions v2.4 changed: there is no copy of `held_cup_ui.gd` from before v2.4 (hash 7ce83d81…), so only the current text was read.
- Mutation tests (they would require editing the code under review).
- Pixels of the confirmed shapes and the shaker, beyond rectangle and courtesy.
- `cup-profiles-sheet.png` (not regenerated, as Tech noted).
- Whether a recipe still locked on the current day can be built and named in guess mode, given stock limits (not investigated; not a finding).

## Student decision
