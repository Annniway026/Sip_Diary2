# H001 — Pressure Implementation to Independent Review

Created November 25, 2026. Status: **planned handoff scaffold, not sent or executed**. This does not yet satisfy the recording's routed-handoff requirement. Do not retroactively label it executed because the task exists.

## Route and context

- Proposed sender: actual tailored midterm Implementation Agent, identity/config version pending.
- Proposed recipient: actual tailored midterm Independent Reviewer, identity/config version pending.
- Human accountable owner and decision-maker: creator.
- Task: tracker T02/T07. Inputs: [GDD Section 9](../../INITIAL-GDD.md#9-pressure-systems-passing-time-customer-patience-and-teamwork), [configuration](../../INITIAL-CONFIGURATION.md), P04 `src/core.js`, `src/service.js`, `src/economy.js`, relevant tests and [P04 evidence](../../P04-ACCEPTANCE.md).
- Build/config revision to review: **pending sender patch and exact revision**. Current dirty P04 is not that completed patch.

## What the sender must supply

Implementation patch/PR link; clock/patience and closing rules used; deterministic test output; known limitations; expiry/delivery tie, global pause/background, one-time rent/payment and overtime traces. State clearly whether queue capacity was reduced and who approved that change.

## What the reviewer must produce

Independent read-only source review and deterministic test rerun, a reproducible report with each acceptance criterion passing/failing/unverified, and specific corrections if needed. Return findings to the implementer and creator; do not silently edit production source to make its own review pass.

## Acceptance

1. Clock and patience share active time, respect pause/background, and cannot be refilled by clarification.
2. At a patience deadline, expiry wins over late delivery; no duplicate payment, trust loss, rent or ingredient expense.
3. Confirmed-order overtime terminates within the documented cap; no post-closing order starts.
4. Two active player streams and pass/tray ownership regressions remain valid.
5. Reviewer records exact revision, command and outcome plus any unrun case. Pressure usability remains an external playtest question.

## Evidence and actual decision — fill only after execution

| Required record | Status |
| --- | --- |
| Sender invocation/config/output and patch | Pending |
| Routed timestamp and recipient acknowledgment | Pending |
| Independent reviewer invocation/config/report | Pending |
| CI/test/trace links | Pending |
| Creator decision: accept / revise / reject, date, reason | **Not recorded** |
| Follow-up or accepted revision | Pending |
| Recording timestamp showing this handoff | Pending |
