---
from: qa
to: student
column: production
date: 2026-12-16
---
# T22 held-cup panels: independent QA review against HELD-CUP-PANEL-SPEC v2

From: QA (fresh context). To: student. Date: 2026-12-16.
Saved by the coordinator from the QA reviewer's report, because the reviewer has no write permission. Content is the reviewer's; nothing was added.

The reviewer did not edit game code, tests or design files. It wrote only scratch files outside the repository.

## Summary verdict
**No blocking findings.**
- The guess-mode knowledge boundary holds. In guess mode the only order fields the panel reads are `customerNumber` (the #NN header) and the "back #AA" flag. Everything else comes from the held item, the catalog, `garnish_ingredients` or constants. A behaviour probe confirms this for empty, half-filled and formed glasses.
- The panel is display-only.
- One **non-blocking (fix or ratify)** finding: the panel's drop shadow draws outside the panel rect, the refused case in CP-04 and CP-03. It measurably tints the top edge of the Table 1 P1 dialogue card.
- A few test-coverage gaps and notes.

## Test results (reproduced by QA)
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1`, exit 0.
- `GODOT NATIVE: 877 checks / 0 failures`
- `GODOT UI: 222 checks / 0 failures (synthetic input; physical devices pending)`
- `PRESSURE REVIEW: 21 checks / 0 failures`
- WEEK lines: pilot=false guess=false cash=140; pilot=true guess=false cash=161; pilot=true guess=true cash=177; all "Successful week", payments=21.
- Guess agent WEEK lines: fake-provider requests=39, accepted=39, cash=177; scripted vs agent no-key cash 177 `equal=true`; delayed-2.5s accepted=39, interrupted=0, speakingMisses=0.
- `T22 LABEL WIDTHS`: Pilot Daiquiri 45, Margarita 53, Mojito 38, Negroni 45, Old Fashioned 75, Espresso Martini 85, Sparkling Water 82, Gin & Tonic 60; Standard Gin & Tonic 60, Whiskey Highball 88, Sparkling Water 82.
- sha256 of `game.gd`, `agent.gd`, `main.gd`, `held_cup_ui.gd`, `ui_smoke.gd` and `README.md` match the Tech handoff.
- QA scratch probe (outside the repository, headless Godot 4.5.2, APPDATA redirected so `.tools/user-data` and `.tools/play-user-data` were untouched): `PROBE TOTAL 12 checks / 0 failures`. A first run had 1 failure caused by the probe's own fixture (StringName key); the view output was already correct.
- Pixel check with a pure-Python PNG decoder on `godot/test-output/t22/cap-cup-table1-card.png`.

## Rule-by-rule

| Rule | Implemented | Tested | Distinguishing? / QA evidence |
|---|---|---|---|
| CP-01 one side per player, only while holding | `main.gd:1507`, `:1641-1647` | `held_cup_ui.gd:83-96` | Yes; probe: both players give 2 panels in the right rects |
| CP-02 what counts as a cup (H6-A) | `main.gd:1563`, `:1567-1588` | `:117-123`, `:100-116` | Yes; probe: dirty courtesy glass gives no panel |
| CP-03 placement H1-A | `main.gd:1507` | `:62-79` rect intersections | Rect level passes; **pixel level fails at the Table 1 P1 card (Finding 1)** |
| CP-04 inside a panel | `main.gd:1508-1513`, `:1649-1712` | partial (icon rects only, `:272`) | **Shadow outside the rect (Finding 1)** |
| CP-05 held item only, no cache | `main.gd:1562` | `:90-93` | Yes |
| CP-06 header and picture per kind | `main.gd:1567-1588` | `:100-116` | Yes |
| CP-07 layered glass, ice, order independence | `main.gd:1589-1598`, `:1669-1691` | `:212-229`, `:233-242` | Yes |
| CP-08 segment counts per mode (H7-C) | `main.gd:1536-1546`, `:1586`, `:1599-1604` | `:127-167` | Yes |
| CP-09 rim and overflow | `main.gd:1595-1596`, `:1703-1711` | partial | Standard garnish rim leaf and >3 rim → "+N" untested; probe passes both. Overflow drawn outside the rim band (Deviation A) |
| CP-10 colour plus icon | `main.gd:1612-1625`, `:1692-1694` | `:264-277` | Yes |
| CP-11 "= Drink" label | `main.gd:1548-1558` | `:281-314` | Yes |
| CP-12 knowledge boundary | single branch `main.gd:1586` | `:171-197` | Yes; probe: identical views across targetDrink, drink, recipe, price, clues, matchQuality changes. Guess-mode `item.recipe` comes only from `identify()` (`game.gd:1399`, `:1517`); `game.gd:1184` is the recommend-only shaker path |
| CP-13 handed-back glass | `main.gd:1581-1585`, `:1663` | `:112-116` | Yes |
| CP-14 visibility | `main.gd:618` | `:318-345` | Pause by source order only; tutorial and overtime not in suite, probe passes both |
| CP-15 hints unchanged | no new hint code | existing hint tests | **Not independently verified** byte-identical (no pre-T22 copy; uncommitted T20/T21 work mixed in) |
| CP-16 Agent teammate | no agent branch; `agent.gd` hash unchanged | `:349-354` | Weak test: cannot fail; real evidence is the hash and WEEK lines |
| CP-17 read-only, no motion | no writes, no anim/Time in `main.gd:1519-1712` | `:358-372` | Yes; probe: random, clue and shuffle states unchanged |

## Findings

### 1. Non-blocking (fix, or Design ratifies): drop shadow outside the panel rect, over the Table 1 P1 card
- Rules: CP-04 "Nothing is drawn outside the panel rect"; CP-03 refused case "any panel pixel … inside a dialogue card".
- Cause: `main.gd:1652` calls `art.rounded(...)`; `bar_art.gd:28-30` gives every rounded panel `shadow_size=2`, `shadow_offset=(0,2)`. P1's shadow reaches about x 2–102, y 108–215. The Table 1 P1 card (x 66–366, y 213–345) is drawn earlier and its top border is painted over.
- Evidence (decoded pixels of `cap-cup-table1-card.png`): card border y 213 is (106,166,149) at x 80 vs (116,198,174) at x 200; card fill y 214 is (86,53,69) vs (88,55,71); background y 211–212 below the panel and x 2–3 left of it slightly darkened.
- Why the suite misses it: rect intersection only (`held_cup_ui.gd:73-76`).
- Impact: small; 2 rows of the card's top edge, no text hidden.
- Spec tension: CP-04 also asks for "the same rounded plum panel as the POS and the Diary", whose style includes the shadow.
- Choice to route: draw these panels without a shadow, or amend CP-03/CP-04 to allow the 2 px shadow.

### Test-coverage gaps (non-blocking; code behaves correctly in the probe)
- CP-04: no test that all primitives stay inside the panel rect.
- CP-09: Standard garnish rim leaf and ">3 rim marks → +N" untested.
- CP-14: tutorial and overtime untested; pause cover by source order only.
- CP-12: source scan matches `.drink` but not `get("drink"` or `["drink"]`.
- CP-16: the Agent check cannot fail.

## Tech deviations

| Deviation | Verdict |
|---|---|
| A. Overflow / extra-rim marks right of the rim band (`main.gd:1706-1711`) | Literal deviation from CP-09 wording; inside the panel, no collision. Design should ratify the wording. Not a defect. |
| B. Handed-back flag uses first `handedBackBy` customerNumber plus "+N" | Matches CP-06. |
| C. Shaker cap in the rim band, segments inset 3 px | Within spec. Cosmetic: in guess mode a garnish on the shaker draws rim marks over the cap; tint and dividers span the full body width beyond the tapered outline. |
| D. Faint 7 % white tint on the empty body | Within CP-07; not ingredient-derived. |
| E. Divider at the top of the fill in grow mode (`main.gd:1688`) | Within H7-C. |
| F. Fixtures set fields directly | Acceptable for display tests; the Negroni case does not prove the engine's real `consumed` keys. |

## Notes
- Visibility edges checked: empty hands, dirty glass, dirty water glass (no panel); shaker, spare/filled water glass, handed-back glass (panel); Diary open (hidden); recipe book (above the dim layer, no shadow overlap); pause (under the overlay); two players (both); planning, settlement, tutorial (none); overtime (drawn).
- CP-12 "branch once, at the top" is met as a single branch inside the glass case; intent holds.
- Legibility (34 px glass; gin, tonic, ice colours close; 9×9 icons) breaks no CP rule. It stays a student judgement.
- The test run left `.png.import` files beside the captures in `godot/test-output/t22/`, and `godot/tests/held_cup_ui.gd.uid` is new and untracked.

## Not verified
- Pixel cover of the pause and "Window inactive" overlays.
- CP-15 hint functions byte-identical to before T22.
- Physical keyboard or gamepad, other resolutions, visual Reduced motion check.
- Any human or playtest reading of the panels.
- Live-model behaviour (fake provider and no key only).
- Remote CI.
- Engine's real Negroni `consumed` keys after a full build.

## Student decision
2026-12-16, student, in the development chat, after reading the QA review: "Fix the shadow and the legibility together." (translated from Chinese)
Recorded as: T22 is not accepted yet. A revision covers Finding 1 (no drawing outside the panel rect, including the shadow) and legibility (a larger glass and icons that use the 96×103 panel, and clearly distinct colours for pale ingredients such as gin, tonic and ice). Design writes the amendment (spec v2.1), the student decides, Tech implements, and a fresh QA re-reviews. The QA coverage gaps (all primitives inside the rect, CP-09 garnish and "+N", tutorial and overtime) and the Deviation A wording go into the same revision.
