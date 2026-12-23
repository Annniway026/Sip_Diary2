# Spec: Held-cup panel (T22, v2.4 rectangle and bare-name revision)

Status: **The creator approved v2.4 on December 16, 2026, with choices R1-B, R2-A and R3-A [C-1216-CUPd, C-1216-CUPe]. Section 7.8 has the details.** Tech may implement v2.4. Fresh-context QA and an independent review follow, as for v2.3. The v2.1 shadow fix (CP-18 / V1-A) and the v2.2 service labels remain in force.

**Amended December 22, 2026 by [UNIVERSAL-GLASS-SPEC.md](UNIVERSAL-GLASS-SPEC.md) UG-16:** in guess ordering there is no "Spare glass", and a water glass shows its ice band. **[LIFT-MIX-SPEC.md](LIFT-MIX-SPEC.md):** a lifted glass shows " lifted" after the player tag, and a glass that still needs its lift has no name.

History:
- v1: Design's draft. Two panels side by side in a strip under the header, an icon row, Pilot only. Choices H1–H5.
- v2: the creator's revisions [C-1216-CUPb]:
  - P1 at the top left and P2 at the top right, each drawn only while that player holds a cup;
  - H2 decided as recommended;
  - a layered glass picture replaces the icon row;
  - Standard and Pilot both show it.

  Section 0b records what v2 replaced.
- v2 was accepted by the creator on December 16, 2026 ("As recommended; hand it to Tech.", translated from Chinese). The decisions were H1-A, H2 show, H3 layered glass, H4 Standard and Pilot, H5-A, H6-A and H7-C. It was handed to Tech as T22, and Tech implemented it.
- v2.2: **Revised December 16, 2026 by [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md) [C-1216-UI]:** the header no longer shows "#NN" and the handed-back flag reads " back" or " back ×N" (UI-03). The top guest bar is gone (UI-04), so the placement limits below that cite it are historical; the panels keep their rects.
- v2.1 covers:
  - the shadow fix and legibility, after the independent QA review [QA-CUP] and the creator's decision [C-1216-CUPc];
  - the QA coverage gaps;
  - the wording for Deviation A.

  See section 7.
- v2.3: the Menu-style revision, approved in [C-MENU-DECISION] and implemented by Tech (see the Tech note; no independent QA review yet).
- **v2.4:** the creator's decisions [C-1216-CUPd], approved with R1-B, R2-A and R3-A [C-1216-CUPe], December 16, 2026:
  - one plain rectangle (same width top to bottom, no taper, no stem) replaces the neutral tumbler for every order glass until the engine's exact fact names a recipe; then the v2.3 confirmed shapes apply (CP-04b);
  - the courtesy water glass is also the rectangle, and the shaker is unchanged;
  - the footer shows the bare drink name with no "= " prefix (CP-11b);
  - CP-21 states which vessel each held item uses, with the edge cases.

  See [section 7.8](#78-rectangle-and-bare-name-revision-v24).

Approved [section 7](#7-menu-style-revision-v23) and the [960×540 mock](held-cup-panel-mock.svg). The mock pairs a handed-back Negroni with an overflowing shaker to show both sides. In v2.4 its footer reads "Negroni" with no prefix (CP-11b). Its Negroni is an exact recipe in a confirmed-recipe rocks glass, which is correct under R1-B. The shaker is unchanged under R3-A. The mock does not show the CP-04b rectangle, which applies only to glasses without the exact fact. The v2.2 service labels remain in force.

## Sources

- **[C-1216-CUP]** Creator request, December 16, 2026, given in the development chat. Creator's words (translated from Chinese):
  > "I want the top-right corner of the game screen to show what is already in the cup the current player is holding: for example, ice has been added, a certain drink ingredient has been added, and so on. Design agent, please refine this rule."
- **[C-1216-CUPb]** Creator revision of v1, December 16, 2026, given in the development chat. Creator's words (translated from Chinese):
  > "1. H1: player 1 goes at the top left, player 2 at the top right. Show it only when the player is holding a cup. When either player's hands are empty, that side shows nothing. 2. H2: as you recommended. 3. H3: show materials as a picture: the glass is split into several layers, with ice shown at the bottom. For example a Gin & Tonic needs only two ingredients in total, so the glass is split into 2 parts; adding one ingredient fills one part. For built drinks, the order of adding does not affect the finished drink. 4. H4: in both Standard and Pilot."

  Design reading:
  - Item 1: the creator wants P1's panel at the top-left of the screen. The space directly under the header is taken (section 0), so the exact rectangle is choice H1.
  - Items 2–4 are taken as written.
- **[QA-CUP]** Independent QA review of T22, December 16, 2026.
  - No blocking findings.
  - Finding 1: the drop shadow from `art.rounded()` (`bar_art.gd` 28–30, `shadow_size=2`, `shadow_offset=(0,2)`) draws outside the panel rect. It tints the top border of the Table 1 P1 card (decoded pixels in `cap-cup-table1-card.png`).
  - Coverage gaps: no test that every primitive stays inside the rect; the Standard rim leaf and ">3 rim → +N" are untested; tutorial and overtime are untested; the CP-12 scan misses `get("drink"` and `["drink"]`.
  - Deviation A: overflow and extra-rim marks are drawn right of the rim band.
  - Deviation C note: a garnish on the shaker draws over the cap, and the tint and dividers span the full width beyond the tapered outline.
  - The reviewer noted that legibility breaks no rule and "stays a creator judgement".
- **[CAP-T22]** Captures in `godot/test-output/t22/` that I examined: `cap-cup-guess-formed.png` and `cap-cup-shaker.png`.
  - In the formed Gin & Tonic, the glass is about 34 px wide, and the gin, tonic and ice bands are all pale white or blue.
  - The icons are 9×9.
  - The coordinator reported the same for `cap-cup-both.png`, `cap-cup-standard.png` and `cap-cup-handed-back.png`.

  These are captures, **not playtest observations**.
- **[C-1216-CUPc]** Creator decision after reading the QA review, December 16, 2026, given in the development chat. Creator's words (translated from Chinese): "Fix the shadow and the legibility together."
- **[DDS-5]** [DRINK-DISCOVERY-SPEC.md](DRINK-DISCOVERY-SPEC.md) section 5: free-form mixing; hints show the glass contents and the drink name once the contents form a menu recipe.
- **[DDS-6a]** Same file, section 6a (RB-01 to RB-06): handed-back glasses.
- **[LD-13]** [LLM-DIALOGUE-SPEC.md](LLM-DIALOGUE-SPEC.md) LD-13: no target drink name anywhere during service, except a name clue the guest said.
- **[T21]** [INGREDIENT-LAYOUT-SPEC.md](INGREDIENT-LAYOUT-SPEC.md): cabinet tags, hint lines, screen-rectangle conventions.
- **[AGENTS]** `AGENTS.md`: `game.gd` owns state; the UI displays engine state and computes no rules.
- **[C-MENU]** Creator's full held-cup revision request, December 16, 2026. Match the Menu artwork, keep current placement and segment semantics, read no order data, and show a name only for an exact Menu recipe.
- **[C-MENU-DECISION]** Creator's reply approving section 7, December 16, 2026, in this development chat. It supersedes the earlier blanket order-read restriction, selects V2-A and V3-A, and requires catalog-derived capacity. See 7.7.
- **[C-1216-CUPd]** Creator decisions, December 16, 2026, in the development chat. The coordinator passed them on to Design after the creator looked at the six-profile contact sheet (`godot/test-output/t22/cup-profiles-sheet.png`) and asked how many glass shapes there are. Creator's words (translated from Chinese):
  > 1. Until it is done, there is no need to tell glass types apart; use one rectangle, the same width at the top and the bottom, to represent the glass.
  > 2. Once [the glass] perfectly matches one drink's recipe, show the name directly, without the prefix "=".

  Design reading:
  - Item 1 leaves out its subject: "until it is done". It could mean "until the drink is made" or "until the glass art is done properly".
  - The creator confirmed "until the drink is made" in [C-1216-CUPe]. That is **R1-B**.
  - Item 2 is taken as written. Naming still needs the v2.3 exact-recipe fact, unchanged.
- **[C-1216-CUPe]** Creator's choices on v2.4, December 16, 2026, in the development chat. The coordinator relayed them to Design.
  1. The coordinator restated decision 1 to the creator as: rectangle until the exact fact names the recipe, then the v2.3 confirmed shapes, with the shapes themselves left as an open item. The creator replied (translated from Chinese): "The reading is right; show me when Design is done." This was given before Design's draft. It selects **R1-B**, and Design's draft recommendation of R1-A does not apply.
  2. The coordinator asked (translated from Chinese): "Follow Design's recommendation for both R2, the water glass, and R3, the shaker?" The creator replied (translated from Chinese): "Follow the recommendations for both." This selects **R2-A** (a rectangle courtesy glass with no ice band) and **R3-A** (the shaker unchanged).
- **[PROFILE-SHEET]** `godot/test-output/t22/cup-profiles-sheet.png`, which I examined. Balloon, coupe and martini look alike, and their stems are hidden behind the ice band. This is a capture, **not a playtest observation**.
- **[MENU-ART]** [Harbor Menu](../godot/scripts/harbor_menu.gd), [resin atlas accessors](../godot/scripts/resin.gd), [inventory artwork](../godot/assets/inventory.png), and `draw_recipe_book()` in [main.gd](../godot/scripts/main.gd). Harbor provides the control and card treatment. The recipe book and atlas provide the finished drink imagery and ingredient art.
- **[CODE]** Read only for this spec. Line numbers are from the working tree on December 16, 2026.
  - `godot/scripts/main.gd`: `_draw()` 592–631, `draw_header()` 661–670, `draw_service()` 938–1010 (the controls line at 1008–1010, the Agent status at 1007), `guest_feedback()` 1025–1033, `dialogue_rect()` 1053–1056, `draw_context_hints()` 1145–1153, `context_hint()` 1155–1189, `draw_pos()` 1239–1241, `draw_recipe_book_button()` 1283–1296, `draw_recipe_book()` 1318–1319, `draw_diary()` 1377, `draw_departed_reply_notices()` 652–657, `world()` 840. The T22 panel code is at about 1507–1712 (constants `CUP_*` at 1507–1516).
  - v2.4 reads (same working tree): `main.gd` `CUP_RECIPE_PROFILES` 1620, `fit_cup_label()` 1668–1671, `held_cup_view()` 1673–1724 (courtesy profile at 1684, exact-fact label at 1700–1704), `cup_vessel_edge()` 1851–1864 (stem and foot at 1862–1864), `cup_ice_facets()` 1866–1877, `draw_held_cup()` 1938–1972. `held_cup_art.gd` `PROFILE_DEPTHS` and `PROFILES` 29–37, `_profile_left()` 42–50, `vessel_edges()` 52–57 (right edge = 62 − left, mirrored about x 31).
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
| y 80–106, x 16–944 | Guest/patience bar (the "#01 / Bar 1 / 97s" markers). Removed December 16, 2026 (SERVICE-LABELS-SPEC UI-04). |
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
| H2 open | H2 decided: show "= Drink" (CP-11). **v2.4: the bare name, with no "= " (CP-11b).** |
| H3 icons or names | Decided: layered picture [C-1216-CUPb item 3] |
| H4 Pilot only | Decided: Standard and Pilot (CP-14) |
| CP-09: one forbidden-read list for all modes | CP-12: the list depends on the mode |

## 1. Rules (v2 and v2.2 service-label notes)

Section 7 defines the approved Menu-style changes. The rules below record the original baseline where section 7 replaces them.

> **v2.4 note [C-1216-CUPd]:** wherever sections 1–5 show a footer as "= Drink" (for example "= Gin & Tonic" or "= Daiquiri"), v2.4 shows the bare name ("Gin & Tonic", "Daiquiri"). CP-11b in section 7.8 governs. Those examples stay as historical text.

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
> **Revised December 16, 2026 by [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md) [C-1216-UI]:** "#NN" and " back #AA" are no longer shown. An order glass's header is empty after "P1 " (plus " shaken" when shaken); a handed-back glass shows " back", or " back ×N" for more than one guest (UI-03). The table below is the v2.1 text.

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

Currently Pilot C is 6. In Standard: gin 2, whiskey 2, water 1. Under [C-MENU-DECISION], derive C from the largest body count in the current mode's catalog, including locked recipes. Both mode catalogs source portion counts from `menu.json`. Move the existing Standard ratios there verbatim. The live ratios stay the same.

| Mode | Segments in the body (order glass) | Reads |
|---|---|---|
| **Standard** | body count of the **order's** drink, `find_order(item.orderId).drink` | allowed: the order is public |
| **Pilot recommend** (`--ordering=recommend`) | same: body count of the order's drink | allowed: the drink was named in conversation |
| **Pilot guess** | **H7-C**: while `item.recipe == ""`, draw C equal grow slots. Fill bottom-up with no dividers above the fill. Once the engine assigns an item recipe, fit its body count. The legacy item recipe that drives the v2 fit is independent of the exact footer fact. | `item.consumed`, `item.recipe`, the current mode's catalog and rim set. No order read. |
| **Shaker** (Pilot, both orderings) | always grow with C slots and no dividers above the fill | item contents and the current mode's catalog/rim set |
| Water glass | no segments | — |

- Segment height is CP-04a body height / N. Grow mode uses N = C. Fit uses the appropriate catalog recipe's body count. Evaluate the actual derived counts against the CP-04a fit limits.
- **Over-fill:** if the body portions exceed N, all N segments are drawn full and the overflow mark shows the extra (CP-09). This happens:
  - in Standard, when the measured recipe has more portions than the order's, for example a Gin & Tonic measured for a Sparkling Water order;
  - in guess mode, with more than C body portions, or with extra mint on a legacy fitted Mojito.
  - In Pilot recommend the engine refuses extras (850).

Accepted:
- Pilot recommend, Gin & Tonic order, iced glass with gin only → 2 segments, 1 filled (the mock).
- Standard, Gin & Tonic order, after the one measuring press → 2 segments, both full. CP-11 names the drink once the bench steps and garnish are complete.
- Guess mode, target Mojito, iced glass with gin only → 6 grow slots, 1 filled, no dividers above it.
- Guess mode, after gin and tonic → `item.recipe == "gin"` (the catalog id of Gin & Tonic) → 2 segments, both full, "= Gin & Tonic" (v2.4: "Gin & Tonic").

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

### CP-11 Label "= Drink" [DDS-5, decided by [C-1216-CUPb] item 2] — **superseded by 7.5a (v2.3) and CP-11b (v2.4): the label is the bare name**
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
  - The only order field allowed is `customerNumber`. **Revised December 16, 2026 by [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md) [C-1216-UI]:** the panel no longer reads it either (UI-03).
- **Standard and Pilot recommend:** reading `find_order(item.orderId).drink` and `MENU[that].recipe` is **allowed**, because the order is public. `targetDrink` does not exist there. The other functions above stay unused; the panel does not need them.
- The mode switch is `game.guessing()` (1200). Panel code branches on it once, at the top.

Accepted: in guess mode, two engine states identical except the order's `targetDrink`, `drink`, `recipe`, `ingredients` and `price` give an identical panel (segment count, colours, header, footer).
Refused: any guess-mode panel output that changes when only those fields change.

### CP-13 Handed-back glass [DDS-6a]
> **Revised December 16, 2026 by [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md) [C-1216-UI]:** the flag is " back" (or " back ×N"), with no guest number. Accepted now: "P1 back" with a red outline, 3 full segments and "= Daiquiri" (v2.4: "Daiquiri"; vessel per CP-21).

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

The v2.1 choices are in section 7. The v2.4 choices (R1-B, R2-A, R3-A, decided) are in section 7.8.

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
11. **Label (CP-11):** "= Daiquiri" when shaken; none when unshaken; none on the shaker; the measured widths of all 8 Pilot and 3 Standard names, with the fallback applied. (v2.4: "Daiquiri", see 7.6 item 8.)
12. **Visibility (CP-14):** Standard and Pilot service yes; Diary no; pause overlay above; book (H5-A) above the dim; not on planning, settlement or tutorial.
13. **Agent (CP-16):** the Agent's panel is shown; the Agent week is 21/21.
14. **Read-only (CP-17):** 100 redraws leave the state unchanged; the `buttons` count is unchanged; identical with Reduced motion on and off.
15. **Hints unchanged (CP-15).**
16. **Captures for the creator** (not acceptance by themselves):
    - `cap-cup-recommend-half.png`: P1 with a half-filled Gin & Tonic and ice, P2 empty-handed (the mock);
    - `cap-cup-standard.png`;
    - `cap-cup-guess-grow.png`;
    - `cap-cup-guess-formed.png`;
    - `cap-cup-shaker.png`;
    - `cap-cup-handed-back.png`;
    - `cap-cup-table1-card.png`.
17. Full `pwsh -File tools/test-godot.ps1`, with exact counts and the three WEEK lines unchanged.

## 5. Acceptance

This is the historical T22 acceptance list. Section 7.6 defines the checks for the Menu-style revision, including its read-only engine display fact.

- Every rule CP-01 to CP-17 (v2) and CP-04a, CP-18 to CP-20 (v2.1) has its accepted and refused cases tested (sections 4 and 7.6).
- `game.gd`, `agent.gd` and `godot/data/` are unchanged.
- The Agent week is 21/21, and the WEEK lines are unchanged.
- The captures are regenerated at the v2.1 layout and delivered. The creator judges whether the picture reads well.
- An independent QA review (fresh context) reports no blocking findings.
- `godot/README.md` describes the panel, for Standard and Pilot. Under v2.1 it also mentions the panel palette.

## 6. Not decided here

- Final art for the glass and shaker outlines, the ice cubes and the Standard garnish leaf. Tech chooses, within CP-04a and CP-18 to CP-20.
- Showing a glass's exact add sequence (for example gin, tonic, gin interleaved). The item does not store it, and the creator said order does not matter.
- Shortening the bottom hint once the panel exists. Decide after a playtest.
- A garnish-error marker on a formed recipe. The engine does not store garnish errors on the item.
- Panels for items on the workbench or at seats. Out of scope ("holding").
- **v2.4, open:** a redesign of the confirmed-recipe shapes (rocks, highball, balloon, coupe, martini). [C-1216-CUPd] and [C-1216-CUPe] do not ask for one, and the creator's confirmed reading leaves the shapes as an open item. Under R1-B these shapes still appear on exact glasses. The problems seen in [PROFILE-SHEET] remain:
  - balloon, coupe and martini look alike;
  - their stems are hidden behind the ice band;
  - the "short rounded transitions" that CP-04a asks for are missing since Tech switched to linear interpolation (Tech note).
- **Playtest question** (no observation exists yet): with the next external pair, on a Day 5+ shift, note:
  - whether either player looks at the side panels before handing off at the workbench;
  - whether anyone can name what is in the partner's glass from the panel alone;
  - whether anyone reads the grow-mode glass as "unfinished".
  - **v2.4 addition:** whether either player notices when a glass becomes an exact recipe. At that moment the rectangle changes to the confirmed shape and the name footer appears. Note whether anyone says or points at the name or the new shape before serving.

  Record what they do before explaining the panel.

---

## 7. Menu-style revision (v2.3)

### 7.0 Scope and precedence

The creator reopened CP-04a, CP-19, CP-20 and choices V2/V3 in [C-MENU] and approved the Menu revision in [C-MENU-DECISION]. The earlier v2.1 decision accepted CP-18 only. The approved revision supersedes the display details in CP-04, CP-07 to CP-11 and the historical engine contract where they differ. CP-12's per-mode public-order permissions still apply. The v2.2 guest-label decision and CP-01 to CP-03 and CP-13 to CP-18 still govern placement, visibility, returned glasses and paint bounds.

**v2.4 precedence (approved [C-1216-CUPe]).** Section 7.8 overrides these parts of section 7:
- CP-04a's neutral-tumbler rule;
- CP-04a's "Examples" entry for the courtesy glass;
- 7.5a's footer text and fit rule;
- the parts of 7.6 that those rules change.

CP-04a's confirmed-recipe shapes stay in force for exact glasses (R1-B). Everything else in section 7 stands.

### 7.1 Menu references

| Reference in the current build | Application in the panel |
|---|---|
| Harbor's `frame()`, `box()` and `keycap()` use a warm edge, cream inset, teal face, small highlight and rounded corners. | Use nested shapes with inset depth. The held-cup frame has zero outside shadow or expansion (CP-18). |
| Harbor's `caption()` uses the Menu's bold font. Jade/coral and mint/peach distinguish the players in setup and service. | Use the same caption face, with a player accent in the top plate and a gold-rimmed cream inset footer. The returned state copies the service warning color. |
| The recipe book's recessed dish and `kit.drink()` render clear, softly rounded glassware with a bright lip, side reflections, warm base and cut ice. | Draw a dynamically filled vessel in an inset well. Use the atlas silhouettes as references for the vessel profile. Draw only the contents the held item actually has. A finished atlas sprite would paint its own liquid, ice and garnish and cannot serve as the panel's vessel. |
| The inventory atlas contrasts juniper glass, cool cans, warm spirits, fruit, creamy sugar and dark coffee. Its garnish sprites also appear in the recipe book. | Reuse atlas ingredient and garnish icons via the existing lookup. Use a measured color for the central pigment of each band, with the same pigment in its legend chip. |

CP-18 applies to every painted primitive, including text ink, antialiasing, inset lips and any StyleBox margin. For the paired Table 1 captures, compare y 211–212 and x 2–3 against the empty-handed frame and compare row y 213 at x 73–100 against x 203–230. Check x 70–72 against the empty-handed frame as the corner has its own coverage. A returning 2 px drop shadow is the refused case.

### CP-04a Panel layout and vessel drawing [C-MENU, MENU-ART]

> **v2.4 [C-1216-CUPd, C-1216-CUPe]:** the neutral rocks tumbler is replaced by the CP-04b rectangle in two cases: every order glass without an exact recipe, and the courtesy glass (R2-A). The profile table below stays in force for exact recipes (R1-B) and for the shaker (R3-A). The frame, plate, well, y bands, legend and footer rect below are unchanged.

P1 remains `Rect2(4,108,96,103)` and P2 remains `Rect2(860,108,96,103)`. The following coordinates are panel-local and use the 960×540 logical canvas.

| Part | Rect or placement | Treatment |
|---|---|---|
| Frame | Outer ink-teal 96×103, radius 8; gold lip inset 1; cream face inset 2; 1 px light edge inside the face | Harbor `TEAL #214b53`, `GOLD #ffd583`, `MILK #fff5d9`. Inset depth only. |
| Player plate | `Rect2(3,3,90,14)`, radius 6; player mark and caption inside x 6–90 | Teal with 1 px lighter top lip. Player mark in mint or peach. Keep the existing held-item text and back flag, fitting it within the plate at 9–10 px. |
| Well | `Rect2(4,18,54,70)`, radius 12 | Settings' cream inset `#f5e5c1` and warm edge `#e5c693`. |
| Body and ice | Body is 47 px high, y 28–75, maximum width 50 px, x 6–56. Order-glass ice is y 75–85, 10 px high. Water and shaker have no ice band. | Symmetrical clear silhouette, warm/cool highlights and a 1 px perimeter. Change outline to coral `#ae433d` for a returned glass while retaining all contents. Reserve y 86–88 for stem/foot or base specular. |
| Ingredient legend | Chip `Rect2(59,t+2,4,6)`; atlas icon `Rect2(64,t,10,10)`; count area `Rect2(75,t,17,10)` | Exactly one row per visible group, no row for a group whose portions all overflow. Draw `×N` only for repeated portions in bold ink, width-fitted at 8–9 px. |
| Name footer | `Rect2(3,89,90,12)`, text inside x 5–91 | Warm capsule with 1 px gold edge and bold teal text. Draw only when CP-11 supplies a name. |

Derive the legend row count from distinct ingredients with a visible segment. In the 60 px legend lane at y 28–88, use pitch `min(10, floor(60 / visible_rows))` for a nonempty legend. Use a square icon of that pitch and center the chip and count vertically. Lay out rows bottom to top, aiming for each group's visible midpoint minus half the pitch and reserving space for the remaining rows. Six rows use 10 px and eight use 7 px. A fixture with eight body portions across six ingredients gives eight 5.875 px bands and six legend rows. A fitted two-portion body has two 23.5 px bands. Grow mode has no dividers in the empty area.

**Fit protection and future choices [C-MENU-DECISION].** A segment needs at least 4 logical px and a legend icon at least 7 px. If a future catalog exceeds either limit in a displayed cup, retain the derived counts and render an explicit “Layout limit” notice in place of the body and legend. Keep the holder, rim, true overflow and exact footer. No live recipe reaches this limit. If later ratios do, the creator can choose a taller panel (requires renewed placement checks), a two-column legend, or a compact count summary (less emphasis on individual bands). The warning exposes the condition without selecting a permanent overflow layout.

Use the cross-sections below as outer x extents at the given y. Connect them with short rounded transitions so the rim and base read like the atlas. Keep the interior fills, dividers, glints and ice clipped to the inner profile, at least 1 px inside its x extents. A filled band keeps its required y interval across the widest part of the vessel. The rounded mouth is a cream top glint above a muted blue bottom lip. Draw a broken side reflection and a warm base edge. A shaker uses a satin steel gradient and shoulder glint.

| Profile | y 28 | y 33 | y 66 | y 75 | y 85 | Examples |
|---|---|---|---|---|---|---|
| Rocks tumbler | 7–55 | 7–55 | 8–54 | 9–53 | 12–50 | ~~Neutral or incomplete cup~~ (v2.4: CP-04b rectangle), Negroni, Old Fashioned |
| Highball | 12–50 | 12–50 | 13–49 | 14–48 | 16–46 | Mojito, Sparkling Water, Whiskey Highball, ~~courtesy water~~ (v2.4, R2-A: CP-04b rectangle) |
| Balloon | 8–54 | 6–56 | 10–52 | 15–47 | 22–40 | Gin & Tonic |
| Coupe | 8–54 | 7–55 | 14–48 | 19–43 | 22–40 | Daiquiri, Margarita |
| Martini | 7–55 | 8–54 | 17–45 | 21–41 | 24–38 | Espresso Martini |
| Shaker | 7–55 | 7–55 | 11–51 | 13–49 | — | Shaker only, y 75 is the bottom (v2.4, R3-A: unchanged) |

Balloon, coupe and martini have a short centered stem and a rounded foot within y 85–88. The silhouette follows only the held kind or an engine-confirmed recipe (see CP-11). ~~Use the neutral tumbler until a recipe is known.~~ **v2.4 (R1-B): use the CP-04b rectangle until the exact fact names a recipe. Then use that recipe's profile from this table.** All profiles share the same segment capacity and ice height rules.

**Accepted:** six visible portions remain readable beside the same narrow panel. An exact Gin & Tonic shows a rounded balloon with a clear rim. An exact Negroni shows its actual orange garnish in a rocks tumbler. **Refused:** an incomplete glass takes the shape of the guest's target, an atlas sprite adds an unearned garnish, a legend row overlaps another, or a taper paints fill outside its outline.

### CP-19 Palette, glass finish and distinctness [C-MENU, MENU-ART]

The proposed pigment cores are derived from the atlas families, adjusted for separation on the cream well. These are opaque sRGB anchors for every rendered liquid/ice pigment and the matching legend chips. The rendered base pigment covers at least 60% of each band at every full-width interior row. Shadows and reflections stay in the margins. The rightmost column indicates the Menu reference for the hue, including where the reference is a bottle/ingredient rather than its liquid.

| Pigment | Core | Menu reference |
|---|---|---|
| Gin | `#438e8a` | Blue-green bottle glass |
| Vodka | `#f4e8e6` | Near-clear body with warm pearl light |
| Rum | `#a25b3b` | Copper round bottle |
| Tequila | `#ecd36c` | Straw-yellow spirit |
| Whiskey | `#a66a1f` | Golden amber in the square bottle and rocks glass |
| Triple sec | `#e97c24` | Orange cordial bottle |
| Campari | `#c7332d` | Red bitter liqueur |
| Vermouth | `#712b3b` | Wine-red bottle |
| Bitters | `#8b4973` | Dark red-brown bottle, shifted toward plum to separate it from vermouth |
| Coffee liqueur | `#563726` | Brown bottle |
| Espresso | `#291b16` | Dark espresso martini bowl |
| Tonic | `#8bb4d7` | Powder blue can |
| Soda | `#a3c49d` | Soft green can |
| Plain water | `#428cbe` | Blue pitcher, deepened to separate it from tonic |
| Lime | `#a6bc42` | Yellow-green cut lime |
| Mint | `#659c46` | Darker leaf green |
| Sugar | `#ebc2ae` | Warm sugar and terracotta bowl |
| Sugar cube | `#aea19f` | Cooler shaded cube face |
| Syrup | `#d9a339` | Honey-gold jar |
| Ice | `#c1e5f4` | Clear ice with cool blue edges |

Test 190 distinct pairs of the 20 sRGB cores at CIE76 ΔE ≥ 18 with D65 white. Each core must also be at least ΔE 15 from the well `#f5e5c1`. Computed on the exact hex values above, the minimum pair distance is **18.74** (vodka/ice), rum/whiskey is **20.16**, and the closest well distance is **15.93** (sugar). These are numerical checks on the design tokens. QA also checks the pixels that actually carry these colors.

Use a short colored meniscus and bright edge like the Menu drinks. At boundaries use a 1 px separator with contrast against both neighboring cores. Use deep teal `#234441` for light pairs and cream `#fff5d9` for dark pairs. For mixed light/dark pairs, keep the boundary between the pigments and add a short gleam only on the dark side. The well's neutral color and a side reflection show empty space. Keep empty spaces free of core pigments, dividers in grow mode and ingredient chips. Ice has a bottom-only field of its own color and **three translucent faceted cubes** with 1 px cool rim and white lit faces, fitting the narrower stemmed bowls. The core swatch, cube geometry and position jointly separate ice from vodka and tonic. Garnishes use CP-20, outside the 20-core palette.

**Accepted:** Gin & Tonic has a blue-green layer, a powder blue layer and a bottom facet band. Vodka/ice and rum/whiskey pass their measured comparisons. **Refused:** substituting literal identical tonic and ice colors, replacing a matched painted core with a gradient, painting cubes in an empty ice chamber, or drawing an ingredient-colored ghost in empty space.

### CP-20 Rim, overflow and shaker cap [C-MENU, MENU-ART, QA-CUP]

All positions depend on CP-04a's y 28 mouth and y 28–88 legend.

| Element | Placement and behavior |
|---|---|
| Glass rim | Paint up to 3 actual garnish portions, atlas icons 9×9 with tops at y 19 and x 8, 19, 30. Keep the bottom pixel at the mouth. Standard's `garnish` remains its existing leaf mark, redrawn as a soft-vinyl sprig. At x 42–65, y 18–28, use the Menu's muted cream capsule and ink `+N` for remaining portions. |
| Body overflow | `Rect2(67,18,25,10)` under the header, above the legend. Use a cream chip edged in coral and a measured coral `+N`. The count is portions beyond the body's capacity, independent of the muted rim count. Use the V3-B alternate placement for that option only. |
| Shaker with V3-A | Resin cap `Rect2(9,18,20,10)`, 2 px corner radius and steel collar. Actual garnish marks 9×9 at (31,19) and (41,19), at most two. Rim remainder fits in x 50–66, y 18–28. Body overflow stays at (67,18). |
| Shaker with V3-B | Wider cap `Rect2(14,18,30,10)`; garnish marks in the raised tray at (46,19), (56,19), (66,19), at most three; rim remainder x 77–92, y 18–28. Body overflow moves to `Rect2(26,28,25,10)` over the full top segment; draw the chip inside the taper. |

The rim uses the existing CP-07 rim classification and portion grouping. Keep the Standard leaf, the Pilot garnish sprites and the existing split-mint grouping semantics. Both V3 choices keep garnish portions out of the shaker body diagram and preserve the same engine ownership and recipe behavior. Keep each painted mark and label within its assigned area, fitting count text to width without abbreviating the quantity for reachable stock counts.

**Accepted:** five glass rim portions produce three marks and a separate muted `+2`. Eight shaker body portions produce six filled segments and a coral `+2`. With V3-A and five rim portions, the same shaker also shows two marks and a muted `+3`. **Refused:** a garnish touching the cap, counting garnish as a liquid portion, hiding a body overflow because a rim count is present, or moving the glass's overflow into the legend rows.

### 7.5 Selected options and alternatives

| Choice | Recommended | Alternative and trade-off |
|---|---|---|
| V2 — pigment vs. art fidelity | **A. Menu-derived, ΔE-checked cores** above, with a light glass gleam. The previous V2-A's independent cobalt gin, lavender tonic and pink sugar detached the bands from the Menu's mint glass, blue can and cream pantry props. The new palette keeps the Menu families and uses modest hue/lightness moves where separation requires it. | **B. Same checked cores, with a literal atlas-flavored side edge.** Keep each checked core as ≥60% of the width and the matching legend chip. Reserve at most 20% of the width for a glaze tinted from that ingredient's atlas/stock-art body color. This favors the exact stock-art look, at the cost of a busier 6-layer stack. An exact literal body palette in the center is incompatible with CP-19 (the old tonic and ice are both `#e8f4f8`); literal artwork is an accent under B. |
| V3 — shaker cap and rim | **A. Short cap, two marks alongside, overflow above the legend.** Three adjacent regions remain readable without obscuring liquid. The trade-off is a shorter cap and at most two individual shaker rim marks. | **B. Full cap with a three-mark side tray.** The silhouette more closely matches the atlas shaker and the tray shows one more mark. Body overflow overlays the upper liquid band; top-band fill must remain visible. Both options preserve portion counts. |

The mock shows **V2-A + V3-A** at actual screen size. Its labels illustrate the rules and are not captured gameplay.

### 7.5a CP-11 and CP-12 — exact naming and per-mode reads [C-MENU-DECISION, DDS-5, LD-13]

> **v2.4 [C-1216-CUPd, C-1216-CUPe]:** the footer is the bare name and the fit order is 10 px, 9 px, then ellipsis (CP-11b). The vessel before the exact fact is the CP-04b rectangle; after it, the CP-04a confirmed shape (CP-21). The naming condition in this section is unchanged.

Use a read-only **exact Menu recipe ID** from `game.gd` for the held drink's name and vessel shape. ~~Use a neutral tumbler until this ID is known.~~ (v2.4: the CP-04b rectangle; see CP-21.) CP-12 allows Standard and recommend to read the public order drink for segmenting only. The guess panel and exact ID calculation read no order data. No target, verdict or customer/Agent history reaches the panel.

The engine derives the optional ID from the current glass and catalog. Require complete exact integer counts in the **full** recipe, including finish portions, with no extra portions. Respect preparation requirements already used in that mode, including shake/pour state where applicable. Pilot recommend's successful shaker transfer is authoritative preparation evidence; if it does not currently persist that fact on the glass, expose it as item-local display evidence at the existing successful transfer. A present `item.recipe` alone is insufficient: Standard and recommend assign it before finishing, and guess `identify()` can name a base with missing or extra garnish. Use a separate display fact to leave delivery, garnish-error tips, stock, unlocks, order IDs, existing recipe writes and agent/model inputs as they are. Empty, dirty, courtesy and unpoured shaker items have no recipe footer.

~~Fit the confirmed name in 86 px using Harbor's bold 10 px face. Drop `= ` first, then fit down to 9 px if necessary. Only use an ellipsis if the bare name still exceeds 86 px at 9.~~ (v2.4: replaced by CP-11b. There is no prefix to drop.) Use the same footer treatment for a complete glass held after a rejection. No visual match marker is attached to its name.

Keep CP-08's v2 capacity switch. Standard and Pilot recommend fit the public order. Guess fits the recipe already identified on the item and grows while that field is empty. A shaker always grows. In Standard require the legacy bench prep steps to have completed for the exact name, even if the selected components are already measured. Grow capacity is catalog-derived. The exact fact is separate from the v2 capacity switch.

**Accepted:** a finished Daiquiri shows its name and coupe on either of two different guest orders, and still shows them after a hand-back. An exact Standard Gin & Tonic gains its name after preparation and the leaf. **Refused:** a name for a missing portion, wrong/extra garnish or an unpoured shaken recipe. Changing only an order must not affect name or shape in any mode, or capacity in guess mode. A public order can affect capacity in Standard/recommend.

### 7.6 QA regressions and rejected cases

Retain the existing CP-18 geometry/paint, Table 1 paired pixel, tutorial/overtime, rim and forbidden-read coverage. Use fresh-context QA to author the deferred items and an independent reviewer who does not repair the review target. Use separate cases for each approved alternative if both remain supported.

| Item | Accepted regression | Rejected comparison |
|---|---|---|
| **3 — CP-04a / CP-08 layout and grouping** | Same panel rects and y 75–85 ice. Fitted two-portion body gives two 23.5 px segments. A test recipe with 8 body portions makes guess/shaker capacity 8 with 5.875 px bands. Repeated portions still share one legend row. Test eight compact rows and the visible notice for a beyond-fit fixture. | A hardcoded 6 survives the data change, repeated portions get duplicate rows, a beyond-fit cup silently clips, or paint spills into another region. |
| **4 — CP-11 and CP-12 name** | Measure all 8 Pilot and 3 Standard names in the actual bold renderer. Validate a finished Standard drink, a Pilot built and shaken drink, a handed-back glass, and a valid recipe different from the guest target. Vary/omit orders in guess and verify that public order reads affect segmenting only in Standard/recommend. **v2.4: every expected label is the bare name (item 8).** | Remove a portion including a garnish, add wrong/extra garnish, stage unfinished preparation, or leave a legacy recipe ID on an incomplete glass. The name disappears. Reject a guess-panel order read or order-derived name or shape in any mode. |
| **5 — CP-20 shaker, overflow and rim** | Eight body portions plus five rim portions. Count six body fills, coral `+2`, and the selected V3 option's rim marks/remainder. Check painted fills and edges against the profile and cap. Verify the Standard leaf and five-portions glass example independently. | Draw through taper, paint a mark over cap, count garnish as body, place a chip at the old v2 position or show one shared count for both overflows. |
| **6 — CP-19 pigment and finish** | Test all 190 ΔE pair distances and 20 well distances against the actual core values. Use painted samples for the core of adjacent layers and the legend chips. Check ice facets only in the bottom band and a non-ingredient finished glass surface in empty space. | Restore either old failed pair, tint the painted cores enough to lose separation, paint an unearned garnish/cube, or give an empty slot a pigment or icon. |
| **7 — CP-04b rectangle geometry (v2.4)** | For an order glass with no exact fact (iced, empty), the view profile is the rectangle. Painted outline ink on every row y 28–85 lies in x 10–52 (panel-local). Its left and right edges sit at the same x on every row, within 0.5 px antialiasing. Fill, divider, glint and ice pixels lie in x 11–51. Nothing from the vessel is painted at y 86–88. Body y 28–75 and ice y 75–85 are unchanged, so a fitted two-portion body still gives two 23.5 px segments. Run in Standard, Pilot recommend and Pilot guess. Repeat the geometry for a spare and a filled courtesy glass, with no ice band and the fill in y 28–75 (R2-A). | Any row where an edge moves inward (taper), any stem or foot pixel at y 86–88, fill outside x 11–51, outline ink at x ≤ 9 or x ≥ 53, or the v2.3 rocks extents (7–55 at y 28, 12–50 at y 85) on a glass without an exact fact. An ice band on a courtesy glass. |
| **8 — CP-11b bare name (v2.4)** | For every glass whose exact fact names a recipe, the view label equals `MENU[id].name` byte for byte. Test all 8 Pilot and 3 Standard names. The painted size is 10 px when max(advance, ink) at 10 px is ≤ 86 px, otherwise 9 px when it fits at 9 px, otherwise an ellipsis at 9 px. Report each name's measured width at 10 and 9 px. "Whiskey Highball" is the known case: 86.47 px ink at 10 px per the Tech note, so it drops to 9 px. A handed-back exact glass shows the same bare name. | Any footer that starts with "=" or contains "= " (for example "= Negroni" or "=Negroni"). The v2.3 path that measures "= Name" before the bare name. A name drawn at 10 px whose ink crosses x 5–91. An ellipsis on a name that fits at 9 px. A footer on a glass without an exact fact. |
| **9 — CP-21 vessel by state (v2.4)** | Run each case in the CP-21 table, in its accepted and rejected forms. Distinguishing case: in Pilot guess, an iced glass with gin only (one portion short of a Gin & Tonic) draws the rectangle with no footer. Adding tonic changes the footer to "Gin & Tonic" and the vessel to the balloon. Order invariance: two engine states that differ only in the order's drink give the same profile and label in every mode. In guess mode they also give the same capacity. The shaker keeps its profile and cap (R3-A). | A glass without an exact fact drawn as balloon, coupe, martini, highball or rocks. An exact glass that stays the rectangle. A profile or label that changes when only the guest's order changes. A courtesy glass drawn as highball. A shaker drawn as the rectangle. |

**Existing assertions that v2.4 changes** (in `godot/tests/held_cup_ui.gd`, working tree, December 16, 2026; read only, for whoever updates them):
- The expected labels become bare names: "= Gin & Tonic" (lines 126, 171, 384), "= Daiquiri" (355, 381) and "= Negroni" (367, 374).
- `profile=="rocks"` for an incomplete Negroni (362) becomes the rectangle.
- `profile=="coupe"` (356) and `profile=="balloon"` (384) are exact glasses and **stay valid** under R1-B.
- The courtesy glass's expected profile, if any test asserts it, changes from highball to the rectangle (R2-A).
- `godot/README.md` line 105 still describes the "= Drink" footer.

After implementation regenerate Standard and Pilot capture fixtures. Capture a Standard glass and a partially finished Standard glass. Capture a Pilot glass, shaker, overflow and handed-back glass. Shaker overflow and handed-back states require Pilot guess under the existing rules; use actual engine-legal staging. Show both player positions in at least one shot and retain the Table 1 paired frames. Run `pwsh -File tools/test-godot.ps1`, reporting exact exit status, suite counts and skipped checks. Captures are evidence for the creator's visual decision. They do not establish physical-device, human or live-model acceptance.

**v2.4 captures:**
- Regenerate `cup-profiles-sheet.png`, adding an incomplete glass (the rectangle) and a courtesy glass beside the confirmed shapes. The creator can then see the rectangle-to-shape change.
- Add an incomplete handed-back glass.

### 7.7 Approval and handoff

**[C-MENU-DECISION], December 16, 2026:** the creator approved V2-A, V3-A, exact full-recipe naming from a display-only engine fact, and confirmed-recipe vessel shapes. The creator retained v2 segmenting and CP-12 read permissions, and required catalog-derived capacity, segment height and distinct-ingredient legend size. Live ingredient ratios are outside this revision.

Tech implements the approved scope. QA authors the deferred tests, and a separate fresh-context QA reviewer inspects the implementation and tests without editing them. Validate that repeated display reads leave gameplay state, delivery results, ledger, and existing customer/Agent inputs unchanged.

**[C-1216-CUPd], December 16, 2026:** in the development chat, the creator decided two things:
1. Glass types are not told apart "until it is done", and one rectangle the same width at the top and the bottom represents the glass.
2. A glass that perfectly matches a recipe shows the name directly, with no "=" prefix.

**[C-1216-CUPe], December 16, 2026:** the creator confirmed the reading of item 1: "The reading is right; show me when Design is done" (translated from Chinese). That reading is a rectangle until the exact fact names the recipe, then the v2.3 confirmed shapes, with the shapes left open. This selects **R1-B**. The creator then answered "Follow the recommendations for both" (translated from Chinese) to the R2 and R3 question, selecting **R2-A** (rectangle courtesy glass, no ice band) and **R3-A** (shaker unchanged). Design's draft had recommended R1-A, but the creator's reading came first and governs. **v2.4 (CP-04b, CP-11b, CP-21 in section 7.8) is approved with R1-B, R2-A and R3-A.** The approval covers the spec. It is not acceptance of an implementation.

Next steps: Tech implements v2.4. QA authors or updates the 7.6 items 7–9 and the affected assertions. A separate fresh-context reviewer inspects them without editing. The creator judges the regenerated captures ("show me when Design is done" asks to see Design's result; the visual acceptance of the build is a separate creator decision).

### 7.8 Rectangle and bare-name revision (v2.4)

Sources: [C-1216-CUPd] and [C-1216-CUPe] for every rule in this section. [PROFILE-SHEET] and [CODE] provide the facts. No playtest has observed this panel. Approved with R1-B, R2-A and R3-A.

**Knowledge boundary (unchanged).** The hidden target drink stays engine-owned. The panel still reads only three things: the held item, the mode catalog and, in Standard and recommend only, the public order drink for segment count (CP-12). The vessel and the name depend only on the item's kind and the engine's exact fact (`held_cup_exact_recipe`). They never depend on the order. The shape changes at the same moment the name appears, so it reveals nothing the footer does not.

**Customer-model request size: unchanged.** This revision adds no request field, profile text, history entry or instruction to anything sent to the customer model. The input bound in `godot/scripts/customer_provider.gd` (UTF-8 bytes of all messages plus 128, at most 2,400) and the configuration limits are unaffected, so no request needs sizing here.

#### CP-04b The rectangle vessel [C-1216-CUPd item 1, C-1216-CUPe]

The rectangle is used for every order glass without the exact fact and for the courtesy glass (R2-A). All coordinates are panel-local. Outer extents follow CP-04a's convention, with the 1 px perimeter on the extents.

| Part | Placement | Treatment |
|---|---|---|
| Outline | Closed rectangle with outer x 10–52 and y 28–85 (42 × 57 px) for an order glass. A courtesy glass uses y 28–75, because it has no ice band. The left and right edges are straight and vertical: every row has the same x extents. Square corners, with no rounding beyond antialiasing. | 1 px glass edge `#668789` (`CUP_GLASS_EDGE`), or coral `#ae433d` for a handed-back glass. Same depth treatment as CP-04a. |
| Interior | x 11–51 (at least 1 px inside the outline), y 29 to 1 px above the bottom edge. | Fills, dividers, meniscus, glints and ice stay in the interior. |
| Body | y 28–75 (47 px), unchanged. | Segments per CP-07, CP-08 and CP-19. Every band spans the full interior width. A filled courtesy glass fills the body with plain water `#428cbe` (CP-06). |
| Ice band | y 75–85 (10 px), unchanged, for order glasses only. | Ice colour across the full interior width, with a 1 px glass-edge line at y 75. Three faceted cubes, evenly spaced across the interior (x 11.5–50.5 gives cubes 7 px wide, as `cup_ice_facets()` computes now). An empty, outlined band at `prepStep 2`. |
| Lip | The mouth is the outline's top edge at y 28, with a cream `#fffbed` glint 1 px below it (y 29, x 12–50). | There is no rounded or flared mouth and no muted blue lower lip. |
| Side reflections | Two broken vertical glints at x 12 (warm) and x 50 (cool), in the existing 8 px runs between y 33 and the bottom edge. | The same colours and alpha as CP-04a's reflections. They are only vertical because the sides are vertical. |
| Base | A warm `#e6b275` line 1.5 px above the bottom edge (y 83.5 for an order glass), x 12–50, as now. | No stem and no foot. The vessel paints nothing at y 86–88, where the well shows. |

Why these values:
- **y bands kept.** Body y 28–75 and ice y 75–85 keep the segment heights (23.5 px for a fitted two-portion body, 5.875 px for an eight-portion fixture). They also keep the legend row targets, the rim marks resting on the y 28 mouth and the footer at y 89. The existing 7.6 item 3 numbers therefore stay valid.
- **x 10–52, not the full x 6–56.** The well `Rect2(4,18,54,70)` has 12 px corners. At y 85 its bottom corner arcs (centres (16,76) and (46,76)) put the well's inner edges at x ≈ 8.06 and ≈ 53.94. A rectangle reaching x 6 or 56 at y 85 would cross the well corner. At x 10–52 the bottom corners clear the arc by about 1.9 px on each side. At y 28 the well edges are at x ≈ 4.2 and ≈ 57.8, so the top is clear too. The right edge is 62 − 10 = 52, matching the mirror about x 31 that `vessel_edges()` uses. The legend lane starts at x 59, 7 px clear.
- **Alternative extents rejected.** x 9–53 (44 px) leaves under 1 px between the bottom corners and the well arc, so antialiasing could touch the well edge.
- **Paint bounds.** Everything lies inside the well and the panel rect, so CP-18 holds unchanged.

An implementation hint, not a rule: a `rect` entry with left x 10 at every CP-04a depth gives these extents through the existing `vessel_edges()` and `vessel_band()`.

**Accepted:** an iced empty order glass in Pilot guess has outline ink only in x 10–52, the same left and right x on rows y 28, 50 and 85, three cubes in y 75–85, and no vessel pixel at y 86–88. **Refused:** the v2.3 rocks taper (12–50 at y 85) on that glass; a 2 px foot under it; a gin band whose fill reaches x 10.

#### CP-11b Bare drink name in the footer [C-1216-CUPd item 2]

- **When:** unchanged from 7.5a. The engine's exact fact names a recipe: complete exact counts of the full recipe with no extras, the mode's preparation complete, any recipe in the mode's Menu, whatever the guest ordered.
- **Text:** exactly `MENU[id].name`. No prefix ("=", "= ", "→"), no suffix, no quotes, no ✓ and no colour by correctness.
- **Fit**, in the 86 px lane x 5–91 of the footer `Rect2(3,89,90,12)`, using Harbor bold. Width means max(advance width, painted ink width), as Tech's `cup_text_width()` now measures it:
  1. if the width at 10 px is ≤ 86, draw at 10 px;
  2. otherwise, if the width at 9 px is ≤ 86, draw at 9 px;
  3. otherwise, draw at 9 px, truncated to the longest leading part plus "…" whose width is ≤ 86.
- Centred on x 48, with the baseline at y 98, as now.
- The same rule applies to a handed-back glass.
- There is no footer without the exact fact: no footer on the shaker, the courtesy glass, an empty or dirty glass, or an incomplete glass.

**Accepted:** an exact Negroni → "Negroni" at 10 px. An exact Whiskey Highball → "Whiskey Highball" at 9 px, because Tech measured 86.47 px of ink at 10 px. A handed-back exact Daiquiri → "Daiquiri". **Refused:** "= Negroni"; "=Negroni"; a fit that tries "= Whiskey Highball" first; "Whiskey High…" when the full name fits at 9 px; any footer on the same Negroni contents without the orange.

#### CP-21 Which vessel each held item uses [C-1216-CUPd item 1, C-1216-CUPe, CP-02, CP-08, CP-13]

"Confirmed vessel" means the CP-04a profile for the exact recipe (R1-B), taken from the CP-04a table: balloon, coupe, martini, highball or rocks.

| Case | Vessel | Segments and footer | Accepted example | Rejected example |
|---|---|---|---|---|
| Empty glass, `prepStep 2` | Rectangle; empty, outlined ice band | Standard and recommend: fit to the public order (dividers per CP-19). Guess: grow, no dividers. No footer. | Standard, Gin & Tonic order, fresh glass → rectangle, empty ice band, two empty fit segments. | Rocks tumbler; filled cubes in an empty ice band. |
| Empty iced glass, `prepStep ≥ 3`, no body portions | Rectangle; filled ice band with three cubes | As above. No footer. | Guess, target Mojito, iced empty glass → rectangle, grow capacity C, no dividers, no footer. | A Mojito highball, or 6 fitted slots taken from the target. |
| Partial glass, Standard (measured at step 3, bench or garnish not done) | Rectangle | Fit to the public order: full after the one measuring press. No footer until step 6 and the leaf. | Gin & Tonic order at step 5 → rectangle, 2 of 2 full, no leaf, no footer. At step 6 with the leaf → "Gin & Tonic", with the balloon. | Balloon or name at step 5 because the order or `item.recipe` says gin. |
| Partial glass, Pilot recommend | Rectangle | Fit to the public order (v2 unchanged). No footer. | Gin & Tonic order, iced glass with gin only → rectangle, 2 segments with 1 filled, no footer. | Balloon because the public order is Gin & Tonic. The public order may set capacity, never shape. |
| Partial or non-recipe glass, Pilot guess | Rectangle | Grow until `item.recipe` is set, then fit (H7-C). No footer without the exact fact. | Gin only → rectangle, 1 of C filled. A Negroni base without the orange → rectangle, 3 fitted segments (legacy `item.recipe`), no footer. | Rocks for the orange-less Negroni; any shape that changes when only the target changes. |
| Overflow glass (body portions > capacity) | Rectangle, unless the exact fact names a recipe | All segments full, coral `+N` (CP-20). | Guess, 8 body portions → rectangle, 6 full, coral "+2". | Overflow hidden or drawn outside x 11–51. |
| Exact glass | Confirmed vessel | v2 segmenting; bare-name footer (CP-11b). | Guess, gin and tonic → "Gin & Tonic" in the balloon. Exact Negroni → "Negroni" in the rocks tumbler. | "= Gin & Tonic"; the exact glass left as the rectangle; a shape or name that changes when only the order changes. |
| Incomplete handed-back glass | Rectangle with a coral outline | Contents kept. Flag " back" (UI-03). No footer. | Guess, gin-only glass handed back → coral rectangle, 1 of C filled, "P1 back", no footer. | A grey outline; rocks; a name; a suggested guest. |
| Complete handed-back glass | Confirmed vessel with a coral outline | Contents kept; bare-name footer. | Exact Daiquiri handed back → coral coupe, "Daiquiri" (the mock's handed-back Negroni in a coral rocks glass is the same case). | "= Daiquiri"; the rectangle; name dropped because the glass was refused. |
| Courtesy glass, spare or filled water | **R2-A (decided):** rectangle, no ice band | No segments, no footer. A filled glass fills the body with plain water `#428cbe`. | "Water" header, rectangle x 10–52, y 28–75, filled in plain water, no ice band. "Spare glass" → the same rectangle, empty. | Highball; an ice band or a footer on a courtesy glass. |
| Shaker | **R3-A (decided):** shaker profile and V3-A cap, unchanged | Grow; no footer. | "Shaker 3/8" → tapered steel body, cap at `Rect2(9,18,20,10)`. | The shaker drawn as the rectangle; a footer on the shaker. |

#### Choices (decided [C-1216-CUPe], December 16, 2026)

| # | Choice | Decided | Not selected, kept for the record |
|---|---|---|---|
| R1 | What "until it is done" means in item 1 | **B. Until the drink is made:** the rectangle until the exact fact, then the CP-04a confirmed shapes. The creator confirmed this reading ("The reading is right", translated from Chinese). It keeps a second "made" cue, because the shape changes when the name appears. Known cost: the three look-alike shapes with hidden stems stay on exact glasses ([PROFILE-SHEET]). Their redesign is open (section 6). | A. Until the glass art is done: the rectangle in every state. Design's draft recommended it without knowing the creator had already confirmed B. Not selected. |
| R2 | Courtesy water glass | **A. Rectangle, no ice band.** Cost accepted: a spare glass and a fresh order glass differ only by the header ("Spare glass") and the order glass's ice band. | B. Keep the highball. Not selected. |
| R3 | Shaker | **A. Unchanged** (shaker profile and V3-A cap). Cost accepted: one non-rectangular vessel remains, marked by its cap and header. | B. Rectangle with the V3-A cap. Not selected. |
