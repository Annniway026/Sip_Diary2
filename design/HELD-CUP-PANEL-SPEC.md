# Spec: Held-cup panel (T22, v2.1)

Status: **v2.1, narrowed by the student on December 16, 2026: only the shadow fix (CP-18, choice V1-A) is accepted and handed to Tech. Implemented and accepted by the student on December 16, 2026, without a QA re-review of the revision; the 7.6 item 2 range at row y 213 starts at x 73 (x 70–72 is the card's own corner).** CP-04a (layout), CP-19 (palette), CP-20 (rim and overflow positions) and choices V2 and V3 are **deferred** to a later full UI revision; until then the v2 rules they would override stay in force, including Tech's implemented overflow position (Deviation A). See section 7.0.

History:
- v1: Design's draft. Two panels side by side in a strip under the header, an icon row, Pilot only. Choices H1–H5.
- v2: the student's revisions [C-1216-CUPb]:
  - P1 at the top left and P2 at the top right, each drawn only while that player holds a cup;
  - H2 decided as recommended;
  - a layered glass picture replaces the icon row;
  - Standard and Pilot both show it.

  Section 0b records what v2 replaced.
- v2 was accepted by the student on December 16, 2026 ("As recommended; hand it to Tech.", translated from Chinese). The decisions were H1-A, H2 show, H3 layered glass, H4 Standard and Pilot, H5-A, H6-A and H7-C. It was handed to Tech as T22, and Tech implemented it.
- v2.1 (this draft) covers:
  - the shadow fix and legibility, after the independent QA review [QA-CUP] and the student's decision [C-1216-CUPc];
  - the QA coverage gaps;
  - the wording for Deviation A.

  See section 7.

Sketch: [held-cup-panel-mock.svg](held-cup-panel-mock.svg) (960×540, **v2.1 layout**). P1 at the top left holds a half-filled Gin & Tonic with ice, in Pilot recommend ordering. P2's side is empty.

## Sources

- **[C-1216-CUP]** Student request, December 16, 2026, given in the development chat. Student's words (translated from Chinese):
  > "I want the top-right corner of the game screen to show what is already in the cup the current player is holding: for example, ice has been added, a certain drink ingredient has been added, and so on. Design agent, please refine this rule."
- **[C-1216-CUPb]** Student revision of v1, December 16, 2026, given in the development chat. Student's words (translated from Chinese):
  > "1. H1: player 1 goes at the top left, player 2 at the top right. Show it only when the player is holding a cup. When either player's hands are empty, that side shows nothing. 2. H2: as you recommended. 3. H3: show materials as a picture: the glass is split into several layers, with ice shown at the bottom. For example a Gin & Tonic needs only two ingredients in total, so the glass is split into 2 parts; adding one ingredient fills one part. For built drinks, the order of adding does not affect the finished drink. 4. H4: in both Standard and Pilot."

  Design reading:
  - Item 1: the student wants P1's panel at the top-left of the screen. The space directly under the header is taken (section 0), so the exact rectangle is choice H1.
  - Items 2–4 are taken as written.
- **[QA-CUP]** [Independent QA review of T22](../agent-team/handoffs/2026-12-16-qa-cup-review.md), December 16, 2026.
  - No blocking findings.
  - Finding 1: the drop shadow from `art.rounded()` (`bar_art.gd` 28–30, `shadow_size=2`, `shadow_offset=(0,2)`) draws outside the panel rect. It tints the top border of the Table 1 P1 card (decoded pixels in `cap-cup-table1-card.png`).
  - Coverage gaps: no test that every primitive stays inside the rect; the Standard rim leaf and ">3 rim → +N" are untested; tutorial and overtime are untested; the CP-12 scan misses `get("drink"` and `["drink"]`.
  - Deviation A: overflow and extra-rim marks are drawn right of the rim band.
  - Deviation C note: a garnish on the shaker draws over the cap, and the tint and dividers span the full width beyond the tapered outline.
  - The reviewer noted that legibility breaks no rule and "stays a student judgement".
- **[CAP-T22]** Captures in `godot/test-output/t22/` that I examined: `cap-cup-guess-formed.png` and `cap-cup-shaker.png`.
  - In the formed Gin & Tonic, the glass is about 34 px wide, and the gin, tonic and ice bands are all pale white or blue.
  - The icons are 9×9.
  - The coordinator reported the same for `cap-cup-both.png`, `cap-cup-standard.png` and `cap-cup-handed-back.png`.

  These are captures, **not playtest observations**.
- **[C-1216-CUPc]** Student decision after reading the QA review, December 16, 2026, given in the development chat. Student's words (translated from Chinese): "Fix the shadow and the legibility together."
- **[DDS-5]** [DRINK-DISCOVERY-SPEC.md](DRINK-DISCOVERY-SPEC.md) section 5: free-form mixing; hints show the glass contents and the drink name once the contents form a menu recipe.
- **[DDS-6a]** Same file, section 6a (RB-01 to RB-06): handed-back glasses.
- **[LD-13]** [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md) LD-13: no target drink name anywhere during service, except a name clue the guest said.
- **[T21]** [INGREDIENT-LAYOUT-SPEC.md](INGREDIENT-LAYOUT-SPEC.md): cabinet tags, hint lines, screen-rectangle conventions.
- **[AGENTS]** `AGENTS.md`: `game.gd` owns state; the UI displays engine state and computes no rules.
- **[CODE]** Read only for this spec. Line numbers are from the working tree on December 16, 2026.
  - `godot/scripts/main.gd`: `_draw()` 592–631, `draw_header()` 661–670, `draw_service()` 938–1010 (the controls line at 1008–1010, the Agent status at 1007), `guest_feedback()` 1025–1033, `dialogue_rect()` 1053–1056, `draw_context_hints()` 1145–1153, `context_hint()` 1155–1189, `draw_pos()` 1239–1241, `draw_recipe_book_button()` 1283–1296, `draw_recipe_book()` 1318–1319, `draw_diary()` 1377, `draw_departed_reply_notices()` 652–657, `world()` 840. The T22 panel code is at about 1507–1712 (constants `CUP_*` at 1507–1516).
  - `godot/scripts/bar_art.gd`: `rounded()` 21–31.
  - `godot/scripts/game.gd`: see section 3.
  - `godot/scripts/geometry.gd`: guest points used for the card check. Bars 1–4 at `(676+104i, 445)` (line 35), Bars 5–6 at `(1177, 626+104i)` (line 39), tables at `(x−108, 262)` for x = 200, 620, 1040 (line 46). `STEPS` at line 5.
  - `godot/scripts/input_router.gd`: Standard recipe cycling, `recipes`, line 6 and lines 23–27.
  - `godot/scripts/ingredient_art.gd`: `SPECS` (body colours) lines 5–32, `IngredientArt.draw()` line 35.
  - `godot/data/drinks/menu.json`: recipes (ids `daiquiri`, `margarita`, `mojito`, `negroni`, `old-fashioned`, `espresso-martini`, `water`, `gin`), `garnishRecipe`, `ingredientNames`, `garnishIngredients` (salt, lime_slice, orange, cherry, coffee_beans).
- **[CAP]** Screenshots examined for v1 and v2 (960×540): `godot/test-output/t21/cap-standard.png`, `cap-cabinets.png`, `cap-tables.png`, and `godot/test-output/qa-rb-handed-back-hint-4clues-after-notice.png`. These are files I looked at. **They are not playtest observations.** No player has seen this panel.

## 0. What I found (facts, not decisions)

### Screen bands in use (960×540)

| Band | What is there |
|---|---|
| y 0–43 | Header: "Sip Diary" (x 16, size 20, ends at about x 130), "A week, together" (x 150–245), Day (x 395), clock (x 515), Cash (x 626), F5 `Rect2(738,13,78,22)`, Esc `Rect2(824,13,78 or 124,22)`, book icon `Rect2(910,9,38,30)`. Line at y 43, x 12–948. |
| y ≈49–62, x 16 to ≈450–466 | Controls line, size 12. In the guess-mode capture it ends at x ≈ 450. |
| y ≈68–78, from x 16 | Agent-guest status, size 10, with Agent guests only. |
| y 80–106, x 16–944 | Guest/patience bar (the "#01 / Bar 1 / 97s" markers). |
| x 170–790, y 56–506 | The room. Screen = (170 + world.x/2, 56 + world.y/2). |
| y 494–536 | Hint bars. |
| `Rect2(112,144,520,274)` | POS panel. |
| `Rect2(96,80,768,408)` | Diary. While it is open, departed-reply notices move to y 48–146 (`main.gd` 653). |
| dim `Rect2(0,43,960,497)` and book `Rect2(103,76,754,398)` | Recipe book (Pilot only). |
| `Rect2(805,45,143,24)` | "Recipe book" hover tooltip. |

### Dialogue cards
Cards are 300×132. These positions are computed from `dialogue_rect()` and the geometry.gd guest points. The anchor is (170 + x/2, 56 + y/2).

| Guest | P1 card | P2 card |
|---|---|---|
| Bars 1–4 | x 164–464, y 128–260 | x 496–796 (Bars 1–3) or x 514–814 (Bar 4), y 128–260 |
| Bar 5 / Bar 6 | x 164–464, y 219–351 / 271–403 | x 608–908, y 219–351 / 271–403 |
| Table 1 / Table 2 / Table 3 | x 66–366 / 164–464 / 164–464, y 213–345 | x 496–796, y 213–345 |

So:
- **P1 cards never reach x < 164 above y 213.**
- **P2 cards never reach x > 814 above y 219**, and never x > 908 at all.

### The conflict for "top left"
- The area directly under the header line on the left (y 44–79) holds the controls line, and with Agent guests also the status line. Below that is the guest bar (y 80–106).
- A layered-glass picture needs about 100 px of height. That cannot fit in y 44–79 (35 px) without covering the controls line.
- **The nearest top-left space that covers no text and no card is the left margin just below the guest bar.** The same holds on the right. That is choice H1-A. Choice H1-B is the strip under the header, which needs the controls line hidden.

### Standard mode (`game.gd` 763–895, `input_router.gd` 6, 23–27)
- Standard has its own three-drink catalog (`game.gd` 18):
  - `gin` = Gin & Tonic {gin 1, tonic 1, garnish 1};
  - `whiskey` = Whiskey Highball {whiskey 1, soda 1, garnish 1};
  - `water` = Sparkling Water {soda 1}.
- Steps follow `STEPS` (geometry.gd 5):
  - Glasses (step 1) creates the glass (874);
  - Ice (step 2 → 3);
  - at Ingredients (step 3), **one press measures the whole recipe the player has selected** with C/O (`intent.recipe`), apart from garnish (862–867, 876–878), and sets `c.recipe` to that recipe. **So in Standard the body goes from empty to full in one press, and a half-filled glass never appears;**
  - two workbench steps (4–5) change no contents;
  - finishing (step 6) adds `garnish` (868);
  - delivery is refused unless `c.recipe == o.drink` (844).
- **The order's drink is public in Standard.** The guest requests it.
- `garnish_ingredients` is empty in Standard. It is loaded only in Pilot (`game.gd` 17, 99).
- There is no shaker in Standard. Items pass between players with Q (`pass_cup`, 754).

### Add order does not affect the result
- An item records **counts only**: `c.consumed[ingredient] = c.consumed.get(ingredient,0) + 1` (`game.gd` 1395 guess, 853 Pilot recommend, 877 Standard). No add order is stored on the item.
- `identify()` (1336–1356) compares per-ingredient counts and the shaken flag. It contains no position or order test.
- Pilot recommend checks the remaining counts (`remaining_ingredients`, 312–319). Standard measures a whole recipe at once.

## 0b. What v2 replaces from v1

| v1 | v2 |
|---|---|
| CP-01/CP-02: two panels in a strip `Rect2(482,46,…)` and `Rect2(716,46,…)`, always drawn | CP-01 to CP-03: P1 at the left, P2 at the right, drawn only while holding a cup |
| CP-06/CP-07: icon row, up to 8 entries, "+N" | CP-07 to CP-10: layered glass picture |
| H2 open | H2 decided: show "= Drink" (CP-11) |
| H3 icons or names | Decided: layered picture [C-1216-CUPb item 3] |
| H4 Pilot only | Decided: Standard and Pilot (CP-14) |
| CP-09: one forbidden-read list for all modes | CP-12: the list depends on the mode |

## 1. Rules (v2; see section 7 for the v2.1 overrides)

Every rule lists its source, one accepted case and one refused case. "Held item" means `game.held_by(game.players[i].id)` (`game.gd` 334).

### CP-01 One side per player, drawn only while holding a cup [C-1216-CUPb item 1]
- **P1's panel is on the left. P2's panel is on the right.** Neither panel moves to the other side.
- A panel is drawn **only while that player holds a cup** (CP-02). Otherwise **nothing** is drawn on that side: no frame, no placeholder, no "hands free".
- The panel edge and the "P1"/"P2" tag use the player's colour: P1 mint `#74c6ae`, P2 rose `#dc7887`.

Accepted: P1 holds an iced glass and P2 holds nothing → only the left panel is drawn.
Refused: any pixel of a P2 panel drawn while P2's hands are empty; P1's glass shown on the right.

### CP-02 What counts as a cup [C-1216-CUPb item 1, choice H6]
The held item is a cup when one of these engine tests holds (`game.gd` line numbers):

| Kind | Engine test | Cup under H6-A (decided) |
|---|---|---|
| Order glass, including a handed-back one | no `kind` key, `dirty` not true (874, 1377) | yes |
| Spare or filled water glass | `kind == "courtesy"` (713, 708) | yes |
| Shaker (Pilot only) | `kind == "shaker"` (1080) | **yes** |
| Dirty cup | `dirty == true` (395) | **no** |

Anything else, or nothing held, is not a cup, and nothing is drawn.

Accepted (H6-A): P2 holds the shaker → the right panel shows the shaker. P1 collects a dirty cup → nothing on the left.
Refused (H6-A): a panel for a dirty cup; no panel while a player carries a filled shaker.

### CP-03 Placement [C-1216-CUPb item 1, CODE, CAP, choice H1]
Under **H1-A (decided)**:

| Panel | Screen rect | World equivalent (x = 2·(sx−170), y = 2·(sy−56)) |
|---|---|---|
| **P1** | `Rect2(4, 108, 96, 103)`, x 4–100, y 108–211 | x −332 to −140: left of the room (the room starts at screen x 170) |
| **P2** | `Rect2(860, 108, 96, 103)`, x 860–956, y 108–211 | x 1380–1572: right of the room (the room ends at screen x 790) |

Both panels lie in the side margins, outside the room. They cover no fixture, guest, player, cabinet tag or patience strip.

Clearances, measured from the code:

| Neighbour | P1 | P2 |
|---|---|---|
| Guest bar (ends y 106) | 2 px | 2 px |
| Controls line, Agent status, header | above y 80, no overlap | none |
| Dialogue cards (section 0) | closest is Table 1's P1 card `x 66–366, y 213–345`, 2 px below; every other P1 card starts at x 164 | closest is Bar 5's P2 card `x 608–908, y 219+`, 8 px below; above y 219, P2 cards end by x 814 |
| POS `Rect2(112,144,520,274)` | 12 px to the right | none |
| Book `Rect2(103,76,754,398)` | 3 px | 3 px |
| Hover tooltip `Rect2(805,45,143,24)` | — | ends at y 69, no overlap |
| Departed notices (not Diary) y 426–524 | none | none |
| Hint bars y 494+ | none | none |
| Diary `Rect2(96,80,768,408)` and its notices at y 48–146 | **overlap** → panels are not drawn while the Diary is open (CP-14) | same |

Accepted:
- a test with every rect above, which checks that no panel rect intersects the guest bar, any `dialogue_rect()` for all 9 seats and both players, the POS, the book, the tooltip or the hint bars;
- a capture with P1 talking at Table 1 while holding a glass, where the card and the panel do not touch.

Refused:
- any panel pixel at y ≤ 106 or inside a dialogue card, the POS or the book;
- covering the controls line or the Agent-status line under H1-A.

### CP-04 Inside a panel [C-1216-CUPb item 3] — **layout and style overridden by section 7 (CP-04a, CP-18)**
Panel-local coordinates (x, y from the panel's top-left), with the panel 96×103:

| Part | Rect or position | Content |
|---|---|---|
| Header | baseline y 11, x 6–92, size 10 | "P1"/"P2" in the player colour, then the CP-06 text in cream |
| Rim band | `Rect2(8,14,32,8)` | garnish marks and the overflow mark (CP-09) |
| Body | `Rect2(8,22,32,54)` | layered segments (CP-07, CP-08) |
| Ice segment | `Rect2(8,76,32,9)` | ice (CP-07) |
| Ingredient marks | x 44–53, 9×9 icons, and "×N" at x 55 | one icon per filled group (CP-10) |
| Footer | baseline y 99, x 4–92, size 10 | the CP-11 label, or the CP-06 footer |

- The background is the same rounded plum panel as the POS and the Diary, with corner radius ≤ 4 and a 1 px edge in the player's colour.
- No text is smaller than 10 px. Nothing is drawn outside the panel rect.

Accepted: every glyph and shape of the left panel lies inside `Rect2(4,108,96,103)`.
Refused: size-9 text; a segment drawn outside `Rect2(8,22,32,54)` in panel coordinates.

### CP-05 The panel reads only the held item [AGENTS]
- The only item source is `held_by(players[i].id)`. Unlike `context_hint()`, the panel **never** falls back to a workbench item.
- It reads engine state on every redraw. It keeps no cache, history or copy.

Accepted: P1 puts the glass on slot 3 → on the next frame nothing is drawn on the left.
Refused: the left panel still showing that glass.

### CP-06 Header and picture for each kind of cup [C-1216-CUPb]
"#NN" is `"#%02d" % find_order(item.orderId).customerNumber`. It is left out if no order is found.

| Cup | Header after "P1 " | Picture | Footer |
|---|---|---|---|
| Order glass, `prepStep == 2` | "#NN" | glass outline; ice segment empty (outlined); empty body | CP-11 label (none yet) |
| Order glass, `prepStep >= 3` | "#NN", plus " shaken" if `get("shaken",false)` | ice segment filled; body per CP-07/CP-08 | CP-11 label if any |
| Handed-back glass (`rejected == true`) | "#NN", then " back #AA" in red (the first id in `handedBackBy`, then "+N" if more) | as an order glass, with the glass outline in red | CP-11 label if any |
| Spare water glass (`courtesy`, `recipe == ""`) | "Spare glass" | empty glass outline, no ice segment | — |
| Filled water glass (`courtesy`, `recipe == "tap-water"`) | "Water" | whole body filled with the water colour (section 7, CP-19), no segments, no ice | — |
| Shaker | "Shaker", then " P/8" while `progress > 0` and not `shaken`, or " shaken" | shaker outline (cap and tapered body); no ice segment; segments per CP-08 "grow" (shape in CP-04a) | — |

Accepted: a glass just taken → "P1 #02", empty ice segment. The shaker after 3 Q presses → "P2 Shaker 3/8".
Refused: a state word that no engine field supports ("ready", "correct", "garnished"); an ice segment drawn on a water glass or the shaker.

### CP-07 The layered glass [C-1216-CUPb item 3] — **colours overridden by CP-19**
- **Ice** is its own segment at the bottom. It is drawn empty and outlined while `prepStep == 2`. It is filled when `prepStep >= 3`, with small cube outlines, so it never looks like a liquid. Its colour is in CP-19.
- **Body portions** are the portions of every key in `consumed` that is **not** a rim ingredient. The rim set is `game.garnish_ingredients` in Pilot and `["garnish"]` in Standard. Each body portion fills **one segment**.
- **Fill order:** segments fill bottom-up, from the ice upwards. Portions of the same ingredient are drawn together. Ingredients are taken in `consumed`'s key order, the order each was first added.
- **Order does not matter, and the picture must not suggest it does:**
  - no numbers on segments;
  - no ghost colour or icon in an empty segment;
  - no "out of order" mark;
  - two glasses with the same counts added in different orders show the same segment count, the same colours and the same label. Only the stacking order of the groups may differ.
- Segment dividers: see CP-19.

Accepted: in an iced Gin & Tonic glass in Pilot recommend (2 segments), R on gin → the lower segment fills with gin's colour and the upper one stays empty. R on tonic → both are full.
Refused: tonic-then-gin showing a different segment count or label from gin-then-tonic; an empty segment pre-coloured with "what goes here".

### CP-08 How many segments [C-1216-CUPb items 3 and 4, LD-13, choice H7]
"Body count of drink R" = the sum of `MENU[R].recipe[k]` over keys k that are not in the rim set. It is computed from the catalog, for display only.

Pilot body counts:

| Drink | Body count |
|---|---|
| Sparkling Water | 1 |
| Gin & Tonic | 2 |
| Daiquiri | 3 |
| Margarita | 3 (salt is rim) |
| Negroni | 3 (orange is rim) |
| Espresso Martini | 4 (coffee beans are rim) |
| Old Fashioned | 4 (orange and cherry are rim) |
| Mojito | 6 (mint 2, lime slice is rim) |

The largest is **C = 6**. In Standard: gin 2, whiskey 2, water 1.

| Mode | Segments in the body (order glass) | Reads |
|---|---|---|
| **Standard** | body count of the **order's** drink, `find_order(item.orderId).drink` | allowed: the order is public |
| **Pilot recommend** (`--ordering=recommend`) | same: body count of the order's drink | allowed: the drink was named in conversation |
| **Pilot guess** | **H7-C (decided)**: while `item.recipe == ""`, **"grow"**: the body is drawn as C = 6 equal slots, filled slots are coloured, and the empty space above them is plain glass **with no dividers**, so it shows no total. Once `item.recipe != ""` (the player's own mix forms a recipe, set by the engine), the body is redrawn as exactly the body count of `item.recipe`. | `item.consumed`, `item.recipe`, `MENU[item.recipe].recipe`, `garnish_ingredients`, and the catalog constant C. **Never the order's drink.** |
| **Shaker** (Pilot, both orderings) | always "grow" with C = 6 slots and no dividers above the fill | `item.consumed` only |
| Water glass | no segments | — |

- The segment height is (body height) / N. N is the number of segments; in "grow" mode N = 6. The body height is set in CP-04a.
- **Over-fill:** if the body portions exceed N, all N segments are drawn full and the overflow mark shows the extra (CP-09). This happens:
  - in Standard, when the measured recipe has more portions than the order's, for example a Gin & Tonic measured for a Sparkling Water order;
  - in guess mode, with more than 6 body portions, or with extra mint on a formed Mojito.
  - In Pilot recommend the engine refuses extras (850).

Accepted:
- Pilot recommend, Gin & Tonic order, iced glass with gin only → 2 segments, 1 filled (the mock).
- Standard, Gin & Tonic order, after the one measuring press → 2 segments, both full, "= Gin & Tonic".
- Guess mode, target Mojito, iced glass with gin only → 6 grow slots, 1 filled, no dividers above it.
- Guess mode, after gin and tonic → `item.recipe == "gin"` (the catalog id of Gin & Tonic) → 2 segments, both full, "= Gin & Tonic".

Refused:
- **in guess mode, any segment count derived from the order** (`o.drink`, `o.recipe`, `o.ingredients`, `o.targetDrink`);
- for example, the same iced empty glass showing 6 slots for a Mojito target and 2 slots for a Gin & Tonic target.

### CP-09 Garnish and overflow on the rim [DDS-5] — **mark positions overridden by CP-20**
- Each **rim** portion (garnish) is an 8×8 mark drawn using that ingredient's icon (`IngredientArt.draw`). At most 3 are drawn; then "+N" in muted text. In Standard, `garnish` is drawn as a small mint-green leaf mark, not the default grey bottle.
- The **overflow mark**, "+k" in red, counts body portions beyond the segments.
- Rim marks never count as segments.

Accepted: a Negroni (Pilot recommend) after finishing → 3 full segments and an orange mark on the rim. A free-form glass with 8 body portions → 6 full grow slots and "+2" in red.
Refused: orange drawn as a body segment; a hidden extra portion with no overflow mark.

### CP-10 Colour plus a second cue [C-1216-CUPb item 3] — **colours and icon size overridden by CP-04a and CP-19**
- Each filled segment has a colour, and each **group** of filled segments (one ingredient) has its ingredient icon beside it. If the group has 2 or more portions, "×N" follows at size 10.
- The icon is required, not decoration.

Accepted: gin and tonic in a 2-segment glass → two different colours and two different icons.
Refused: segments with colour only and no icon; overlapping icons.

### CP-11 Label "= Drink" [DDS-5, decided by [C-1216-CUPb] item 2]
- When the held cup is an order glass (including a handed-back one) and `item.recipe` is not "" and not "tap-water", the footer shows "= {MENU[item.recipe].name}" in amber, size 10.
- If the measured width is more than 88 px, it drops the "= " prefix. If it is still too wide, it is truncated with "…". Tech's test lists the measured width of every catalog name.
- The engine sets `item.recipe`. The UI never calls `identify()`.
  - Guess mode: 1399, 1517.
  - Pilot recommend: 858 and 1184, where it is the order's drink.
  - Standard: 878, where it is the measured recipe.
- No label on the shaker or a water glass.
- The label says what the glass **is**, never whether that is what the guest wants.

Accepted: a shaken rum/lime/sugar glass in guess mode → "= Daiquiri".
Refused: a label on the unshaken glass with the same contents (the engine leaves `recipe` "" there); a label computed in `main.gd`.

### CP-12 Knowledge boundary for each mode [LD-13, AGENTS, DDS-5] — unchanged in v2.1
- **Every mode:** the panel shows no target drink and no match verdict. It shows no ✓/✗, no colour by correctness, and no "right"/"wrong"/"fits".
- **Pilot guess, forbidden reads:**
  - order fields: `order.drink`, `order.recipe`, `order.ingredients`, `order.price`, `order.targetDrink`, `order.targetRevealed`, `order.clues`, `order.matchQuality`;
  - functions: `remaining_ingredients()`, `shaker_remaining()`, `stage_ingredients()`, `shaker_candidate()`, `identify()`, `clue_fits()`;
  - event records (`game.records`, for example `ingredient_added`).
  - **Why:** in guess mode `admit()` sets `o.drink` to the target and `update_recipe()` copies its name, recipe and price (`game.gd` 366–374).
  - The only order field allowed is `customerNumber`.
- **Standard and Pilot recommend:** reading `find_order(item.orderId).drink` and `MENU[that].recipe` is **allowed**, because the order is public. `targetDrink` does not exist there. The other functions above stay unused; the panel does not need them.
- The mode switch is `game.guessing()` (1200). Panel code branches on it once, at the top.

Accepted: in guess mode, two engine states identical except the order's `targetDrink`, `drink`, `recipe`, `ingredients` and `price` give an identical panel (segment count, colours, header, footer).
Refused: any guess-mode panel output that changes when only those fields change.

### CP-13 Handed-back glass [DDS-6a]
- CP-06 applies: a red outline and "back #AA" in the header.
- The contents and the label stay visible, so players can decide whether to redirect the glass (RB-01) or pour it out.
- No suggested guest.

Accepted: guest #01 hands back a Daiquiri → "P1 #01 back #01" with a red outline, 3 full segments and "= Daiquiri".
Refused: a "try #03" hint.

### CP-14 When the panels are drawn [C-1216-CUPb item 4, CODE]

| Screen or overlay | Panels (only for players holding a cup) |
|---|---|
| Service and overtime (`game.active()`), **Standard and Pilot**, both orderings | drawn |
| Liquor cabinet open (Pilot) | drawn |
| POS open | drawn (no overlap) |
| **Diary open** | **not drawn**: the Diary rect and its departed notices overlap the panels |
| Recipe book open (Pilot) | H5-A (decided): drawn above the dim layer |
| Pause or "Window inactive" | covered by the existing overlay, which is drawn after the panels |
| Setup, tutorial, planning, settlement, week result | not drawn |

Accepted: Standard service, P1 holding a glass → the left panel is drawn. Esc → the overlay covers it.
Refused: a panel on planning or settlement; a panel drawn while the Diary is open.

### CP-15 Bottom hint lines unchanged [T21 L-17, L-22]
`context_hint()` and the functions it calls are unchanged in v2 and v2.1.

Accepted: the existing hint tests pass unedited.
Refused: a hint-text change inside T22.

### CP-16 The Agent teammate [fellowship in the X]
- An Agent player's panel follows CP-01 and CP-02 exactly like a human's.
- `agent.gd` does not read the panel and is unchanged.

Accepted: P2 Agent carrying the shaker → the right panel shows "P2 Shaker 5/8".
Refused: the Agent's panel suppressed; a change in the Agent week (21/21).

### CP-17 Drawing never changes state; no motion [AGENTS, Reduced motion]
- Only reads. No engine call that writes, emits, records misses or uses the RNG.
- No tween, pulse or flash. A new segment simply appears on the next frame, the same with Reduced motion on or off.
- No buttons are added.

Accepted: 100 redraws leave deep copies of `items`, `stock`, `cash`, `orders` and the size of `records` unchanged.
Refused: any engine difference after redraws; any `anim`-dependent drawing in the panel.

## 2. Choices (v2)

Decided in [C-1216-CUPb], and at the v2 acceptance recorded in the status history: H1-A, H2 show, H3 layered glass, H4 Standard and Pilot, H5-A, H6-A and H7-C. The options that were offered are kept below for the record.

| # | Choice | Decided | Alternatives that were offered |
|---|---|---|---|
| H1 | Exact rectangle | **A. Side margins**: P1 `Rect2(4,108,96,103)`, P2 `Rect2(860,108,96,103)` | B. The strip under the header, with the controls line hidden and the glass lying on its side |
| H5 | Recipe book open | **A. Above the dim layer** | B. Beneath it |
| H6 | What counts as a cup | **A. Glasses (including handed back), water glasses and the shaker; not the dirty cup** | B. All four; C. Glasses only |
| H7 | Guess-mode segment count | **C. Grow, then fit a formed recipe** | A. Grow only; B. Tonight's largest |

The v2.1 choices are in section 7.

## 3. Engine contract

No new engine function is needed, and `game.gd` is not in Tech's scope. v2.1 adds no engine reads.

| Read | `game.gd` line | Modes |
|---|---|---|
| `held_by(id)` | 334 | all |
| `find_order(id)` → `customerNumber` | 326, 368 | all |
| `find_order(id)` → `drink` | 368, 374 | **Standard and Pilot recommend only** |
| `MENU[x].recipe`, `MENU[x].name` | 18 (Standard), 96 (Pilot) | all; in guess mode x is only `item.recipe` |
| `garnish_ingredients` | 17, 99 (empty in Standard) | all |
| `SHAKES_REQUIRED` | 12 | Pilot |
| `guessing()`, `active()`, `pilot` | 1200, 141 | all |
| Item `kind`, `dirty`, `orderId`, `prepStep`, `consumed`, `shaken` (use `.get(…, false)`), `progress`, `rejected`, `handedBackBy`, `recipe` | 874, 1377, 1080, 708, 713, 395, 1395, 1446–1447, 1399, 1516–1517, 878, 858, 1184 | all |
| `IngredientArt.draw()` (icons) | `ingredient_art.gd` 35 | all |

- The body count, the rim set and the v2.1 panel palette (CP-19) are display constants and helpers in `main.gd`. They decide nothing.
- All panel content comes from one pure function, `held_cup_view(i)`, which returns `{}` when there is no cup; the drawing uses only that.

## 4. Tests for Tech (v2)

Each test needs a distinguishing regression and the refused case of its rule. Section 7.6 adds the v2.1 tests.

1. **Left and right placement (CP-01, CP-03):**
   - exact rects;
   - the P1 panel only on the left and the P2 panel only on the right;
   - no intersection with the guest bar, all 18 `dialogue_rect()` results (9 seats × 2 players), the POS, the book, the tooltip or the hint bars.
2. **Hands empty means nothing drawn (CP-01):** with each player's hands empty, the draw records contain no panel shapes for that side. Distinguishing case: pick up a glass and the panel appears; put it down and it disappears.
3. **Cup definition (CP-02):** for each item kind (order glass, rejected glass, spare water, filled water, shaker, dirty cup).
4. **Header and picture per kind (CP-06).**
5. **Segment count per mode (CP-08):**
   - Standard (gin order: 2, water order: 1; empty to full in one measuring press);
   - Pilot recommend (every Pilot drink matches the CP-08 table; partial fills shown);
   - guess mode (grow 6 before a recipe forms, then the formed recipe's count);
   - the shaker always grows.
6. **No target-derived count in guess mode (CP-08, CP-12):**
   - the same iced empty glass with target Mojito and with target Gin & Tonic → identical view;
   - the view is unchanged when only the order's `targetDrink`, `drink`, `recipe`, `ingredients` and `price` change;
   - a source scan of the guess branch finds none of the forbidden names.
7. **Layer fill and order independence (CP-07):**
   - gin then tonic, versus tonic then gin (Pilot recommend and guess) → the same segment count, the same filled count, the same label, and the same set of group colours;
   - no numbering, and no colour in empty segments;
   - the engine's `item.recipe` is identical in both cases (checks `identify()` order-independence, `game.gd` 1336–1356).
8. **Ice (CP-07):** empty at `prepStep` 2, filled at 3 or more; none on the water glass or the shaker.
9. **Rim and overflow (CP-09):** Negroni orange on the rim; 8 body portions in guess mode → "+2"; Standard Gin & Tonic measured for a water order → "+1".
10. **Icons (CP-10):** one icon per group; no overlaps.
11. **Label (CP-11):** "= Daiquiri" when shaken; none when unshaken; none on the shaker; the measured widths of all 8 Pilot and 3 Standard names, with the fallback applied.
12. **Visibility (CP-14):** Standard and Pilot service yes; Diary no; pause overlay above; book (H5-A) above the dim; not on planning, settlement or tutorial.
13. **Agent (CP-16):** the Agent's panel is shown; the Agent week is 21/21.
14. **Read-only (CP-17):** 100 redraws leave the state unchanged; the `buttons` count is unchanged; identical with Reduced motion on and off.
15. **Hints unchanged (CP-15).**
16. **Captures for the student** (not acceptance by themselves):
    - `cap-cup-recommend-half.png`: P1 with a half-filled Gin & Tonic and ice, P2 empty-handed (the mock);
    - `cap-cup-standard.png`;
    - `cap-cup-guess-grow.png`;
    - `cap-cup-guess-formed.png`;
    - `cap-cup-shaker.png`;
    - `cap-cup-handed-back.png`;
    - `cap-cup-table1-card.png`.
17. Full `pwsh -File tools/test-godot.ps1`, with exact counts and the three WEEK lines unchanged.

## 5. Acceptance

- Every rule CP-01 to CP-17 (v2) and CP-04a, CP-18 to CP-20 (v2.1) has its accepted and refused cases tested (sections 4 and 7.6).
- `game.gd`, `agent.gd` and `godot/data/` are unchanged.
- The Agent week is 21/21, and the WEEK lines are unchanged.
- The captures are regenerated at the v2.1 layout and delivered. The student judges whether the picture reads well.
- An independent QA review (fresh context) reports no blocking findings.
- `godot/README.md` describes the panel, for Standard and Pilot. Under v2.1 it also mentions the panel palette.

## 6. Not decided here

- Final art for the glass and shaker outlines, the ice cubes and the Standard garnish leaf. Tech chooses, within CP-04a and CP-18 to CP-20.
- Showing a glass's exact add sequence (for example gin, tonic, gin interleaved). The item does not store it, and the student said order does not matter.
- Shortening the bottom hint once the panel exists. Decide after a playtest.
- A garnish-error marker on a formed recipe. The engine does not store garnish errors on the item.
- Panels for items on the workbench or at seats. Out of scope ("holding").
- **Playtest question** (no observation exists yet): with the next external pair, on a Day 5+ shift, note:
  - whether either player looks at the side panels before handing off at the workbench;
  - whether anyone can name what is in the partner's glass from the panel alone;
  - whether anyone reads the grow-mode glass as "unfinished".

  Record what they do before explaining the panel.

---

## 7. v2.1 amendment: shadow and legibility [QA-CUP, CAP-T22, C-1216-CUPc]

### 7.0 Scope accepted for T22 (student decision, December 16, 2026)
The student said: "No need to change the colours for now; the UI will get a full revision later." Asked for the scope of this round, they chose "Shadow fix only." (translated from Chinese)

In scope now:
- **CP-18** with **V1-A**: the held-cup panel style has no shadow and no expansion; nothing draws outside the panel rect.
- From 7.6, the tests that do not depend on the deferred layout or palette: item 1 (inside the rect, including shadow), item 2 (Table 1 card pixel check), item 7 restricted to the v2 positions (Standard `garnish` leaf on the rim, 5 rim portions → 3 marks and "+2", overflow mark as implemented, no change to shaker drawing), item 8 (tutorial and overtime), item 9 (CP-12 scan strengthening), item 10 (regenerated captures at the v2 layout) and item 11 (full run).

Deferred to the later full UI revision (not implemented in T22): CP-04a, CP-19, CP-20, choices V2 and V3, and 7.6 items 3–6. The ΔE check found 2 of 190 palette pairs below 18 (vodka/ice 17.1, rum/whiskey 17.9); this stays open with the palette. Note: `design/held-cup-panel-mock.svg` was redrawn for the full v2.1 draft, so it shows the deferred layout and palette, not what T22 ships.

### 7.1 What v2.1 overrides

| v2 rule | v2.1 |
|---|---|
| CP-04: the "same rounded plum panel as the POS and the Diary" (which carries a 2 px drop shadow) | **CP-18**: the same fill, edge and radius, but **no shadow**; nothing outside the rect |
| CP-04 layout: 32 px glass, 9×9 icons, rim `Rect2(8,14,32,8)`, body `Rect2(8,22,32,54)`, ice `Rect2(8,76,32,9)`, icons at x 44–53 | **CP-04a**: 50 px glass, 12×12 icons with a colour chip, new rects |
| CP-07/CP-10: colours from `IngredientArt.SPECS[key].body`, ice `#e8f4f8`, dividers `#2a1f33` | **CP-19**: a panel-only palette with a distinctness rule; ice with a pattern; a hatch for empty glass; divider rule |
| CP-09: overflow "at the right end of the rim band" (Deviation A) | **CP-20**: exact positions for the rim marks, the rim "+N" and the body overflow chip; Tech's current position is replaced, not ratified |
| Deviation C (shaker): rim marks over the cap; tint and dividers wider than the taper | **CP-04a and CP-20**: the shaker shape is defined, segments are clipped to the taper, and the rim row beside a narrowed cap is choice **V3** |

**The panel rects are unchanged:** P1 `Rect2(4,108,96,103)`, P2 `Rect2(860,108,96,103)`. I found no hard reason to move them. The legibility gain comes from using the panel's empty right half, which held 9 px icons in v2.

### CP-18 Nothing draws outside the panel rect, including shadow [QA-CUP Finding 1, CP-03, CP-04]
- Every primitive the panel draws lies inside its panel rect: the box, the border, anti-aliasing fringes, text, icons, segments, outlines, chips and patterns. This includes any StyleBox expansion: `shadow_size`, `shadow_offset`, `expand_margin_*`.
- **Panel style (choice V1-A, recommended):**
  - a `StyleBoxFlat` with fill `#583747` (`PANEL`), a 1 px border in the player colour, corner radius 4 and anti-aliasing on;
  - `shadow_size = 0`, and every `expand_margin_*` set to 0;
  - drawn with exactly `Rect2(4,108,96,103)` or `Rect2(860,108,96,103)`.
- `art.rounded()` keeps its shadow for every other panel. Tech either adds an opt-out parameter there (`bar_art.gd` is in the T22 write scope) or builds this panel's StyleBox itself. **No other panel changes.**

Accepted:
- In `cap-cup-table1-card.png`, the Table 1 P1 card's top border row (y 213) has the same colour at x 70–100 as at x 200–230.
- The background rows y 211–212 under the panel, and column x 2–3 beside it, equal the same pixels in a capture of the same frame with P1 empty-handed.

Refused: any non-background pixel outside the rect, caused by the panel; the measured tint at the card border (QA: (106,166,149) at x 80 against (116,198,174) at x 200).

### CP-04a Panel layout, v2.1 [C-1216-CUPc, CAP-T22]
The panel is 96×103. Coordinates are panel-local. The content limit is x 4–93, y 2–101, leaving 2 px inside the 1 px border.

| Part | Rect or position | Notes |
|---|---|---|
| Header | baseline y 11, x 4–92 (88 px), size 10 | "P1"/"P2" in the player colour, then the CP-06 text in cream; clipped with "…" |
| Rim row | y 13–23 | rim marks, rim "+N", shaker cap (CP-20) |
| **Glass body** | `Rect2(5,23,50,56)` | **50×56** (v2: 32×54). Segments are 56/N tall: 28 px for 2, 18.7 for 3, 14 for 4, 9.3 for 6 (grow mode) |
| **Ice segment** | `Rect2(5,79,50,10)` | **50×10** (v2: 32×9) |
| Glass outline | 1 px cream `#f4e5c6` around `Rect2(5,23,50,66)` (body plus ice). Red `#df6066` for a handed-back glass. Water glasses outline the body only. | inside the content limit |
| **Legend column** | x 58–93: colour chip `Rect2(58,y,3,12)`, icon `Rect2(62,y,12,12)`, "×N" size 10 at x 76, baseline y+10 | **12×12 icons** (v2: 9×9), one per visible group |
| Footer | baseline y 99, x 4–92 (88 px), size 10 | CP-11 label, unchanged rule |
| Overflow chip | `Rect2(37,24,17,10)` | CP-20 |

**Legend placement:**
- Each group's icon is centred vertically on its filled segments.
- If it would overlap the icon below it, it moves up so its bottom touches that icon's top (12 px pitch).
- Icon tops are clamped to y 15–77.
- Groups with no visible segment (all their portions in the overflow) get no legend row.
- Six one-portion groups in grow mode therefore sit at tops 77, 65, 53, 41, 29 and 17, all inside y 15–89 and not overlapping.

**Shaker shape:**
- The body is a tapered quad: top (5,23)–(55,23), bottom (11,79)–(49,79). There is no ice segment.
- Every segment, tint, hatch and divider is clipped to this quad. Nothing is drawn outside the taper.
- The cap sits in the rim row (CP-20).

**Checks against the hard cases:**

| Case | Result |
|---|---|
| "= Whiskey Highball" (QA measured 88 px at size 10) | Fits the 88 px footer exactly. If the measured width with "= " exceeds 88, CP-11 drops the "= ". The test asserts the drawn footer ≤ 88 px and inside x 4–92. |
| "= Espresso Martini" (85) and "= Sparkling Water" (82) | fit |
| C = 6 grow mode | 6 slots of 9.3 px across 50 px; legend tops 77…17 as above |
| 8-portion shaker (for example rum 2, lime 2, sugar 2, mint 1, soda 1) | 6 slots full, "+2" in the overflow chip, legend rows only for groups with a visible slot |

Accepted: every primitive inside the panel rect (CP-18), at the sizes above; no two legend icons overlap; the 8-portion shaker shows 6 full slots and "+2".
Refused: a 9×9 icon; a glass narrower than 50 px; a legend icon outside y 15–89.

### CP-19 Panel palette and distinctness [C-1216-CUPc, CAP-T22, CP-10]
**Why:** the v2 colours come from `IngredientArt.SPECS`, where several pale ingredients nearly coincide:
- gin `#cfe8f0`, vodka `#eef2f5`, tonic `#e8f4f8`, soda `#dff2ea`, sugar `#f7f3ea`, sugar cube `#fbfaf6`;
- ice was `#e8f4f8`, **the same hex as tonic**.

**The panel uses its own palette (choice V2-A, recommended).** It is used only inside the held-cup panel. Room art, cabinet and prep icons, and `ingredient_art.gd` are unchanged. Icons in the legend still come from `IngredientArt.draw()`, so the icon a player learned at the cabinet is the same.

| Ingredient | Art body colour (unchanged) | **Panel segment colour** | Note |
|---|---|---|---|
| gin | `#cfe8f0` | **`#4f8fe0`** | juniper blue |
| vodka | `#eef2f5` | **`#f5f5f0`** | the only near-white liquid |
| rum (white rum) | `#b06a2c` | **`#c2703a`** | copper |
| tequila | `#e8d27a` | **`#efe6b0`** | pale straw |
| whiskey | `#c8802a` | **`#8a4b1a`** | dark amber |
| triple_sec | `#f0a040` | **`#ff8a1f`** | bright orange |
| campari | `#c0392b` | **`#d7263d`** | red |
| vermouth | `#7a2a3a` | **`#8e2c48`** | wine |
| bitters | `#6b3a1e` | **`#7b3fa0`** | purple (panel-only, chosen to stand apart) |
| coffee_liqueur | `#3b2416` | **`#5c3a21`** | brown |
| espresso | `#f4e5c6` (cup art) | **`#2a1810`** | near-black |
| tonic | `#e8f4f8` | **`#e0c8ff`** | lavender (panel-only) |
| soda | `#dff2ea` | **`#b8f0d0`** | pale green |
| plain_water | `#8fc9e8` | **`#5fb8e0`** | water blue |
| lime (juice) | `#6cbf3a` | **`#9be15d`** | lime green |
| mint | `#3fa84f` | **`#2fa84f`** | leaf green |
| sugar (cane) | `#f7f3ea` | **`#f7c6d0`** | pale pink (panel-only) |
| sugar_cube | `#fbfaf6` | **`#a89a8c`** | taupe (panel-only) |
| syrup | `#e0a43a` | **`#ffc94a`** | honey |
| Standard `garnish` (rim leaf) | none | `#6cbf3a` | rim mark only, never a segment |
| **Ice** | ice was `#e8f4f8` | **`#c4ecfa`**, with 1 px cube outlines `#5a8fb0` (3 cubes 6×6) | always the bottom segment; the pattern is its second cue |
| **Empty glass space** | 7 % white tint | **hatch**: `#583747` with 1 px `#6e4a5c` diagonal lines every 4 px | never a flat colour, so it cannot be mistaken for an ingredient |
| **Filled water glass** | `#8fc9e8` | **`#5fb8e0`** | whole body |

Rim ingredients (salt, lime_slice, orange, cherry, coffee_beans) are drawn as icons on the rim. They need no segment colour.

**Distinctness rule (tested):**
- Every pair of panel segment colours in the table, the ice colour included, differs by **CIE76 ΔE ≥ 18**. Lab is computed from sRGB with a D65 white. Every pair is checked, because free-form mixing can put any two next to each other.
- Every segment colour differs from the panel fill `#583747` by **ΔE ≥ 15**.
- **Design check status:**
  - I chose these values by hue and lightness spread, and estimated the closest pairs by hand: whiskey/rum, espresso/coffee liqueur, vodka/ice, soda/vodka, tequila/vodka and plain water/soda. Each estimate is about ΔE 19–26.
  - I did **not** compute all pairs.
  - If Tech's test finds a pair below the threshold, Tech reports the pair to Design and does not retune the colours on its own.

**Dividers:**
- A 1 px line between adjacent filled segments, in `#2a1f33`.
- If either neighbour is espresso or coffee liqueur, the line is `#f4e5c6` at 50 % alpha, so it stays visible on dark fills.
- In grow mode there are no dividers above the fill (H7-C, unchanged).

**Colour plus icon (CP-10 stands):** the 3×12 chip in the legend has the segment's exact colour, so every legend row is linked to its band by colour and identified by its icon.

Accepted:
- Gin & Tonic → a blue band (`#4f8fe0`) and a lavender band (`#e0c8ff`) above a patterned ice band, each with its own icon and chip.
- The palette test passes for every pair.

Refused: two pale bands that differ only by icon shape; ice and tonic with the same colour; an empty slot drawn as a flat colour.

### CP-20 Rim row, overflow and the shaker cap [QA-CUP Deviation A and C, CP-09]
v2 placed the overflow mark "at the right end of the rim band". Tech's current position, right of the rim band at panel x 42 and baseline y 21, is **replaced** by these exact positions:

| Mark | Position (panel-local) | Content |
|---|---|---|
| Rim marks (glass) | 8×8 at `(7+10j, 14)`, j = 0, 1, 2 | up to 3 garnish icons (Standard: the leaf) |
| Rim "+N" | size 10, muted `#ddc3c1`, x 38, baseline y 22 | the number of rim portions beyond 3 |
| **Overflow chip** | `Rect2(37,24,17,10)` inside the top-right of the body: `#452b3c` fill, red `#df6066` "+k" at size 10 | body portions beyond the segments. It is drawn over the top segment, which is always full when there is overflow. |

**Shaker cap and garnish (choice V3):**
- **V3-A (recommended):** the shaker's cap is narrowed to `Rect2(8,14,14,9)`. Rim-ingredient portions in the shaker are drawn as rim marks at `(26,14)` and `(36,14)` (at most 2), then "+N" at x 46, baseline y 22. This is consistent with the glass: what will sit on the rim after pouring is shown on the rim now.
- **V3-B:** on the shaker every portion, garnish included, counts as a body segment, and the full-width cap `Rect2(17,14,26,9)` stays clean. **Cost:** a garnish shown inside the shaker jumps to the rim when poured into the glass.

Either way, nothing is drawn over the cap.

Accepted (V3-A): salt in the shaker → a narrowed cap and one salt mark at (26,14). Five rim portions on a glass → 3 marks and "+2". 8 body portions → the "+2" chip at `Rect2(37,24,17,10)`.
Refused: a rim mark over the cap; overflow drawn outside the glass column; a rim "+N" that reaches the legend column (x ≥ 58).

### 7.5 Choices for the student (v2.1)

| # | Choice | Recommended (A) | Alternative and its cost |
|---|---|---|---|
| V1 | Panel style | **A. No shadow** (CP-18). Simplest; the panel reads as a flat card at 96 px. | **B. Inset shadow**: draw the box as `Rect2(4,108,96,101)` with its 2 px shadow ending at y 211, inside the rect. **Cost:** 2 px less height, which squeezes the footer (baseline y 99 would sit 1 px above the box edge), and a slightly different look from the POS and the Diary anyway. |
| V2 | Segment colours | **A. A panel-only palette** (CP-19 table). It fixes the pale cluster at the source, and each ingredient gets its own hue. | **B. Keep the art colours and override only the pale group** (gin, vodka, tonic, soda, sugar, sugar cube, plain water, ice). **Cost:** less work, but the art's oranges and browns stay close together (rum `#b06a2c`, whiskey `#c8802a`, triple sec `#f0a040`, syrup `#e0a43a`), so an Old Fashioned next to a rum mix may again rely on icons. |
| V3 | Garnish put into the shaker | **A. Narrowed cap with rim marks beside it** (CP-20) | **B. Count the garnish as a shaker body segment.** **Cost:** it jumps to the rim on pouring. |

The rects are not offered as a choice: v2.1 keeps H1-A unchanged.

### 7.6 Tests to add for v2.1 (Tech)
Each test needs a distinguishing regression.

1. **Inside the rect, including shadow (CP-18):**
   - for each panel, the bounding box of every primitive, plus any StyleBox expansion (`shadow_size`, `shadow_offset`, `expand_margin_*`), lies inside `Rect2(4,108,96,103)` or `Rect2(860,108,96,103)`;
   - the panel StyleBox has `shadow_size == 0`.
   - Distinguishing: restoring the 2 px shadow fails the test.
2. **Pixel check at the Table 1 card (CP-18):**
   - in a fresh `cap-cup-table1-card.png`, row y 213 at x 70–100 equals row y 213 at x 200–230;
   - rows y 211–212 for x 2–102, and columns x 2–3 for y 106–213, equal the same pixels in a capture of the same frame with P1 empty-handed.
3. **v2.1 geometry (CP-04a):**
   - body `Rect2(5,23,50,56)`, ice `Rect2(5,79,50,10)`, legend icons 12×12 at x 62;
   - six one-portion groups in grow mode → icon tops 77, 65, 53, 41, 29, 17 and no overlaps;
   - a 2-segment fit → two 28 px segments.
4. **Label width (CP-04a, CP-11):** all 8 Pilot and 3 Standard names; the drawn footer is ≤ 88 px and inside x 4–92; "= Whiskey Highball" is shown with "= " only if its measured width is ≤ 88.
5. **8-portion shaker (CP-04a, CP-20):** 6 full slots, the "+2" chip at `Rect2(37,24,17,10)`, every segment, divider and hatch pixel inside the taper quad, and nothing over the cap.
6. **Palette (CP-19):**
   - every pair of the 19 segment colours plus ice has ΔE ≥ 18;
   - each has ΔE ≥ 15 against `#583747`;
   - the drawn Gin & Tonic bands have different colours;
   - ice has its cube pattern; empty space uses the hatch;
   - the divider is cream when next to espresso or coffee liqueur.
   - Any failing pair is reported to Design, not retuned.
7. **CP-09 / CP-20 coverage (QA gaps):**
   - the Standard `garnish` leaf is on the rim and is not the grey bottle;
   - 5 rim portions → 3 marks and "+2";
   - the overflow chip position;
   - shaker garnish per V3.
8. **Tutorial and overtime (CP-14, QA gap):** no panel during the Pilot tutorial phase; a panel during `overtime` while a cup is held.
9. **CP-12 scan strengthening (QA gap; rule unchanged):** the guess-branch source scan also rejects `get("drink"`, `["drink"]`, `get("recipe"`, `["recipe"]`, `get("ingredients"`, `["ingredients"]` and `get("targetDrink"` on order dictionaries. Item fields such as `item.recipe` remain allowed, so the scan must target order variables.
10. **Regenerated captures** at the v2.1 layout (the same seven names as section 4, item 16), for the student to look at.
11. Full `pwsh -File tools/test-godot.ps1`, with exact counts and the three WEEK lines unchanged. All v2 tests still pass, with layout constants updated to CP-04a.

### 7.7 Not changed by v2.1
- The panel rects, the visibility rules, the cup definition, the segment counts per mode, the "= Drink" label rule and the hint lines.
- **The guess-mode knowledge boundary, CP-12, is untouched.** The palette and layout read no new engine field.
- `game.gd`, `agent.gd` and `godot/data/` stay unchanged.
