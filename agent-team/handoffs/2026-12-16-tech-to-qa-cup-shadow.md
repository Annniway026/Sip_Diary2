---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Task T22 revision v2.1: the held-cup panel shadow fix, plus the 7.6 tests listed in spec section 7.0.

Rules: [design/HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2.1**, CP-18 / V1-A, and section 7.0 items 1, 2, 7, 8, 9, 10 and 11. The scope was narrowed by the student on 2026-12-16 ("Shadow fix only"; colours are not changed now). That decision is recorded in [2026-12-16-design-to-tech-cup-v21.md](2026-12-16-design-to-tech-cup-v21.md). The defect being fixed is Finding 1 in [2026-12-16-qa-cup-review.md](2026-12-16-qa-cup-review.md).

**Base and working tree:**
- Base: `main` at `fb538e71f0c140983e5eea13d1e420944173a4c8`. Nothing is committed.
- The tree already holds the uncommitted T21 v6, T20 v2 to v4.1, RB (6a) and T22 v2 work. The T22 v2 note is [2026-12-16-tech-to-qa-cup.md](2026-12-16-tech-to-qa-cup.md).

**Not changed by this revision:**
- `game.gd` (still `8583ea2f…38c3ed`) and `agent.gd` (still `82404a6d…78c38`);
- `godot/data/`, `ui_smoke.gd`, `.codex/`, `design/` and the other handoffs;
- any colour, size or position. Spec items CP-04a, CP-19, CP-20, V2, V3 and 7.6 items 3 to 6 were deferred and are not implemented.

### Changes
Hashes are sha256 of the working copy.

**`godot/scripts/bar_art.gd`** (`e0717ba198dbab3be38b02ae3b6a35395b81db4f88508db4ab3ef1a0d4cde7c4`)
- `rounded()` at line 21 now draws `panel_style(fill,edge,radius)`. Every existing caller gets the same style as before: the shadow at `Color(0.25,0.10,0.16,0.25)`, size 2, offset (0,2).
- New function `panel_style(fill, edge, radius, shadow=true)` at line 24. With `shadow=false` it sets shadow_size 0, offset zero and all four expand margins to 0.
- Compared with the pre-revision copy, the file has 18 changed or added diff lines.

**`godot/scripts/main.gd`** (`c1f10adf888f3a28608ee467035c6db30f44a7509699b7c53f68e618013e6c33`)
- **The fix (CP-18 / V1-A).** `draw_held_cup` at line 1713 draws `cup_panel_style(view.colour)` with `draw_style_box` at line 1717. `cup_panel_style` (line 1673) is `art.panel_style(PANEL,edge,4,false)`: PANEL fill, a 1 px border in the player colour, radius 4, anti-aliasing on, and no shadow or expansion. `panel()` still calls `art.rounded(...)`, so POS, Diary, cards and notices keep their shadow.
- **Instrumentation for the tests (UI only).** Every held-cup primitive now goes through a recording helper, which appends its painted bounds to `held_cup_primitives`:
  - the variables are at lines 1519–1520, and the list is cleared in `_draw()` at line 601;
  - the helpers are `cup_mark` (1659), `cup_points_bounds` (1662), `stylebox_bounds` (1667: the rect plus expand margins plus the shadow size and offset), `cup_text` (1677), `cup_ink_bounds` (1682), `cup_rect` (1701), `cup_line` (1705) and `cup_polyline` (1709);
  - `cup_ink_bounds` records the shaped glyph boxes from the TextServer, not the line's ascent metrics;
  - `draw_cup_icon` (1630) and `draw_held_cups` (1647) record too.
  - The drawn output is meant to be unchanged apart from the panel box: the same calls, coordinates and colours. The captures were inspected for this.
- **New capture screen `cup-table1-empty`** (lines 180 and 189–191). It stages the same frame as `cup-table1-card`, but P1 is empty-handed.
- Compared with the pre-revision copy (`main.pre-shadow.gd` in the scratchpad), there are 115 diff lines. They cover the drawing helpers, the panel style line, the new list and the capture screen.

**`godot/tests/held_cup_ui.gd`** (`0daecf486e8a2b885beba2a57b740924c7a8c2115bdc1d1898358d6be5097278`)
- 21 new checks; the T22 total is now 85. The table below lists them.

**`godot/test-output/t22/`** (git-ignored)
- The 9 captures were regenerated at the current layout, and `cap-cup-table1-empty.png` was added.

### Tests added (spec 7.0) and what each one tells apart
| Item | Check (`held_cup_ui.gd` function) | Distinguishes |
|---|---|---|
| 1 | `check_inside_rect` (416): every recorded primitive lies inside its panel rect. It covers 8 staged screens plus a glass with an 8-soda overflow and 5 rim portions, which is more than 100 primitives. | Any primitive or text ink drawn outside Rect2(4,108,96,103) / Rect2(860,108,96,103) fails. |
| 1 | The recorded panel box, including any StyleBox expansion and shadow, equals the rect exactly. | The v2 shadowed box (it extends 4 px down and 2 px to each side) fails. |
| 1 | The V1-A style is checked field by field: fill, border colour and width, radius 4, anti-aliasing, shadow_size 0, zero offset and zero expand margins. | Any style regression fails. |
| 1 | Distinguishing: restoring the shadow (`panel_style(...,true)`) gives bounds outside the rect. | Shows the test fails if the shadow comes back. |
| 1 | Another panel still has its shadow: `panel()` still calls `art.rounded`, whose style has shadow_size 2 and offset (0,2). | Removing the shadow globally fails. |
| 2 | `check_capture_pixels` (451) reads `cap-cup-table1-card.png` and `cap-cup-table1-empty.png`. Rows y 211–212 for x 2–102, and columns x 2–3 for y 106–213, must equal the empty-handed frame. | Shadow tint below or beside the panel fails. |
| 2 | Row y 213: x 73–100 must equal x 203–230, and x 70–100 must equal the empty-handed frame. | Shadow tint on the Table 1 card border fails. |
| 2 | Inside the panel, the two frames differ. | Shows the panel is actually drawn. |
| 7 | `check_rim_marks` (484), Standard Gin & Tonic with the engine's `garnish` count: rim==["garnish"], one leaf primitive inside the rim strip, and no default-bottle icon for `garnish`. `garnish` has no IngredientArt spec. | Drawing the grey bottle instead of the leaf fails. |
| 7 | Five Pilot rim portions give exactly 3 marks, at rim slots x 8/18/28, plus a muted "+2" drawn at panel (42,21). | Wrong mark count, slot or position fails. |
| 7 | An 8-soda overflow gives a red "+2" at panel (42,21), the implemented v2 position. | Moving the mark or changing its colour fails. |
| 8 | `check_tutorial_and_overtime` (523): a Pilot game starts in `tutorial`. A probe spare glass in P1's hands produces a non-empty view, yet no panel is drawn. | A panel drawn during the tutorial fails. |
| 8 | An order glass held across 120 s, with patience raised so the guest stays, gives `phase=="overtime"` and one panel drawn. | Hiding the panel in overtime fails. |
| 9 | `order_field_reads` (386) is now applied to the guess path in `check_guess_knowledge` (line 204), and the guess-path list now includes the new drawing helpers. `check_scan_strength` (398) checks it: the scan flags `order.get("drink"`, `o["recipe"]`, `order.get("ingredients"`, `o.get("targetDrink")`, `found["drink"]`, `order.drink` and `o.recipe`, and allows `item.get("recipe"`, `item.recipe`, `item["recipe"]` and `game.MENU[...].recipe`. | Reading order fields through a bracket or `get()` fails. |
| 9 | Distinguishing: the scan flags the public (non-guess) helper `public_cup_segments`. | Shows the scan detects a real order read. |

**Deviation in item 2.** Read literally, spec 7.0 item 2 requires x 70–100 at row y 213 to equal x 200–230. That fails in both frames, with or without the panel: x 70–72 is the card's own anti-aliased left corner (`5d7b77`, `6ba998`, `72bea8`, identical in both frames). The check therefore compares x 73–100 with x 203–230, and x 70–100 with the empty-handed frame. Design or QA should decide whether the spec's range should become x 73–100.

**Item 2 is not headless.** It needs captures, which need a rendering window. The full run reads the PNGs in `godot/test-output/t22/`. If either PNG is missing, the run prints `T22 PIXEL CHECK SKIPPED` and adds no checks; that case never counts as a pass. To regenerate them, run the following from the repository root, once with `--screen=cup-table1-card` and once with `--screen=cup-table1-empty`:

`.tools/godot/Godot_v4.5.2-stable_win64_console.exe --path godot -- --capture="<abs>/godot/test-output/t22/cap-<screen>.png" --screen=<screen>`

**Mutation evidence for item 2 (offline, then restored).** I temporarily set `cup_panel_style` back to `shadow=true` and captured `cup-table1-card` into the scratchpad. Then I restored `main.gd` (`sha256sum -c` OK). A scratch script running the same comparisons gave:
- **Mutated (shadow on):** rows=false, cols=false; x 80 at y 213 = `6aa695` against `74c6ae` at x 200.
- **Fixed build:** rows=true, cols=true; x 80 = x 200 = `74c6ae`.

The tinted value is the QA Finding 1 tint.

### Results
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1 -Godot .tools/godot/Godot_v4.5.2-stable_win64_console.exe` (pwsh is not installed). Exit 0.

| Check | Previous | Now |
|---|---|---|
| Native | 877 checks / 0 failures | 877 / 0 |
| UI | 222 / 0 | 243 / 0 (+21) |
| Pressure | 21 / 0 | 21 / 0 |

`T22 PIXEL CHECK y213 x80=74c6ae x200=74c6ae` was printed, so the item 2 checks ran.

WEEK lines are unchanged:
- pilot=false guess=false: ticks 16887, payments 21, cash 140;
- pilot=true guess=false: ticks 17067, cash 161;
- pilot=true guess=true: ticks 17040, cash 177;
- fake-provider: requests 39, accepted 39, inputCap 0, maxInputBytes 2105;
- scripted vs no-key: equal=true;
- delayed 2.5 s: accepted 39, interrupted 0, speakingMisses 0.

**`.tools` check:** I compared the path, size and mtime of every file under `.tools` before and after the run; no file contents were hashed, so the key file was not read.
- Changed: the runner's per-run logs (`import.log`, `import-output.txt`, and `run_tests`/`ui_smoke`/`pressure_review` `.gd.log`/`.txt`), plus `.tools/godot/editor_data/editor_settings-4.5.tres`.
- That settings file is written by the self-contained Godot itself; I did not edit it.
- Nothing under `.tools/play-user-data` changed.

### Capture hashes (sha256)
| File | Hash |
|---|---|
| cap-cup-recommend-half.png | `fbd16bdcdf6a070d85a703c9dbbdff4caac443ede9148991faaf38fc72b666ba` |
| cap-cup-standard.png | `048038e08f73ebdb7fbfa6b053c19cdd7358767f9ef15481c963408e33f43795` |
| cap-cup-guess-half.png | `fa744ae3b283066831317540d628d614e916d7f5e5365983f583847924eeefd2` |
| cap-cup-guess-formed.png | `33b366d556b8750e1a7004542cd23ac009fe04619d1fde1586b70c7f6a2f1eac` |
| cap-cup-shaker.png | `db7e7307b857339b98a017db3932a0dc6970fb8cded216b2db699ffbbdc6ce30` |
| cap-cup-both.png | `70f899b757da4b1f91ecdb6ba5d415ba52992631bab67006a0dcbd27caee744c` |
| cap-cup-book.png | `a5416e9e4a993561b7f3fbd76a2d9b33819fe8f76979f427870b4c031ddd0b49` |
| cap-cup-handed-back.png | `4e58084cc3252609f63ee42cb2b059f289d29be77a519c2064bf7cc0274ff6e2` |
| cap-cup-table1-card.png | `4bdcbaf96fddcd57569657f27066dc55a1a76fe898dfdef3d39ae0a88d920042` |
| cap-cup-table1-empty.png | `63836156755059d209bec82ad02b60f2f3f7a5410ca6faf6e7104642c477c25d` |

### Not verified
- No independent review yet. Every check above was run by me, the implementer.
- No physical device, human player or live model was used. Everything is offline and synthetic.
- The captures come from one Windows machine and one GPU driver. The pixel check compares two frames from the same machine, not a reference image.
- Text bounds come from TextServer glyph boxes, which may include the glyph texture's padding.
- The probe spare glass in the item 8 tutorial check is inserted directly into `game.items`, because the tutorial offers no in-game way to pick up a glass. It is a test fixture, not engine input.
- The Standard garnish count in item 7 is set on the item the way the engine's step 6 records it. The fixture is the same kind check_rim_and_overflow uses for Negroni.
- Deferred items (CP-04a, CP-19, CP-20, V2, V3 and 7.6 items 3 to 6) were not implemented or tested.

### Request
Please do a fresh-context independent QA review of this revision against spec v2.1, CP-18 and the section 7.0 items. Return blocking findings for correction; QA should not patch the review target.

## Student decision
2026-12-16, student, in the development chat, after reading the implementation report and the coordinator's re-run (native 877/0, UI 243/0, pressure 21/0, WEEK lines unchanged, T22 PIXEL CHECK x80=x200=74c6ae): "Accept directly." (translated from Chinese)
Recorded as: the T22 shadow revision (CP-18, V1-A, and the spec section 7.0 tests) is accepted as implemented, including the item 2 comparison range starting at x 73 instead of x 70. The student chose to skip an independent QA re-review of this revision; the earlier fresh-context QA review covered T22 v2 only. T22 is accepted with the v2 layout and colours; CP-04a, CP-19, CP-20, V2 and V3 stay deferred to the later full UI revision.
