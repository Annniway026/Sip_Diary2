---
from: tech
to: qa
column: production
date: 2026-12-16
---
## Use
Rule change: a handed-back glass can go to another guest.

**Rules:** [design/DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md), section 6a, RB-01 to RB-06. The student accepted it on December 16, 2026, with R1 and R2 as recommended. The decision is recorded in [2026-12-16-design-to-tech-rb.md](2026-12-16-design-to-tech-rb.md). This change is separate from T20, but it is built on the same working tree.

**Base and working tree:**
- Base: `main` at `fb538e71f0c140983e5eea13d1e420944173a4c8`. Nothing is committed.
- The tree already holds uncommitted T21 v6 and T20 v2 to v4.1. Their files and hashes are in [2026-12-15-tech-to-qa.md](2026-12-15-tech-to-qa.md) and [2026-12-15-tech-to-qa-t20.md](2026-12-15-tech-to-qa-t20.md).

**Not touched:**
- `agent.gd` (RB-06), still `82404a6d…78c38`;
- `customer_provider.gd`, `guess_dialogue.gd`, `ui_smoke.gd` and the data files;
- `.codex/`, `design/`, the other handoff notes, and `.tools`. A `.tools/play-user-data` hash snapshot taken before and after the test run is identical.

### Changes
Hashes are sha256 of the working copy.

**`godot/scripts/game.gd` `8583ea2f…38c3ed`**
- `resolve_guess()`: E with a `rejected` glass, within reach of a seat, now goes to the new `redirect_rejected()`. Every other action on a rejected glass is still refused with `pour_it_out_at_the_sink` (add, shake/pour, E away from a seat). The sink path comes first and is unchanged.
- `redirect_rejected(p, first, c, seat)`:
  - `already_handed_back_here` if the seat is the first order's seat, or if that guest's order id is in `c.handedBackBy`;
  - `wrong_customer` (the existing miss) if the seat has no occupied guest, or the order is not in the queue, not taken (prepStep 0) or no longer open;
  - `guest_has_a_glass` if the new `glassless()` is false (RB-04);
  - otherwise `deliver_guess(p, receiver, c, first)`.
- `glassless(o)`: prepStep 1, and the item is missing, discarded, washed or with the customer. It uses the same test as the glasses-station queue.
- `deliver_guess()` gains an optional `first` argument. The glass is judged against the receiver's target and clues exactly as before (R1):
  - **wrong:** the glass stays `rejected` and stays with the first order. The receiver's `rejections` goes up, and its order id is added to `c.handedBackBy`. Every handed-back glass records `handedBackBy` now, not only redirected ones.
  - **exact or close:** the new `move_rejected_glass()` runs first:
    - the glass's `consumed` moves from the first order's `consumed` to the receiver's;
    - the first order gets prepStep 1, `itemId` "", status "preparing" and owner 0, and keeps its `rejections`;
    - the glass gets `orderId`/`customerId` = the receiver's, `rejected` = false and `redirectedFrom` = the first order's id; the receiver gets `itemId`;
    - `rejected_glass_redirected` is emitted.
  - The normal paid path then posts one sale (reference = receiver order id) and one tip (`tip-<receiver>`) through the existing `post()` duplicate guard. The payment row and the wrong-result `guess_delivery` event add `redirectedFrom` only on a redirect, so every existing record keeps its shape.

**`godot/scripts/main.gd` `a5d27a6c…45ae0a`:** the hint for a handed-back glass now reads "Handed back: pour out at the sink, or serve another guest (E)".

**`godot/tests/run_tests.gd` `9cc289ba…f5ceb19`:**
- The new `test_rejected_redirect()` adds 29 checks, with fixture `redirect_setup()`: A (target Margarita, clues sour + tequila) hands back a Daiquiri, then player 2 takes B's order.
- One T19 assertion now expects `already_handed_back_here` instead of `pour_it_out_at_the_sink` when the glass is served again to the same guest. The spec replaced that rule.

**`godot/README.md` `c4ccda33…c2f410d`:** a 6a bullet under the guess rules.

### What the tests cover (one distinguishing check each)
- **Exact (spec Accepted 1):**
  - B pays the Daiquiri price and the normal tip, compared with the computed formula.
  - There is exactly one payment, one sale and one tip, all under B, and nothing under A. A second `post("sale", …, B)` is refused.
  - The glass now belongs to B.
  - `consumed` moved A→B, and no discards are recorded.
  - A is back at prepStep 1 with no item and `rejections` 1, and is still in the queue.
  - No target is revealed (LD-13).
  - The redirect is recorded once.
- **No waste after a paid redirect:** A then leaves (`lost`), and the receipt's `waste` is empty. Before this change, a lost A would count its whole `consumed`.
- **Summary rows:** A shows "Handed back ×1, then —" with "No tip — no sale". B shows Daiquiri, exact, and "$N (patience …".
- **Distinguishing case, pouring out:** with the same fixture, pouring the glass out still discards it and records A's waste.
- **Close (spec Accepted 2):** paid at the Daiquiri price with no tip, and the glass still moves.
- **Garnish errors count on the receiver:** an Old Fashioned without its cherry, redirected to an Old Fashioned guest, is exact with a 0.75 tip factor.
- **Wrong:**
  - no payment, B's `rejections` is 1, the glass is still rejected and still A's, and A's prepStep is unchanged;
  - serving it to B again → `already_handed_back_here`;
  - adding an ingredient → `pour_it_out_at_the_sink`;
  - the sink still pours it out.
- **Refused:**
  - back to A → `already_handed_back_here`;
  - B already has a glass → `guest_has_a_glass`, and the same redirect is accepted once B's glass is poured out;
  - a guest whose order is not taken → `wrong_customer`;
  - a fresh, non-rejected glass at another guest's seat → still `wrong_customer`.

### Tech's choices, open to QA or the student
1. **Every guest who handed the glass back is refused, not only the first.** After B hands a redirected glass back, serving it to B again is also `already_handed_back_here`. Without this, B could be served the same wrong glass repeatedly, and each try would add a rejection.
2. **Redirect needs the first order to be still in service.** If the first guest has already left, `depart()` discards the glass, as before, so it cannot be redirected.
3. **A redirect is one action per frame on the first order.** The same-frame guard (`changed_orders`) marks the first order, not the receiver. If both players act on the receiver in the same frame, the second action is refused by the status check, because the receiver is already paid.
4. **The handed-back miss name for other actions is unchanged** (`pour_it_out_at_the_sink`).

## Produce
An independent review of 6a against this implementation. Return blocking and non-blocking findings to Tech. Suggested focus:
- Any path where a rejected glass can be paid twice, or can become ownerless.
- The `consumed` and `discarded` accounting when the first order is later lost, redone or paid.
- That Standard and recommend ordering and the Agent teammate are unchanged.

QA writes tests, not game code, and does not repair the review target.

## Accepted when
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` passes with the WEEK lines unchanged.
- Every accepted and refused case in 6a has a test.
- The QA report has no blocking finding.

## Evidence
Final run, after the last code or test edit:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1 -Godot .tools/godot/Godot_v4.5.2-stable_win64_console.exe`, exit 0 (`pwsh` is not installed; Windows PowerShell 5.1 ran the same script).
- `GODOT NATIVE: 877 checks / 0 failures` (before this change: 848)
- `GODOT UI: 158 checks / 0 failures (synthetic input; physical devices pending)`
- `PRESSURE REVIEW: 21 checks / 0 failures`
- `WEEK pilot=false guess=false ticks=16887 payments=21 cash=140 result=Successful week`
- `WEEK pilot=true guess=false ticks=17067 payments=21 cash=161 result=Successful week`
- `WEEK pilot=true guess=true ticks=17040 payments=21 cash=177 result=Successful week`
- `WEEK guess agent fake-provider ticks=17040 payments=21 cash=177 requests=39 accepted=39 inputCap=0 maxInputBytes=2105 result=Successful week`
- `WEEK guess scripted ticks=17040 payments=21 cash=177 / agent no-key cash=177 equal=true`
- `WEEK guess agent delayed-2.5s ticks=17040 payments=21 cash=177 accepted=39 interrupted=0 speakingMisses=0 result=Successful week`

`.tools` changed only in the test runner's own per-run logs. `.tools/play-user-data` is unchanged.

**Not verified:**
- No mutation run was done for this change. The distinguishing checks are listed above.
- The new hint text is not covered by the UI smoke test and was not viewed in a capture; its fit in the hint bar is unchecked.
- No human play, physical devices or live model.

## Student decision
2026-12-16, student, in the development chat, after reading the implementation report: "Hand it to QA." (translated from Chinese)
Recorded as: the section 6a change goes to an independent fresh-context QA review.
