---
from: design
to: tech
column: production
date: 2026-12-15
---
## Use
Task [T21 ingredients on tables](../tasks/T21-ingredients-on-tables.md). Spec: [design/INGREDIENT-LAYOUT-SPEC.md](../../design/INGREDIENT-LAYOUT-SPEC.md), rules L-01 to L-20 (v5: Option A, the L-11 table move, the L-12 side chairs, and section 2c's 6×2 in-place liquor cabinet with Day 1 unlock, L-13 to L-20). Sketch: [design/ingredient-layout-mock.svg](../../design/ingredient-layout-mock.svg). The student's decision is recorded below.

## Produce
- Spots, the `prep` collider and stand points in `godot/scripts/geometry.gd` (L-01 to L-06).
- Table drawing with icons on the top surfaces and empty places for locked items in `godot/scripts/main.gd` / `godot/scripts/bar_art.gd` (L-07, L-09).
- Room tables 64 px lower, with new stand points, guest points and guest routes (L-11). Two chair colliders per table, one at each end; the guest sits on the left chair and is drawn over it; new guest point and route (L-12). Both in `geometry.gd` / `main.gd` / `bar_art.gd`.
- v5 (section 2c), on top of the v3 work already in the working tree:
  - Replace the back-bar walk-up spots with a `cabinet` station.
  - Engine-owned open/close state and cursor, with direction input redirected to the cursor (L-13 to L-15, L-18).
  - R from a cell through the existing add path (L-16).
  - A 6×2 grid inside the existing cabinet rect (L-14). A per-cell selection box and name tag, with no pop-out panel (L-17).
  - All 24 ingredients unlocked in Pilot (L-19).
  - Cabinet art (L-20).
  - The Agent uses the cabinet through input edges.
  - Needs `game.gd` and `agent.gd`. The student approved this wider write scope on 2026-12-15 (see below).
- The "front shelf" → "prep table" text in `godot/README.md` and the tutorial line (spec section 3).
- New offline checks for spec section 4, items 1–18.
- A Day 1 and Day 7 capture of the new layout.
- A capture with all three room tables occupied.

## Accepted when
- `pwsh -File tools/test-godot.ps1` passes with the new checks.
- The Agent seven-day guess week still serves 21/21.
- Standard is unchanged.
- The student has reviewed the Day 1, Day 7 and occupied-tables captures.

## Evidence
- Commit SHA.
- Exact test counts.
- Capture paths.
- The next handoff note, tech -> qa.

## Student decision
2026-12-15, student, in the development chat: "I accept Option A. Additionally, please shift the separate table (the one at the top) slightly downward—it is currently too close to the top edge, which would obstruct the menu bar and notification bar. Also, please place a chair next to that table."
Recorded as: **accept Option A, revised**. Move the top room tables down (L-11) and add chairs beside the tables (L-12). Design added both rules as spec v2.
2026-12-15, student, revision in the development chat: "Change it so that each table gets one chair on its left side and one on its right side."
Recorded as: L-12 changed to two chairs per table, one on the left and one on the right. The guest sits on the left chair. Spec v3.
2026-12-15, student, revision in the development chat after v3 was implemented: "Change the counter that holds the liquor into a liquor-cabinet style, and make it fully unlocked from Day 1. Make the prep table fully unlocked from Day 1 too. Turn the liquor cabinet into an n×n grid: when the player is near it, they press E to interact, then use up/down/left/right to choose the ingredient to add, and press R to add it."
Recorded as: spec v4, section 2c (L-13 to L-20). **Pending:** the student confirms the five "Design choices to confirm" in section 2c and the larger write scope (`game.gd`, `agent.gd`) before Tech starts v4.
2026-12-15, student, revision in the development chat after v4: "Please change the liquor cabinet to a 6×2 layout and keep its position unchanged. For the interaction, only change the selection box from the whole cabinet to a selection box on each small item; do not add any extra expanded/pop-out option."
Recorded as: spec v5. The cabinet is a 6×2 grid in place, with a per-cell selection box and no pop-out panel. This settles design choices 1 and 5. **Still pending:** choices 2, 3, 4 and 6 in section 2c, and the larger write scope (`game.gd`, `agent.gd`).
2026-12-15, student, in the development chat: "Use them as is; hand it to Tech.".
Recorded as: **v5 accepted.** Design choices 2, 3, 4 and 6 are accepted as written. The write scope is widened to include `godot/scripts/game.gd` and `godot/scripts/agent.gd` for this task.
2026-12-15, student, decisions on the QA v5 review, in the development chat: "1. It's fine for players to cover the bottom-row bottles, as long as the name shown with the moving selection box is never covered. 2. When standing next to the liquor cabinet before pressing E to open it, do not show 'R to add ingredients'. 3. The room-table changes apply to all modes."
Recorded as spec v6, section 2d:
- L-21: the selection name tag is never covered; players may cover bottles.
- L-22: no R/add hint before the cabinet is open.
- L-10/L-11: the tables and chairs apply to all modes.
- The QA minor test gaps 1–4 are to be strengthened.
