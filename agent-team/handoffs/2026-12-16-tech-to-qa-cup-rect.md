---
from: tech
to: qa
column: release
date: 2026-12-16
---
## Use
Task T22 revision v2.4: the rectangle vessel and the bare-name footer.

Rules: [design/HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2.4**, section 7.8 (CP-04b, CP-11b, CP-21) and the 7.6 items 7–9, approved with R1-B, R2-A and R3-A [C-1216-CUPd, C-1216-CUPe] (spec 7.7). The design handoff is [2026-12-16-design-to-tech-cup-rect.md](2026-12-16-design-to-tech-cup-rect.md). The v2.3 implementation note is [2026-12-16-tech-to-qa-cup-menu.md](2026-12-16-tech-to-qa-cup-menu.md).

**Base and working tree:**
- Base: `main` at `61786da4e3414d22bbed0af558cc7eef4555b26c`. Nothing is committed.
- The tree already held a lot of uncommitted work (T20–T22, RB, service labels, resin UI, the v2.3 panel). This note covers only the v2.4 changes in the four files below. No other file was edited. `game.gd` is unchanged: naming logic, segmenting, CP-12 reads, delivery, ledger and customer-model inputs are as in v2.3.
- Hashes before this change: `main.gd` `15db5240…68cf17`, `held_cup_art.gd` `c327f677…d55b`, `held_cup_ui.gd` `7ce83d81…fa5f`, `README.md` `8ce57f89…a461`.
- **The v2.4 tests in `held_cup_ui.gd` were written by the implementing agent (Tech), not by QA.** Please review them as part of the target.

### Changes
Hashes are sha256 of the working copy.

**`godot/scripts/held_cup_art.gd`** (`946792b4…5e76`)
- New `PROFILES.rectangle = [10,10,10,10,10]` (CP-04b). Through the existing `vessel_edges()` (mirror about x 31) this gives outer x 10–52 at every depth, interior x 11–51 at inset 1, as the spec's implementation hint suggests.

**`godot/scripts/main.gd`** (`69f5a73e…39ce`)
- `CUP_NEUTRAL_PROFILE="rectangle"` (line 1622) is the view's default profile. An order glass keeps it until `game.held_cup_exact_recipe(item)` names a recipe; then `CUP_RECIPE_PROFILES` gives the confirmed shape, with rocks for Negroni and Old Fashioned (R1-B, CP-21). The courtesy glass uses the rectangle (R2-A, line 1689). The shaker still sets `"shaker"` (R3-A). The order never sets the shape. `public_cup_segments()` still sets segment count in Standard and recommend (v2 unchanged).
- The courtesy glass has no ice band, so its body ends at y 75 through the existing `bottom` logic in `draw_held_cup()`. No stem or foot is drawn: the stem and foot branch in `cup_vessel_edge()` covers only balloon, coupe and martini. The cream lip glint (y 29, x 12–50), the side reflections (x 12 and 50) and the warm base line (bottom − 1.5, x 12–50) come from the existing inset-2 helpers applied to the rectangle.
- CP-11b: `view.label` is exactly `MENU[id].name` (line 1708). `fit_cup_label()` (line 1672) now returns `{text, px}`: 10 px if max(advance, ink) at 10 px ≤ 86, otherwise 9 px, otherwise 9 px with "…". It has no prefix-drop path. The view carries a new `labelSize`, and `draw_held_cup()` paints at that size (line 1977), so an ellipsized name can never be drawn at 10 px.
- New capture screen `cup-handed-back-partial` (line 2022): the same engine-legal staging as `cup-handed-back`, but with gin only. The guest hands it back, so it shows the incomplete handed-back glass (spec 7.6, v2.4 captures).
- `cup_label_size()` (line 1663) is no longer called by the game or the tests. I left it in place because deleting it is not part of v2.4.

**`godot/tests/held_cup_ui.gd`** (`1659487e…d41b`)
- Updated assertions (the Design handoff list, checked against the file): "= Gin & Tonic" → "Gin & Tonic" in CP-13, CP-08 H7-C and the Standard exact check. "= Daiquiri" → "Daiquiri" twice. "= Negroni" → "Negroni" twice. The incomplete Negroni's `profile=="rocks"` → `"rectangle"`. The coupe and balloon checks are unchanged. `check_footer_widths()` now reads `view.labelSize` instead of calling `cup_label_size()`. No other existing check was changed. No existing test asserted the courtesy profile.
- New `check_rectangle_geometry()`, `check_bare_names()` and `check_vessel_by_state()`, called at the end of `run()`. Their helpers are `standard_glass()`, `vessel_primitives()`, `footer_primitives()` and `rectangle_issues()`. See the table below.

**`godot/README.md`** (`9affe9bb…79f1`): the held-cup paragraph (line ~105). The "= Drink" footer and `item.recipe` naming are replaced by the rectangle, the exact fact and the bare name. The spec reference is now v2.4 and the capture list includes `cup-handed-back-partial`.

**`godot/test-output/t22/`** (git-ignored): 13 captures regenerated at 960×540 (`--resolution 960x540`, `APPDATA=<repo>/.tools/user-data`). These are the 12 requested plus `cap-cup-handed-back-partial.png`. Each log printed `WINDOW (960, 540) / VIEWPORT (960.0, 540.0)` and exit 0. A first pass without `--resolution` produced 1920×1080 images (the project's window override). Those were overwritten and were not used for the results below.

### Tests added (spec 7.6 items 7–9)
`rectangle_issues(player, bottom, courtesy)` checks the drawn primitives of the last frame:
- profile is `rectangle`;
- `vessel_edges()` gives outer x 10 and 52 (±0.5) on every half-pixel row from y 28 to the bottom;
- exactly one outline polyline in the glass-edge colour (coral if handed back), with ink bounds `Rect2(9.5, 27.5, 43, bottom − 27)` panel-local;
- every fill, band, ice and facet polygon lies in x 11–51;
- every line at y ≥ 27.5 has endpoints in x 11–51;
- no outline ink at x ≤ 9 or x ≥ 53;
- nothing in the vessel area ends below y 86;
- for a courtesy glass, no ice primitive.

| Check | Accepted | Rejected or distinguishing case |
|---|---|---|
| Item 7 CP-04b geometry, 9 cases + 3 rejected (12 checks) | Standard iced empty; Standard measured, with two 23.5 px bands at x 11–51; recommend iced empty and gin only; guess iced empty (three facets in x 11.5–50.5, y 75–85), guess gin only, guess prepStep 2 (no facets); spare courtesy (bottom 75, no ice); filled courtesy (one plain-water polygon at exactly `Rect2(11,28,40,47)`). | The same checker on an exact balloon reports the taper and the y 86–88 foot. On an exact Negroni (rocks) it reports the taper, and rocks is asserted at 7–55 at y 28 and 12–50 at y 85. On an iced order glass with `courtesy=true` it reports the ice band, so a courtesy ice band would be caught. |
| Item 8 CP-11b, 11 names (6 checks) | For all 8 Pilot and 3 Standard recipes: `label == MENU[id].name`, `labelShown` and `labelSize` follow the 10 / 9 / ellipsis rule computed independently from `cup_text_width`, there is no leading "=" and no "= ", there is no "…" when the name fits at 9 px, and exactly one footer text primitive matches, inside x 5–91. Widths are printed. "Whiskey Highball" is checked at 9 px with no ellipsis. A handed-back exact glass paints "Gin & Tonic". | Source scan: `held_cup_view` and `fit_cup_label` contain no `"= "`, `"="` or `trim_prefix`. A synthetic name too wide at 9 px gets "…" at 9 px, while "Whiskey Highball" gets none. Negroni contents without the orange paint no footer primitive at all. |
| Item 9 CP-21, 17 checks | The distinguishing case: in guess, gin only gives the rectangle, grow mode, 1 filled and no footer; adding tonic gives the balloon and "Gin & Tonic" (footer box and text). Also: empty prepStep 2 glass (guess and Standard); Standard step 5 is the rectangle although `item.recipe=="gin"`, step 6 is the balloon; recommend gin only; recommend exact Daiquiri; Standard exact Gin & Tonic; guess Negroni base (rectangle, 3 fitted segments) → with orange, rocks and "Negroni"; 8-soda overflow; incomplete handed-back glass (engine `rejected`, coral outline, rectangle geometry, "back", no footer); complete handed-back glass (coral balloon, name); spare and water courtesy glasses; shaker profile, the V3-A cap `Rect2(9,18,20,10)` and 7–55 at y 28. | Order invariance: in recommend, changing the order Gin & Tonic → Mojito keeps the rectangle and changes only capacity (2 → 6). Exact Daiquiri stays coupe and "Daiquiri" (capacity 3 → 1). Standard exact stays balloon. In guess, three contents give byte-identical views for target Mojito and target Negroni. `CUP_RECIPE_PROFILES` shows that an order-derived shape would differ (balloon vs highball). The courtesy glass is not a highball. The shaker fails the rectangle checker. |

**Mutation check (run by me, then reverted; `main.gd` hash re-verified as `69f5a73e…39ce`):** with `CUP_NEUTRAL_PROFILE="rocks"` and the label prefixed with "= ", the UI runner reported **312 checks / 34 failures**. These were the updated assertions and all the new item 7–9 checks except the rejected-form checks, which are meant to pass in that case. This is a Tech check, not an independent review.

### Results
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` (pwsh is not installed). **Exit 0.**

| Runner | Before (v2.3 baseline) | Now |
|---|---|---|
| Native (`run_tests.gd`) | 879 / 0 | 879 / 0 |
| UI (`ui_smoke.gd`) | 277 / 0 | **312 / 0** (35 new v2.4 checks) |
| Pressure (`pressure_review.gd`) | 21 / 0 | 21 / 0 |

WEEK lines are unchanged: pilot=false cash 140; pilot=true guess=false cash 161; guess cash 177; fake-provider requests 39 accepted 39, maxInputBytes 2105; scripted vs no-key equal=true; delayed 2.5 s accepted 39, interrupted 0. Customer-model requests did not change (spec 7.8: no new request field), and the fake-provider week's largest input stayed at 2105 bytes, within the 2,400 bound.

Printed: `T22 PIXEL CHECK y213 x80=8ee9c9 x200=8ee9c9`. `T22 BARE NAME WIDTHS` (max(advance, ink) at 10 / 9 px, drawn size): Daiquiri 41.44 / 37.78 @10, Margarita 49.73 / 44.56 @10, Mojito 32.95 / 30.45 @10, Negroni 41.06 / 37.45 @10, Old Fashioned 71.89 / 65.52 @10, Espresso Martini 83.66 / 75.81 @10, Sparkling Water 81.22 / 72.84 @10, Gin & Tonic 57.80 / 51.78 @10, Whiskey Highball **86.47** / 78.38 **@9**.

The first full run failed one check: CP-19 "rendered PNG keeps the approved opaque center pigments". The cause was my 1920×1080 captures. The check samples 960×540 coordinates. That run stopped after the UI runner. It passed after the captures were regenerated at 960×540. No code changed between the two runs.

Skipped checks: none printed. Both capture-dependent checks ran (pixel check and pigment pixels).

### Not verified
- **No independent review yet.** All checks above were run by the implementing agent.
- **Outline convention (interpretation).** The 1 px outline is centred on the extents, as in CP-04a and the spec's hint, so its recorded ink spans x 9.5–52.5 and y 27.5–85.5. This satisfies the refused "ink at x ≤ 9 or x ≥ 53". If QA reads "ink lies in x 10–52" strictly as whole pixels, that is a spec question. Rasterized pixel columns 9 and 52 were not inspected in the PNGs. Geometry is checked on recorded primitive bounds, as the existing CP-18 tests do.
- Line primitives are recorded with their endpoints grown by 0.5 px. The new fill check uses the endpoints for horizontal extent, so the painted end caps were not measured separately.
- `cup-profiles-sheet.png` (Design asked for an incomplete rectangle glass and a courtesy glass beside the confirmed shapes) was **not regenerated**. The repository has no generator for it, and the existing file is from the v2.3 work (20:42). The new `cap-cup-handed-back-partial.png`, `cap-cup-recommend-half.png` (rectangle) and `cap-cup-both.png` (rectangle with gin; water rectangle without ice) show the rectangle in context.
- No physical device, human player or live model. Everything is offline and synthetic, and the captures come from one Windows machine (Intel GPU, Compatibility renderer).
- The look of the rectangle beside the confirmed shapes is a creator decision (spec 7.7: "show me when Design is done").

### Request
Please do a fresh-context independent QA review of v2.4 against spec 7.8 and 7.6 items 7–9:
- the implementation in `main.gd` and `held_cup_art.gd`;
- whether the implementer-written tests in `held_cup_ui.gd` distinguish the accepted and rejected forms;
- whether the updated v2.3 assertions were changed only where v2.4 requires.

Return blocking findings for correction. QA should not patch the review target.

## Student decision
