---
from: design
to: tech
column: production
date: 2026-12-16
---
## Use
Rule change "a handed-back glass can go to another guest": [DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md), section 6a, rules RB-01 to RB-06, with choices R1 and R2 decided.

## Produce
Implement section 6a in guess ordering. The write scope is:
- `godot/scripts/game.gd`
- `godot/scripts/main.gd`, for the hint text of a handed-back glass
- `godot/tests/`
- `godot/README.md`

`agent.gd` is unchanged (RB-06).

## Accepted when
- Every accepted and refused case in section 6a has a test, each with a distinguishing regression.
- There is one sale and one tip, posted under the receiving order.
- `consumed` moves, so no waste is recorded for a paid redirect.
- The first order returns to prepStep 1 and keeps its rejections.
- The three baseline WEEK lines are unchanged.
- The test command passes: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1`.

## Evidence
- Exact test counts and WEEK lines.
- The files changed.
- A tech -> qa note.

## Student decision
2026-12-16, student, in the development chat. Original report (translated from Chinese): "Found a bug: a drink rejected by an earlier guest can only be poured out. Change this rule so it can also be given to other guests; if another guest happens to have ordered exactly this drink, it can be accepted too."

After reading the draft and its choices: "As recommended; hand it to Tech." (translated from Chinese)

Recorded as:
- section 6a accepted;
- R1: the receiving guest judges normally (exact or close accepted, wrong handed back again);
- R2: refused when the receiving order already has a glass.
