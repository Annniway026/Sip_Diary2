# Spec: Ingredients on tables (T21, v6)

Status: **v6, accepted as implemented.** The student accepted v5 on December 15, 2026 ("Use them as is; hand it to Tech."), including all choices in section 2c and the wider Tech write scope. After the independent QA re-review of v6 (no blocking findings), the student kept the implementation as it is ("Keep things as they are."). Not committed yet.

History:
- v1: Design's draft.
- v2: the student accepted Option A, moved the room tables down and added a chair.
- v3: two chairs per table, one on each side.
- Tech implemented v3, and the uncommitted working tree holds that implementation.
- v4: the back-bar counter becomes a 4×4 liquor cabinet with an E-open / direction-choose / R-add grid and a side-margin panel, and every ingredient is unlocked from Day 1.
- v5: the cabinet becomes a **6×2 grid in place**. There is no panel; the selection box sits on each bottle in the cabinet itself. **Section 2c overrides any earlier rule it names.**
- v6: the student's decisions on QA's review findings 5, 6 and 8 (section 2d: L-21, L-22, and the scope of L-11/L-12).

Sources:
- **[C-1215]** Creator decision, December 15, 2026 ([T21 task](../agent-team/tasks/T21-ingredients-on-tables.md), [handoff](../agent-team/handoffs/2026-12-15-student-to-design-2.md)): ingredients look as if they are on the floor and should be organised onto tables.
- **[T18]** Current shelf rules: `godot/README.md` (Add/R, "Ingredient shelves"), `godot/scripts/geometry.gd` (`use_shelves()`, `shelf_at()`, `nearby()`, `can_stand()`), and `godot/scripts/main.gd` (`draw_shelves()`, `draw_shelf_labels()`). Only read for this spec.
- **[CAT]** Recipes in `godot/data/drinks/menu.json`. Spot order in L-02 follows from these recipes.
- **[C-1215b]** Student decision, December 15, 2026, given in the development chat. Student's words (translated from Chinese): "I accept Option A. Additionally, please shift the separate table (the one at the top) slightly downward—it is currently too close to the top edge, which would obstruct the menu bar and notification bar. Also, please place a chair next to that table." Design reading: accept Option A. Also move the separate tables at the top down a little, because they sit too close to the top edge and the guests there cover the top hint/order bar. Also put chairs beside the tables.
- **[C-1215c]** Second student revision, December 15, 2026, given in the development chat. Student's words (translated from Chinese): "Change it so that each table gets one chair on its left side and one on its right side." This replaces v2's single chair behind the table.
- **[C-1215d]** Third student revision, December 15, 2026, given in the development chat after the student saw v3. Student's words (translated from Chinese): "Change the counter that holds the liquor into a liquor-cabinet style, and make it fully unlocked from Day 1. Make the prep table fully unlocked from Day 1 too. Turn the liquor cabinet into an n×n grid: when the player is near it, they press E to interact, then use up/down/left/right to choose the ingredient to add, and press R to add it."
- **[C-1215e]** Fourth student revision, December 15, 2026, given in the development chat after v4. Student's words (translated from Chinese): "Please change the liquor cabinet to a 6×2 layout and keep its position unchanged. For the interaction, only change the selection box from the whole cabinet to a selection box on each small item; do not add any extra expanded/pop-out option." Design reading: E-open, direction-choose and R-add from [C-1215d] stay; the v4 side-margin panel (old L-17) and the whole-cabinet outline (old L-20) are removed.
- **[C-1215f]** Student decisions on QA's v5 review, December 15, 2026, given in the development chat. Student's words (translated from Chinese): "1. It's fine for players to cover the bottom-row bottles, as long as the name shown with the moving selection box is never covered. 2. When standing next to the liquor cabinet before pressing E to open it, do not show 'R to add ingredients'. 3. The room-table changes apply to all modes."
- **[QA-v5]** The independent QA review of v5 (December 15, 2026, reported to the parent session): no blocking findings, 5 minor and 4 notes.
- **[POS]** Existing precedent for a panel that freezes its owner's movement: `pos_owner` in `godot/scripts/game.gd`, where a player does not move while their POS panel is open. Only read for this spec.
- **[CAP]** `godot/test-output/t18/cap-day7-ingredients.png` and `cap-day7-zoom.png` (existing Day 7 captures). These are files I examined. They are not playtest observations.

All coordinates are in the **1240×900 rule space**. Rendering draws at half scale. Sketch: [ingredient-layout-mock.svg](ingredient-layout-mock.svg) (Option A, with the L-11 tables and L-12 chairs).

## 0. What is wrong today (from [CAP] and [T18])

- **Back bar (12 bottles):** the hit rects `Rect2(52+30i, 544, 30, 30)` sit at the lower edge of the left counter (`return`, `Rect2(40,470,376,104)`). The counter top is the cream band at about y 470–532. Bottles are drawn over the olive front face, and their feet hang below the counter onto the floor.
- **Front shelf (12 fruit/pantry items):** these are 12 separate colliders at `Rect2(264+28j, 804, 28, 56)`. They are drawn as dark planks on the floor band between Ice and Sink, with no table top. This is the main cause of the "on the floor" look.

## 1. Options for the student

| | Option | What changes | Cost / risk |
|---|---|---|---|
| **A (recommended)** | **Same two places, real tables, recipe-grouped order** | Bottles move up onto the cream top of the existing back-bar counter. The front shelf becomes one **Prep table** fixture with a top surface. The spot order in both rows is regrouped so that each drink's ingredients sit next to each other. | Small. Stand points keep the same lines (back y 596; front moves 6 px, 782 → 776). The walking graph barely changes. The visual change comes from drawing the tables. The new order costs players their memory of where things were. The game has not been released, so that is a small cost. |
| B | A without regrouping | Same tables, today's left-to-right order kept. | Smallest diff. Some walks stay long: Gin & Tonic uses spots 0 and 10 of the back bar, Mojito uses rum at spot 1 and soda at spot 11. |
| C | Move fruit/pantry to a new island next to the workbench | New table in the middle of the work area. | Large. It changes the glass → ice → workbench route, needs new Agent waypoints and risks blocking. I do not recommend it this late. |

The rules below specify **Option A**. If the student picks B, keep L-02 as today's order and leave the other rules unchanged.

## 2. Rules

Every rule lists its source, one accepted case and one refused case. "Stand point" means the `point` of a spot. "Picks" means `shelf_at(p)` returns that spot.

### L-01 Two tables, nothing on the floor [C-1215]
Pilot has exactly two ingredient furniture pieces:
- **Back-bar counter**: the existing `return` collider `Rect2(40,470,376,104)`. It holds 12 bottles on its top surface.
- **Prep table**: a new single collider fixture with id `prep`, `Rect2(264,796,320,64)`. It holds 12 fruit/garnish/pantry items on its top surface. It replaces the 12 per-spot front colliders.

There are still 24 spots, and every spot belongs to one of these two pieces.
- Accepted: `map.shelves.size()==24`; 12 spots have `shelf=="back"` and 12 have `shelf=="prep"`; `by_id("prep")` exists in Pilot.
- Refused: any spot whose icon rect lies outside its furniture's top surface (L-09), or any spot with `shelf=="front"` left over.

### L-02 Fixed order (Option A) [CAT]
Left to right:

| Index | Back-bar counter | Prep table |
|---|---|---|
| 0 | tonic | salt |
| 1 | gin | lime |
| 2 | campari | sugar |
| 3 | vermouth | mint |
| 4 | rum | lime_slice |
| 5 | soda | orange |
| 6 | tequila | cherry |
| 7 | triple_sec | sugar_cube |
| 8 | vodka | plain_water |
| 9 | coffee_liqueur | syrup |
| 10 | whiskey | espresso |
| 11 | bitters | coffee_beans |

Why this order: each drink's ingredients sit in neighbouring spots on each table.
- Gin & Tonic: back 0–1.
- Negroni: back 1–3, then orange at prep 5.
- Daiquiri: rum at back 4, then prep 1–2.
- Mojito: back 4–5, then prep 1–4.
- Margarita: back 6–7, then prep 0–1.
- Espresso Martini: back 8–9, then prep 9–11.
- Old Fashioned: back 10–11, then prep 5–8.
- Sparkling Water: soda at back 5.

Accepted: `by_id("ing-gin")` is back index 1 and `by_id("ing-coffee_beans")` is prep index 11.
Refused: a spot whose ingredient changes from one day to the next (see L-07).

### L-03 Coordinates [T18, C-1215]
- **Back spot i** (0–11): x = 52 + 30·i. Hit rect `Rect2(x, 498, 30, 76)`, from the top surface down to the counter's front edge. Icon rect `Rect2(x, 498, 30, 34)`. Stand point `(x+15, 596)`; this line is unchanged.
- **Prep spot j** (0–11): x = 268 + 26·j. Hit rect `Rect2(x, 796, 26, 64)`. Icon rect `Rect2(x, 800, 26, 32)`. Stand point `(x+13, 776)`.

Accepted: back 0 stands at (67,596); prep 11 stands at (567,776).
Refused: a back-bar hit-rect top at y 494 or above. That is within reach 42 of the room-side limit y 452, so a player on the room side could reach the bottles across the counter (see L-06). Using y 498 leaves a 4 px margin.

### L-04 Each stand point picks its own spot [T18]
At every stand point, `can_stand()` is true and the player picks that spot, not a neighbour.

Measured with the L-03 values:
- Back spots: distance to own rect 22.0, to a neighbour 26.6.
- Prep spots: distance to own rect 20.0, to a neighbour 23.9.

Accepted: at (307,776), `shelf_at` returns `ing-lime`.
Refused: at (307,776), `shelf_at` returns `ing-salt` or `ing-sugar`.

### L-05 Stations keep priority at their own stand points [T18]
`shelf_at()` keeps today's rule: if a station is closer than the nearest spot, it returns nothing.
- At the Glasses (230,655), Ice (230,775), Workbench (530,742), Sink (675,768) and Water (845,768) stand points, `shelf_at` returns `{}`. The nearest prep spot is 43.4 from the Ice stand point, outside reach 42.
- At the spot stand points, the spot wins. The margins are small and are the same as today:

  | Stand point | Distance to own spot | Distance to station |
  |---|---|---|
  | Back 1–4 | 22 | Glasses 24 |
  | Back 5 | 22 | Glasses 29.4 |
  | Prep 11 | 20 | Sink 40.8 |

Accepted: R at the Ice stand point adds ice.
Refused: R at the Ice stand point adds salt.

### L-06 Bottles are reached only from the work side [C-1215, T18]
A player on the room side of the back-bar counter can stand no lower than y 452. From there the hit rect at y 498 is 46 away, beyond reach 42, so no spot is picked.

The passage end at x ≈ 420–440, y ≥ 490 is inside the work area. Bitters (back 11) may be picked from there. That is allowed and is the same as today.

Accepted: at (397,596), `shelf_at` returns `ing-bitters`.
Refused: at (200,452) (room side), `shelf_at` returns `{}`, and R there changes no stock.

### L-07 Fixed places; locked items leave an empty place [T18]
- Spots never move between days or between Standard and Pilot reloads.
- A locked ingredient's spot is drawn as an empty place on the table top, such as a faint coaster or ring, so the table does not reflow.
- R at a locked spot is refused with the existing miss `ingredient_not_unlocked_yet`. Stock does not change. The name tag reads "Locked".

Accepted: Day 1 shows the gin, tonic and soda icons. The other 21 places are empty but visible, at the same coordinates as on Day 7.
Refused: on Day 1, R at `ing-mint` adds mint.

### L-08 Traffic for both players and the Agent [C-1215]
- Every one of the 24 stand points is reachable from both spawns, (280,610) and (900,610), on the path graph. Every one is reachable from the Ice stand point.
- There is a corridor between the workbench slots (bottom y 710) and the Prep table (top y 796). Standable y runs 728–778, a 50 px band.
- There is a gap between Ice (right edge x 200) and the Prep table (left edge x 264). Standable x runs 218–255 at y 780, so the Glasses → Ice → Prep route stays open.
- No new collider comes within 18 of an existing station or slot stand point.
- The Agent teammate reaches each spot with today's `act()` / `towards()` logic, and the seven-day Agent guess week still serves 21/21.

Accepted: a path exists from (280,610) to (567,776).
Refused: any stand point that `can_stand()` rejects, or one with no graph node within 2 cells.

### L-09 What "on a table" looks like [C-1215]
- Both pieces are drawn as furniture with a visible **cream top surface** and a **front face**, in the same family as the workbench and counter art.
- On the back-bar counter, the top is y 470–532 and the front face is y 532–574.
- On the Prep table, the top is about y 796–838 and the front face is y 838–860.
- Each icon is drawn entirely inside its piece's top surface, so no icon pixel falls on the floor band or on the front face.
- The outline of a player's current spot follows the hit rect.
- The name tag appears above the spot and never covers the icon of that spot.

Accepted: the Day 7 capture shows all 24 icons on cream table tops and no dark planks.
Refused: any icon drawn at y > 532 on the back bar or y > 838 on the Prep table. A floor-coloured strip under the items also fails.

### L-10 Standard keeps its own ingredient flow [T18, C-1215f]
Standard keeps its single Ingredients station and has no shelves, no Prep table and no cabinet.

The room tables and chairs (L-11, L-12) are **not** part of this rule. They apply to every mode [C-1215f item 3].

Accepted: `standard.map.by_id("materials")` exists, `standard.map.shelves` is empty and `standard.map.by_id("prep")` is empty.
Refused: a Prep table in Standard.

## 2b. Additions from the student's revision [C-1215b]

What I found, from the code only: the order bar (`main.gd` markers, `Rect2(16+i*w, 80, w-8, 26)`) covers screen y 80–106, which is world y ≤ 100. A table guest stands at `customer` y 136, which is screen y 124. The guest sprite reaches 23 px above that, and the "#NN" tag and patience bar reach about 32 px above it. So guests at tables are drawn into the order bar at screen y ≈ 92–106. The table itself (art drawn from world y 156) only just clears the bar.

### L-11 Room tables 64 px lower [C-1215b]
For Table 1–3, x = 200, 620, 1040 (ids `seat-3`, `seat-4`, `seat-5`, unchanged):
- Table rect `Rect2(x-80, 230, 160, 74)` (was y 166).
- Player stand point `(x, 336)` (was 272).
- Guest position and walking route: see L-12. The guest now sits on the left chair.
- Bar seats, their guests and routes are unchanged.
- **L-11 and L-12 apply to every mode**, Standard and Pilot alike [C-1215f item 3].

> **Revised December 16, 2026 by [SERVICE-LABELS-SPEC.md](SERVICE-LABELS-SPEC.md) [C-1216-UI]:** the "#NN" tag and the order bar are gone; each guest's patience pill sits above its head at screen y ≥ 80 (UI-04). The checks below are the v6 text; the test now checks the pill instead.

Accepted:
- The topmost pixel of a table guest, the "#NN" tag, is at screen y ≥ 112. For the L-12 guest point y 262, the tag top is screen y 155.
- `can_stand((x,336))` is true, and `nearby_seat((x,336))` returns that table.
- A path exists from both spawns to each table stand point.

Refused:
- Any table-guest pixel at screen y < 106, where it would overlap the order bar.
- A table stand point inside the work area (y ≥ 490).

### L-12 Two chairs per room table, one on each side [C-1215c]
- Each room table gets a **left chair** `Rect2(x-128, 243, 40, 48)` and a **right chair** `Rect2(x+88, 243, 40, 48)`. Each is 8 px from the table's end and centred on the table's height.
- Both chairs are colliders, so players cannot walk through them.
- **The guest sits on the left chair:** `customer = (x-108, 262)` (was `(x, 136)`).
- The right chair stays empty. Each table still seats one guest; seat ids, seat states and order rules do not change.
- Guest walking route: `[(1200,380), (1200,352), (x-108,352), (x-108,262)]`. The guest crosses the room on y 352, 48 below the tables, then walks straight up into the left chair. This replaces today's `rect.position.x - 36` column.
- Chairs are drawn before guests, so a seated guest sits in front of the chair.
- Chairs are furniture only. They have no stand point, no interaction and no seat state. Greeting, serving and cup collection still happen from the table stand point `(x, 336)` (L-11).

Accepted:
- Each of the three tables has exactly two chairs, one at each end.
- A seated table guest is at `(x-108, 262)` and is drawn over the left chair.
- `can_stand` is false inside each chair rect.
- All 24 ingredient stand points, the 5 station stand points, the 3 table stand points and both spawns stay reachable.
- No guest route crosses a table rect.

Refused:
- A chair that blocks a table stand point or a guest route.
- A chair drawn over the guest.
- A second guest seated on the right chair.
- E at a chair doing anything.

Design pre-check for 2b: I extended the same throwaway Python model with the L-11 tables and the L-12 chairs (six chairs). It ran 54 checks with 0 failures:
- Guest tag clears the bar (screen y 155).
- Table stand points can stand.
- Grid-path reachability from spawn (280,610) to all 3 table stand points, 24 ingredient stand points, 5 station stand points and the second spawn.
- Every chair lies inside the floor and blocks walking.
- No guest route crosses a table.

This did not run the game.

## 2c. v5: liquor cabinet and Day 1 unlock [C-1215d, C-1215e]

### What section 2c replaces

| Earlier rule | Section 2c |
|---|---|
| L-01: back-bar counter holds 12 walk-up bottle spots | The same collider `Rect2(40,470,376,104)` becomes the **liquor cabinet**, id `cabinet`. It has **no walk-up spots**, and bottles are chosen in its grid (L-14 to L-18). `map.shelves` now holds only the 12 prep spots. |
| L-03, L-04, L-05, L-06: back-spot parts | Removed with the back spots. The prep parts stay unchanged. The cabinet's own reach is L-13. |
| L-07: locked places and the `ingredient_not_unlocked_yet` refusal | Replaced by L-19: every ingredient is unlocked every day in Pilot. |
| L-09: back icons on the counter top | Replaced by L-20 (cabinet look) and L-17 (in-cabinet selection box). The prep-table look stays unchanged. |
| L-02 back order | Kept as the grid's reading order (L-14). |
| L-08, L-10, L-11, L-12 | Unchanged. |

### L-13 Opening the cabinet [C-1215d, POS]
- A player opens the cabinet by pressing E when all of these hold:
  - the player is in the work area (`work_area(p)`);
  - no seat is in reach (seats keep E priority, as today);
  - the cabinet is the nearest station within reach 42, using the same `nearby()` ranking as the other stations.
- The cabinet joins the Pilot station list for this reach test only. Its collider stays the existing `return` rect, so walking does not change.
- Opening records the event `cabinet_opened {playerId}`.
- Any held item can stay in hand while the cabinet is open.

At the cabinet's stand line (y 596), the cabinet is 22 away and Glasses 24 away, so the cabinet wins there. At the Glasses stand point (230,655) the cabinet is 81 away, so Glasses wins.

Recommended Agent stand point: `(228,596)`. There the cabinet is 22 away and Glasses 36.9 away.

Accepted:
- E at (228,596) opens the cabinet.
- E at the Glasses stand point still takes a glass.

Refused:
- E at the room side (200,452) opens nothing and records a miss.
- E within reach of a seat greets the guest and does not open the cabinet.

### L-14 6×2 grid inside the cabinet, fixed contents [C-1215e, CAT]
- The cabinet keeps its position and collider `Rect2(40,470,376,104)`.
- Inside it are 6 columns × 2 rows of compartments. Cell (row r, col c) is `Rect2(48+60c, 476+48r, 60, 46)`, so the cells span x 48–408 and y 476–570, inside a 6–8 px wood frame.
- The bottle icon for a cell is `Rect2(48+60c+15, 476+48r+6, 30, 34)`.
- Cells are read row by row in the L-02 back order. All 12 cells are full, so there are no empty cells.

| Row | Col 0 | Col 1 | Col 2 | Col 3 | Col 4 | Col 5 |
|---|---|---|---|---|---|---|
| 0 | tonic | gin | campari | vermouth | rum | soda |
| 1 | tequila | triple_sec | vodka | coffee_liqueur | whiskey | bitters |

Cell contents never change between days.

Accepted: cell (row 1, col 2) is vodka on Day 1 and on Day 7.
Refused: a cell index outside rows 0–1 or columns 0–5. The engine clamps it, and nothing is added from it.

### L-15 While the cabinet is open, a player's controls change [C-1215d, POS]
The engine stores which cabinet is open per player (`cabinetOpen`, `cabinetCell`). Neither the UI nor the Agent stores it.

| Input | Effect while open |
|---|---|
| Direction (P1 WASD, P2 arrows, pad stick or D-pad) | Moves the cursor one cell for each new press. The player does not walk. |
| R / Right Shift / pad X | Adds the selected bottle (L-16). The cabinet stays open. |
| E / Enter / pad A | Closes the cabinet and records `cabinet_closed`. |
| Q / Slash | Does nothing and records the miss `cabinet_open`. |

How the cursor moves:
- It stops at the edges and does not wrap.
- Holding a direction does not repeat. A stick counts as pressed past 0.5 and released below 0.3.
- A diagonal press moves along its larger axis.
- The cursor starts at (0,0). Each player's last cell is remembered for the rest of that day.

Both players may have the cabinet open at the same time. Each has their own cursor.

Accepted: with the cursor on (0,0), Right → (0,1), Down → (1,1), R adds triple_sec. From (0,5), Right stays at (0,5).
Refused:
- Holding Right for 2 s moves only one cell.
- Pressing Left at column 0 stays at column 0, and pressing Up at row 0 stays at row 0.
- The player's position does not change while the cabinet is open.

### L-16 R adds exactly what the old walk-up R did [T18]
R on a bottle cell goes through the same engine path as R at the old back-bar spot for that bottle. That covers glass versus shaker, stock (`out_of_stock_<id>`), order and recipe rules, and the waste and ledger records. The only change is where the ingredient id comes from: the cell instead of the spot.

Accepted:
- Holding an iced glass for a Gin & Tonic, R on gin adds gin and lowers stock by 1.

Refused:
- R with nothing in hand gives the existing miss and leaves stock unchanged.
- R on gin with gin stock at 0 gives `out_of_stock_gin`.

### L-17 The selection box sits on each bottle; no pop-out [C-1215e]
- There is **no panel, pop-out or expanded view**. Everything is drawn in the cabinet in the room.
- **While open:** the cell under that player's cursor is outlined in the player's colour (P1 mint, P2 rose). If both cursors are on the same cell, P2's outline is drawn 2 px inside P1's, so both stay visible.
- **Name tag:** a small tag with the selected bottle's name is drawn just above the cabinet's top edge (world y ≈ 452–468), centred on the selected column, in the player's colour. It never covers a bottle icon.
- **Before opening:** when a player is in reach to open the cabinet (L-13), only the cell that player's cursor would start on is outlined, faintly, with the tag "E open". The whole cabinet is never outlined.
- **Bottom hint line:** while open, each player's existing bottom hint line shows the selected bottle's name and stock and the controls ("WASD choose · R add · E close" for P1, "Arrows choose · Right Shift add · Enter close" for P2, or the pad equivalents). This replaces the "Stand at an ingredient" hint.

Accepted:
- With both cabinets open, two outlines are visible on cabinet cells.
- No new panel or rect is drawn outside the cabinet, except the two name tags.

Refused:
- Any pop-out or overlay panel.
- An outline around the whole cabinet.
- A name tag covering a bottle icon.

### L-18 The cabinet closes by itself only when service ends [POS]
- An open cabinet closes when the service phase ends (End Shift or day end) or the game resets.
- Pause freezes the cabinet but does not close it.
- Nothing else closes it.

Accepted: after End Shift, `cabinetOpen` is false for both players.
Refused: a player whose cabinet is open is still frozen in place on the next day's service.

### L-19 Every ingredient is unlocked from Day 1 [C-1215d]
- In Pilot, `unlocked_ingredients()` returns all 24 ingredients on every day.
- Drinks still unlock by day (`unlocked_drinks()` is unchanged), so tonight's menu and guests' target drinks are unchanged.
- All 12 cabinet bottles and all 12 prep items are drawn from Day 1. The empty-place coasters no longer appear in Pilot.
- Stock rules do not change: stock still comes only from planning. See "Design choices to confirm" item 2.

Accepted: on Day 1, R at the mint spot holding a glass is not refused as locked. If mint stock is 0 it gives `out_of_stock_mint`; otherwise it adds mint.
Refused: any `ingredient_not_unlocked_yet` miss in Pilot.

### L-20 What the cabinet looks like [C-1215d, C-1215e]
- The cabinet is drawn in the same rect as a **liquor cabinet**, not a counter: a dark wood frame, a top edge, and 6×2 compartments (L-14).
- Each compartment shows its real bottle icon from `ingredient_art.gd`, so the cells are the things the player selects, not decoration.
- No bottle icon is drawn on the floor or outside its cell.

Accepted: a Day 1 capture shows the 6×2 cabinet with all 12 bottles, and the 12 prep items on the prep table.
Refused: the old cream counter top with a row of walk-up bottles, or decorative bottles that do not match the 12 cells.

### The Agent teammate uses the same controls [AGENTS.md: engine owns state]
To use a bottle, the Agent:
1. walks to the cabinet stand point;
2. presses E;
3. sends direction presses until `cabinetCell` is the target cell;
4. presses R;
5. presses E to close.

These are the same input edges a human sends. The engine checks every step. The Agent never sets `cabinetCell` itself.

Accepted: the seven-day Agent guess week still serves 21/21.
Refused: an Agent-added bottle that appears without a recorded `cabinet_opened` for that player.

### Design choices to confirm (the student decides)
1. ~~4×4~~. Decided by the student: 6×2 [C-1215e].
2. **"Unlocked" means visible and usable, not free stock.** Planning still buys only what tonight's menu needs (`planning_ingredients()`), so an off-menu bottle usually shows stock 0. The alternative is to let planning buy every ingredient from Day 1. That changes the economy and needs its own rule.
3. **The prep table keeps walk-up R.** Only the cabinet uses the grid.
4. **The cursor remembers each player's last cell for the day** rather than resetting on every open.
5. ~~Side-margin panels~~. Decided by the student: no pop-out; the selection box sits on each bottle [C-1215e].
6. **E still opens and closes the cabinet, and movement is frozen while open.** This is my reading of [C-1215e], which keeps [C-1215d]'s E / directions / R. The alternative is no E at all: the cursor follows the player's column and only Up/Down choose the row. That would let players walk while choosing, but it changes [C-1215d].

### Scope note for Tech
L-13 to L-19 need engine and Agent changes in `godot/scripts/game.gd` (cabinet state, input redirection, unlock) and `godot/scripts/agent.gd` (cabinet use). Neither file is in T21's original write scope. The student's request implies they are needed, and the student must confirm the larger scope. `input_router.gd` should not need changes, because direction input already reaches the engine as `move`.

Design pre-check: the distances in L-13 come from the same throwaway Python model. The L-14 cells were checked to lie inside the cabinet rect. Nothing else in 2c was run.

## 2d. v6: decisions on QA's v5 review [C-1215f, QA-v5]

### L-21 The selection name tag is never covered; covered bottles are allowed [C-1215f item 1]
- Players, their P1/P2 markers and guests **may** be drawn over cabinet bottle icons. This replaces any wish to keep bottom-row icons visible.
- The selection name tag is never covered by anything in the room:
  - the tag above the cabinet that names the selected cell while a cabinet is open (L-17);
  - the faint "E open" tag before opening.
- "Anything in the room" means players, player markers, guests, guest tags, held cups or shakers, floating feedback text and the other player's tag. Each tag is drawn after all of these.
- If both players' tags would overlap, P2's tag moves up by its own height, so neither covers the other.
- Only pause, POS and other full-screen overlays may cover a tag.

Accepted:
- With P1's cabinet open on (1,1) and P1 standing under column 1, the "Triple sec" tag is fully visible.
- With both cabinets open on the same column, both tags are fully visible.

Refused:
- Any pixel of a selection tag hidden by a player sprite, marker or guest.
- Two selection tags drawn over each other.

### L-22 No "R add" hint until the cabinet is open [C-1215f item 2]
While a player is in cabinet reach (L-13) and their cabinet is **closed**, neither of that player's two hint lines may mention R / Right Shift / pad X or "add". In its place:
- line 1 stays "Liquor cabinet (E open)";
- line 2 reads "E open cabinet" for P1, or "Enter open cabinet (Pad A)" for P2.

Once the cabinet is open, L-17's open-state hint applies. The prep-table walk-up hint ("R add") stays unchanged, because R works at prep spots.

Accepted:
- At (228,596) with the cabinet closed, P1's line 2 is "E open cabinet".
- At the lime prep spot, the hint still offers R add.

Refused:
- "Stand at an ingredient / R add", or any R/add wording, shown while the player is in cabinet reach and the cabinet is closed.

### Test strengthening from [QA-v5] minor findings 1–4
These add tests only; they change no behaviour:
1. The L-18 pause check must use the real pause path (`toggle_pause()`, as Esc and Start do), not set `paused` directly.
2. The Agent check must also require that each Agent bottle add is preceded by `cabinet_cursor` events whose path ends on the added cell, and no writes outside the engine.
3. Add a prep-table check: E at a prep spot gives `press_R_to_add` and changes nothing (prep walk-up rules, design choice 3).
4. Make the seat-priority check distinguishing, for example by a unit check of `cabinet_reach()` on a synthetic overlap, so that removing the seat condition fails it.

## 3. Text that must follow the new names (for Tech)

These still say "front shelf". After acceptance they should say "prep table":
- The `godot/README.md` "Ingredient shelves" paragraph.
- The tutorial line in `main.gd` `draw_recipe_tutorial()` (currently "bottles on the back bar, fruit and pantry on the front shelf").

## 4. Checks for QA (from the rules)

1. 24 spots in two groups; `prep` fixture present (L-01).
2. The order table matches L-02 exactly.
3. For each spot: `can_stand(point)` is true and `shelf_at(point)` returns that spot (L-04).
4. `shelf_at` returns `{}` at the 5 station stand points (L-05).
5. Room-side sample points y = 452, x = 52…412 return `{}` (L-06).
6. R on a locked spot is refused and stock is unchanged (L-07).
7. Path from both spawns to all 24 stand points; Agent week 21/21 (L-08).
8. Icon rects lie inside the top surfaces. Day 1 and Day 7 captures are reviewed by the student (L-09).
9. Standard is unchanged (L-10).
9b. Table rect, stand point, guest point and route values from L-11. Guest-top screen y ≥ 112, checked in a capture with all three tables occupied.
9c. Six chairs, two per table, all colliders; the guest sits on the left chair and is drawn over it; the right chair stays empty; nothing reachable becomes unreachable (L-12).
10. v4 overrides items 1 and 3–6 for the back bar. Pilot has 12 shelf spots, all prep, plus a `cabinet` station (L-13/L-14).
11. Cabinet open and close; E priority versus seats and Glasses; room side refused (L-13).
12. 6×2 grid contents and cell rects inside the cabinet; no empty cells (L-14).
13. Cursor: one cell per press, no repeat, no wrap, no walking while open; Q refused (L-15).
14. R on a cell matches the old walk-up R: stock, container, out-of-stock and nothing-held cases (L-16).
15. No pop-out: per-cell outline per player, a name tag that never covers an icon, the cabinet never outlined as a whole, and the hint line showing name and stock (L-17).
16. Auto-close at End Shift; pause keeps it open (L-18).
17. All 24 ingredients unlocked on Day 1; drinks still unlock by day; no `ingredient_not_unlocked_yet` in Pilot (L-19).
18. Agent seven-day guess week 21/21 using the cabinet through inputs only (Agent rule).
19. Selection tags drawn on top of players, markers and guests; two tags never overlap (L-21).
20. No R/add hint while the cabinet is in reach but closed; the prep hint is unchanged (L-22).
21. Standard has the L-11 tables and L-12 chairs (L-10, L-11).
22. The four test strengthenings in section 2d.
10. Full `pwsh -File tools/test-godot.ps1`.

Design pre-check: I ran a throwaway Python model of `distance` / `nearby` / `shelf_at` / `can_stand` with the L-03 values. It reproduced checks 3, 4 and 5 and the corridor widths above, with 0 failures. This was a design-side calculation. It did not run the game and does not replace Tech's tests or QA's review.

## 5. Not decided here

- Final art for the Prep table: a reused counter texture or a new drawn piece. Tech can choose, as long as L-09 holds.
- Whether to show a small sign above each table ("Bottles", "Prep").
- No playtest has checked the new order yet. Ask the next external player to make a Mojito and an Old Fashioned. Note where they walk before you explain anything.
