---
from: design
to: tech
column: production
date: 2026-12-16
---
## Use
**Draft: do not start until the student fills in the Student decision section.**

- Spec: [HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2**, rules CP-01 to CP-17.
  - Decided in [C-1216-CUPb]: H2 (show "= Drink"), H3 (layered glass), H4 (Standard and Pilot), and P1 left / P2 right, drawn only while holding a cup.
  - Still open: H1 (exact rectangle), H5 (book open), H6 (what counts as a cup) and H7 (guess-mode segment count).
- Sketch: [held-cup-panel-mock.svg](../../design/held-cup-panel-mock.svg) (H1-A; P1 holds a half-filled Gin & Tonic in Pilot recommend; P2's side is empty).
- Sources: [C-1216-CUP] and [C-1216-CUPb], quoted in the spec.
- Suggested task id: **T22 Held-cup panel**. No T22 exists in the repository yet. The student assigns the id.

## Produce
Implement the held-cup panels as decided in the Student decision section, in **Standard and Pilot** (both orderings).

Suggested write scope:
- `godot/scripts/main.gd`:
  - a pure `held_cup_view(i)` that returns `{}` when no cup is held;
  - the glass, shaker and water drawing;
  - the draw order in `_draw()` (hidden while the Diary is open; H5);
  - under H1-B only, hiding the controls line on P1's side.
- `godot/scripts/bar_art.gd`: only if a glass, shaker or leaf drawing helper is needed.
- `godot/tests/`: new tests, with captures under `godot/test-output/`.
- `godot/README.md`: "Presentation and typography" and the controls notes, for Standard and Pilot.

Out of scope:
- **`godot/scripts/game.gd`: no change needed.** Every field the panel reads already exists (spec section 3). The body count is a display helper in `main.gd`. If Tech prefers an engine helper, report it to Design and the student before editing `game.gd`.
- `godot/scripts/agent.gd`, `godot/scripts/input_router.gd` and `godot/data/`: unchanged.
- The hint functions in `main.gd`: unchanged (CP-15).

## Accepted when
- Each of CP-01 to CP-17 has its accepted and refused cases tested (spec section 4, items 1–15), each with a distinguishing regression. That includes:
  - the segment count per mode;
  - in guess mode, no segment count derived from the order (identical output when only target fields change, plus a source scan for forbidden reads);
  - layer fill and add-order independence;
  - nothing drawn when hands are empty;
  - left and right placement with no intersection with any of the 18 dialogue-card rects, the guest bar, the POS, the book or the hint bars.
- The read-only check passes: 100 redraws leave the engine state unchanged.
- The Agent seven-day guess week is still 21/21, and the three WEEK lines are unchanged.
- The full test command passes: `pwsh -File tools/test-godot.ps1`.
- An independent QA review (fresh context) reports no blocking findings.

## Evidence
- Exact test counts and the WEEK lines, and any checks omitted.
- The files changed.
- The seven captures from spec section 4, item 16. They are for the student to look at; they are not acceptance by themselves.
- A tech -> qa note.

## Student decision
2026-12-16, student, in the development chat. v1 revisions [C-1216-CUPb] are recorded in the spec: H2 show "= Drink", H3 layered glass, H4 Standard and Pilot.
After reading v2: "As recommended; hand it to Tech." (translated from Chinese)
Recorded as **v2 accepted**:
- H1-A: side margins below the guest bar, P1 `Rect2(4,108,96,103)` and P2 `Rect2(860,108,96,103)`. Shown only while that player holds a cup; hidden while the Diary is open.
- H5-A: panels above the recipe book's dim layer.
- H6-A: order glasses (including handed back), water glasses and the shaker count as cups; a dirty cup does not.
- H7-C: in guess mode the glass grows into up to 6 slots, then fits the recipe the player's own mix forms.
Task id T22, as Design suggested. Write scope as listed under Produce.
