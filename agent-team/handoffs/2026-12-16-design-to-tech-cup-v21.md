---
from: design
to: tech
column: production
date: 2026-12-16
---
## Use
**Draft: do not start until the student fills in the Student decision section.**

- Spec: [HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2.1**, section 7:
  - **CP-18:** nothing is drawn outside the panel rect, including the shadow.
  - **CP-04a:** layout. Glass 50×56 plus ice 50×10, 12×12 legend icons with colour chips.
  - **CP-19:** panel-only palette, distinctness rule, ice pattern, empty-glass hatch, dividers.
  - **CP-20:** rim marks, rim "+N", the body overflow chip and the shaker cap.
  - Section 7.6: tests.
  - Choices V1–V3 are open. Design recommends V1-A, V2-A and V3-A.
- Sketch: [held-cup-panel-mock.svg](../../design/held-cup-panel-mock.svg) (v2.1 layout).
- Sources:
  - [QA review](2026-12-16-qa-cup-review.md): Finding 1, the coverage gaps, Deviations A and C;
  - the coordinator's capture review of `godot/test-output/t22/`;
  - the student's decision of December 16, 2026: "Fix the shadow and the legibility together." (translated from Chinese).
- Task: T22, revision v2.1.
- **Unchanged:** the panel rects, P1 `Rect2(4,108,96,103)` and P2 `Rect2(860,108,96,103)`, and the CP-12 guess-mode knowledge boundary.

## Produce
Revise the T22 implementation to v2.1 as decided in the Student decision section.

Suggested write scope:
- `godot/scripts/main.gd`: the held-cup constants and drawing only (about lines 1507–1712):
  - a shadow-free StyleBox;
  - the CP-04a layout;
  - the CP-19 palette constants;
  - the CP-20 marks;
  - clipping of the shaker taper.
- `godot/scripts/bar_art.gd`: only for an opt-out of the shadow in `rounded()` (default unchanged for every other panel).
- `godot/tests/held_cup_ui.gd`, or other files under `godot/tests/`: the section 7.6 tests, and the regenerated captures under `godot/test-output/t22/`.
- `godot/README.md`: a line about the panel palette.

Out of scope:
- `godot/scripts/game.gd`, `agent.gd`, `input_router.gd`, `ingredient_art.gd` and `godot/data/`: unchanged. v2.1 adds no engine reads.
- The hint functions (CP-15): unchanged.

## Accepted when
- Every test in spec section 7.6 passes, each with a distinguishing regression. In particular:
  - every primitive (and any StyleBox expansion) lies inside the panel rect, and the StyleBox has `shadow_size == 0`;
  - the Table 1 card pixel check passes;
  - the CP-04a geometry and the legend stacking hold;
  - the label widths fit, with the fallback;
  - the 8-portion shaker shows 6 slots and "+2", clipped to the taper;
  - every pair of CP-19 colours has ΔE ≥ 18, and each has ΔE ≥ 15 against the panel fill;
  - the Standard garnish leaf and ">3 rim → +2" are covered;
  - tutorial and overtime are covered;
  - the strengthened CP-12 scan passes.
- If any colour pair fails the ΔE test, Tech reports it to Design rather than retuning.
- All v2 tests still pass, with the layout constants updated.
- The Agent guess week is 21/21, and the three WEEK lines are unchanged.
- The full test command passes: `pwsh -File tools/test-godot.ps1`.
- An independent QA re-review (fresh context) reports no blocking findings.

## Evidence
- Exact test counts and the WEEK lines, and any checks omitted.
- The measured ΔE for the closest five colour pairs, and the measured label widths.
- The files changed, with hashes.
- The seven regenerated captures at the v2.1 layout. They are for the student to look at; they are not acceptance by themselves.
- A tech -> qa note.

## Student decision
2026-12-16, student, in the development chat, after reading the v2.1 draft and the coordinator's ΔE check (2 of 190 pairs below 18): "No need to change the colours for now; the UI will get a full revision later." Then, asked for the scope: "Shadow fix only." (translated from Chinese)
Recorded as: T22 revision scope is CP-18 with V1-A only, plus the 7.6 tests listed in spec section 7.0. CP-04a, CP-19, CP-20, V2 and V3 are deferred to a later full UI revision. Hand to Tech.
