---
from: qa
to: student
column: production
date: 2026-12-16
---
<!-- Saved by the parent session from the fresh-context QA reviewer's final report. QA made no repository edits. -->
## Use
This is an independent review of [DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md) section 6a (RB-01 to RB-06, with R1 and R2 decided), as implemented. Tech's claims are in [2026-12-16-tech-to-qa-rb.md](2026-12-16-tech-to-qa-rb.md).

The reviewed file hashes match Tech's handoff:
- `game.gd` 8583ea2f
- `main.gd` a5d27a6c
- `run_tests.gd` 9cc289ba
- `README.md` c4ccda33
- `agent.gd` 82404a6d (unchanged by this change)

**Verdict: no blocking findings and no should-fix findings.**

## Produce
### Notes
1. **Suite coverage gaps.** QA checked the following paths with a probe, 15/15 passing:
   - **P1:** the first order is served again after a paid redirect, with tip 0 and one tip under B.
   - **P2:** wrong at B, then exact at C. The ingredients move from A to C, and there is no waste.
   - **P3:** same frame, two players, two handed-back glasses for one B. One sale.
   - **P4:** a wrong redirect, then A leaves. The waste is counted once.
   - **P5:** pour out one glass, redirect the next. The waste is only the poured-out glass.
   - **P6:** B greeted but its order not taken → `wrong_customer`.
   - **P7:** shaking a handed-back glass is refused.

   QA recommends adopting P1 and P3 as suite regressions.
2. **The hint says "(E)" for both players** (`main.gd:1130`). This is the existing guess-hint style, not a regression.
3. **The hint is hidden for about 3 s after a hand-back,** because T20's reaction notice covers the hint bar (`main.gd:653-659`, `main.gd:22`). This is earlier, accepted T20 behaviour.
4. **Design consequence (RB-02 as written).** A wrong redirect permanently costs the receiving guest its tip and adds "Handed back ×1" to that guest's summary row. No hint warns the player before they press E.

### Checks passed
- Ledger: one sale and one tip, under the receiver.
- RB-03 inventory and waste.
- Order state.
- Refusals, including the pending model reply case (checked by reading the code).
- R1 judgement.
- LD-13 leaks.
- LD-14 summary rows.
- RB-06 Agent teammate.
- The hint fits at 960×540. With 4 clues it wraps to two lines, with no ellipsis.
- The tests tell the rules apart, checked by reasoning on three rules.

### Tech's deviations checked
1. **Every guest who handed the glass back is refused, not only the first.** This is stricter than the spec's wording. **The student should accept it explicitly.**
2. **A redirect needs the first order to still be in service.** Confirmed; the spec does not address this.
3. **The same-frame guard marks the first order.** Safe, per probe P3.
4. **Other actions on a handed-back glass keep the miss name `pour_it_out_at_the_sink`.** E at an empty seat now gives `wrong_customer`. Harmless.

## Accepted when
- [pass] `tools/test-godot.ps1`, exit 0:
  - native 877/0, UI 158/0, pressure 21/0;
  - WEEK cash 140 / 161 / 177;
  - no-key `equal=true`;
  - delayed-2.5s `interrupted=0`;
  - `inputCap=0`.
- [pass] Every accepted and refused case in 6a.
- [unverified] Live model, physical devices, human play, remote CI, mutation runs.

## Evidence
- Probe and capture scripts, outside the repository:
  - `C:\Users\anniw\AppData\Local\Temp\claude\s\687663663997\scratchpad\qa-rb\probe.gd`
  - `C:\Users\anniw\AppData\Local\Temp\claude\s\687663663997\scratchpad\qa-rb\capture.gd`
- Captures, which are gitignored: `godot/test-output/qa-rb-handed-back-hint*.png`.
- Suite log: `C:\Users\anniw\AppData\Local\Temp\claude\s\687663663997\scratchpad\qa-rb-run1.txt`.

## Student decision
2026-12-16, student, in the development chat, after reading this review and the stricter refusal (every guest who handed the glass back is refused, not only the first): "Accept." (translated from Chinese)
Recorded as: section 6a accepted as implemented, including Tech deviation 1. Notes 1–4 stay as they are; adding P1 and P3 as suite regressions is left for later.
