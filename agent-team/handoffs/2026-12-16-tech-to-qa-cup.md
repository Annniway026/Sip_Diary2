---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Task T22: the held-cup panels.

Rules: [design/HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2**, CP-01 to CP-17, and the mock [held-cup-panel-mock.svg](../../design/held-cup-panel-mock.svg). The student accepted v2 on December 16, 2026: H1-A, H2 show, H3 layered glass, H4 Standard and Pilot, H5-A, H6-A and H7-C. The decision and the write scope are in [2026-12-16-design-to-tech-cup.md](2026-12-16-design-to-tech-cup.md).

**Base and working tree:**
- Base: `main` at `fb538e71f0c140983e5eea13d1e420944173a4c8`. Nothing is committed.
- The tree already holds uncommitted T21 v6, T20 v2 to v4.1, and the handed-back-glass change (6a). Their notes are [2026-12-15-tech-to-qa.md](2026-12-15-tech-to-qa.md), [2026-12-15-tech-to-qa-t20.md](2026-12-15-tech-to-qa-t20.md) and [2026-12-16-tech-to-qa-rb.md](2026-12-16-tech-to-qa-rb.md).

**Unchanged by T22:**
- `game.gd` (still `8583ea2f…38c3ed`, as after the 6a change) and `agent.gd` (`82404a6d…78c38`);
- `input_router.gd`, `data/`, `bar_art.gd`, and the hint functions in `main.gd`.

A diff of `main.gd` against a copy taken before T22 removes only five lines:
- the first line of `_draw()`, which now also clears `held_cup_drawn`;
- four `prepare_capture` screen-list lines, which now include the new cup screens.

Everything else is added.

`.codex/`, `design/`, other handoffs and `.tools` evidence were not touched. A `.tools/play-user-data` hash snapshot taken before and after the run is identical.

### Changes
Hashes are sha256 of the working copy.

**`godot/scripts/main.gd` `532e9da2…c26d4a4`:**
- **Pure view.** `held_cup_view(i)` returns `{}` for no cup, a dirty cup or an unknown kind. Otherwise it returns `{player, rect, tag, colour, kind, header, flag, ice, mode, segments, filled, groups, rim, overflow, label, labelShown, outline}`. It reads `held_by()`, item fields, `MENU`, `garnish_ingredients`, `SHAKES_REQUIRED` and `guessing()`.
- **Segment count.** One branch: `guess_cup_segments(item) if game.guessing() else public_cup_segments(item)`.
  - `guess_cup_segments` uses only `item.recipe` and the catalog: 0 means grow.
  - `public_cup_segments` is the only function that reads the order's `drink`, and it runs only in Standard and Pilot recommend.
  - `cup_customer_number` is the only other order read (`customerNumber`).
- **Display helpers** (catalog only): `cup_rim_set`, `cup_body_count`, `cup_label`, `fit_cup_label`, `cup_segment_rect` and `cup_icon_rects`.
- **Drawing.** `draw_held_cups()` and `draw_held_cup(view)` use only the view.
  - `draw_cup_icon()` scales the shelf icons (`IngredientArt.draw`) into the 9×9 (or 8×8 rim) box with `draw_set_transform`, then resets it. Standard's `garnish` uses a small leaf.
  - The UI-only list `held_cup_drawn` records the drawn panel rects for tests.
- **`_draw()`.** It clears `held_cup_drawn`. After the recipe-book block, it draws the panels when `game.active() and not diary`. That puts them above the book's dim layer (H5-A), under the pause overlay, and hidden while the Diary is open.
- **Capture staging** (engine inputs only): the screens `cup-recommend-half`, `cup-standard`, `cup-guess-half`, `cup-guess-formed`, `cup-shaker`, `cup-both`, `cup-book`, `cup-handed-back` and `cup-table1-card`. New helpers: `capture_step`, `tables_first_seat` and `stage_cup_capture`.

**`godot/tests/held_cup_ui.gd` `17e407a9…9b2a73b` (new):** 64 UI checks, run from `ui_smoke.gd` with the real main scene.

**`godot/tests/ui_smoke.gd` `5f9f841b…3b5bd4`:** the preload and one call, after `check_cabinet_draw()`.

**`godot/README.md` `82640407…3c3348`:** a held-cup paragraph under "Presentation and typography", covering Standard and Pilot.

### What the tests cover (spec section 4)
1. **Placement:**
   - the exact rects;
   - both panels lie outside the room;
   - no intersection with the guest bar, every measured guest marker, the 18 `dialogue_rect()` cards, the POS, the book, the tooltip, the hint bars, the header, the controls line or the Agent-status line.
   - Distinguishing case: the refused H1-B strip would overlap the controls line.
2. **Empty hands:** no drawn panel and an empty view on both sides.
   - Picking up a glass draws the left panel only.
   - Putting it on slot 3 removes the panel; there is no workbench fallback.
   - P2 picking it up draws it on the right only.
3. **Kinds and headers (CP-02, CP-06, CP-13):**
   - a new glass: "#NN" with an empty ice segment;
   - "Spare glass" and "Water";
   - "Shaker 3/8", then "Shaker shaken";
   - a handed-back glass: red outline, " back #NN", label kept, and no target name;
   - a dirty cup gets no panel. Distinguishing case: the same item, not dirty, gets one.
4. **Segment counts (CP-08):**
   - Standard: a Gin & Tonic order has 2 empty segments, and one press fills both and labels it; a water order has 1 segment.
   - Pilot recommend: all 8 drinks match the spec table, plus the half-filled mock.
   - `CUP_GROW_SLOTS` (6) equals the largest catalog body count.
   - Guess: grow with 6 slots, gin only still grows, and gin plus tonic fits 2 segments with "= Gin & Tonic".
   - The shaker grows in both orderings.
5. **No target-derived count in guess mode (CP-12):**
   - The same iced glass gives an identical serialized view for target Mojito and target Gin & Tonic.
   - Distinguishing case: `public_cup_segments` returns 6 and 2 for those two targets, so an order-derived count would be caught.
   - Changing the order's ingredients, price, recipe, clues and `matchQuality` changes nothing.
   - **Source scan.** It reads 12 guess-path functions in `main.gd` and finds none of these names:
     - order fields: `targetDrink`, `targetRevealed`, `.ingredients`, `.price`, `clues`, `matchQuality`, `.drink`, `order.recipe`;
     - helpers: `remaining_ingredients`, `shaker_remaining`, `stage_ingredients`, `shaker_candidate`, `identify(`, `clue_fits`;
     - `records`;
     - `find_order(`, except in `cup_customer_number`.
   - Distinguishing case: the scan does find `.drink` in `public_cup_segments`.
6. **Add order (CP-07):** gin-then-tonic and tonic-then-gin, in guess and in recommend, give the same segments, fill, label, set of colours and engine `item.recipe`. Only the stacking order differs. The drawing numbers no segment and uses no animation clock.
7. **Ice:** empty at prepStep 2 and filled from 3; none on the shaker or a water glass.
8. **Rim and overflow (CP-09):**
   - Negroni: 3 full segments, with orange on the rim. This item's `consumed` is set directly in the test, because finishing a Negroni needs the whole build.
   - Guess, 8 soda: 6 full slots and +2. The fixture's soda stock is raised to 10, because staging drafts only 3 of each.
   - Standard, Gin & Tonic measured for a water order: 1 segment full and +1.
9. **Icons (CP-10):** one 9×9 icon per group, inside the panel; three 9 px groups do not overlap; a 2-portion group has one icon and a ×2 count.
10. **Label (CP-11):**
    - no label on an unshaken rum/lime/sugar glass;
    - no label on the shaker;
    - "= Daiquiri" after shaking and pouring;
    - every label fits in 88 px, with the measured widths printed. `= Espresso Martini` is 85 px and `= Whiskey Highball` is 88 px, so no Pilot or Standard name needs the fallback.
11. **Visibility (CP-14):**
    - drawn in Standard and Pilot service;
    - not drawn with the Diary open;
    - drawn with the recipe book open;
    - draw order in `_draw()`: book, then panels, then the pause overlay;
    - not drawn on planning or settlement.
12. **Agent (CP-16):** an Agent P2 with the shaker gets the same view. The Agent weeks are unchanged (WEEK lines below).
13. **Read-only (CP-17):**
    - 100 view builds plus redraws leave items, stock, cash, orders, ledger, records and the clock unchanged;
    - the button count is unchanged;
    - Reduced motion on and off give the same view.
14. **Hints unchanged (CP-15):** the existing hint tests pass unedited, and the hint functions are not in the diff.

### Tech's choices and deviations, open to QA or the student
- **Overflow and extra-rim marks** are drawn just right of the rim band (panel x 42, baseline y 21), not inside it. The 32 px band has room for only three 8 px garnish marks.
- **The handed-back flag uses the customer number of the first order in `handedBackBy`**, plus "+N" for any more.
- **The shaker cap** is drawn in the rim band. Its segments are inset by 3 px to stay inside the tapered outline.
- **An empty glass has a faint white tint (7 %)**, so empty segments read as glass. It is not an ingredient colour.
- **Grow mode draws a divider at the top of the fill.** No dividers are drawn above it, as H7-C requires.
- **Test-only state.** Two fixtures set item or stock fields directly instead of playing a full build: the Negroni `consumed` and the soda stock. Everything else is staged through engine inputs.
- **Legibility concern for the student.** At 9×9 the gin bottle and the tonic can both show as pale with a blue band; only the shape differs. Gin's fill colour is also close to the ice colour; the ice cubes and the divider separate them. The other icons in the captures (lime, rum, sugar, soda) are easy to tell apart.

## Produce
An independent review of T22 against spec v2. Return blocking and non-blocking findings to Tech. Suggested focus:
- any guess-mode path from the order to the view;
- that the panels never cover any card or bar;
- whether the 9×9 icons are good enough to tell ingredients apart.

QA writes tests, not game code, and does not repair the review target.

## Accepted when
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` passes with the WEEK lines unchanged.
- Every rule from CP-01 to CP-17 is tested.
- The student judges the captures.
- The QA report has no blocking finding.

## Evidence
Final run, after the last code or test edit:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1 -Godot .tools/godot/Godot_v4.5.2-stable_win64_console.exe`, exit 0 (`pwsh` is not installed; Windows PowerShell 5.1 ran the same script).
- `GODOT NATIVE: 877 checks / 0 failures` (unchanged)
- `GODOT UI: 222 checks / 0 failures (synthetic input; physical devices pending)` (before T22: 158)
- `PRESSURE REVIEW: 21 checks / 0 failures`
- `WEEK pilot=false guess=false ticks=16887 payments=21 cash=140 result=Successful week`
- `WEEK pilot=true guess=false ticks=17067 payments=21 cash=161 result=Successful week`
- `WEEK pilot=true guess=true ticks=17040 payments=21 cash=177 result=Successful week`
- `WEEK guess agent fake-provider ticks=17040 payments=21 cash=177 requests=39 accepted=39 inputCap=0 maxInputBytes=2105 result=Successful week`
- `WEEK guess scripted ticks=17040 payments=21 cash=177 / agent no-key cash=177 equal=true`
- `WEEK guess agent delayed-2.5s ticks=17040 payments=21 cash=177 accepted=39 interrupted=0 speakingMisses=0 result=Successful week`

**Captures** (960×540, rendered by the engine with `--path godot -- --capture=<file> --screen=<name>`, each `CAPTURE … 0`) are in `godot/test-output/t22/`:
- `cap-cup-recommend-half.png`: the mock;
- `cap-cup-standard.png`;
- `cap-cup-guess-half.png`: gin and soda, 2 of 6 grow slots;
- `cap-cup-guess-formed.png`: "= Gin & Tonic", 2 of 2;
- `cap-cup-shaker.png`: P2, "Shaker 3/8";
- `cap-cup-both.png`: P1 glass, P2 "Water";
- `cap-cup-book.png`: the panel above the book's dim layer;
- `cap-cup-handed-back.png`;
- `cap-cup-table1-card.png`: the Table 1 card starts 2 px below the panel.

Tech looked at each capture, and at 3× crops of both panel areas. These are not playtest observations.

**Not verified:**
- No player has seen the panels.
- Physical displays, other resolutions and Reduced motion were not checked visually.
- The pause overlay covering the panels is checked by draw order, not by a capture.

## Student decision
2026-12-16, student, in the development chat, after reading the implementation report and two captures: "Hand it to QA first." (translated from Chinese)
Recorded as: T22 as implemented goes to an independent fresh-context QA review against HELD-CUP-PANEL-SPEC v2. The legibility concern (small glass, gin, tonic and ice colours too close, 9×9 icons) is not fixed yet and stays open for the student to decide after the review.
