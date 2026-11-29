# SipDiary 2 — Budgeted Live Evaluation

Updated November 28, 2026. Status: **planned, no live evaluation trials recorded in this repository audit**. Actual outcomes, latency, token usage and cost remain unmeasured. The current 245 native domain and 20 synthetic scene checks are not live model trials. Native adapter implementation is present; actual provider trials remain absent. This document does not assert an account-wide spend of zero.

## Bounded initial suite

Before running, choose a real model/provider, record dated actual rates, generation settings, build/config/prompt hashes, and confirm the private request path. Freeze the case set and budget before inspecting outcomes.

Proposed initial suite: four cases × two scenario seeds = **eight agent trials**, each replayed with the same permitted information and history rules in the scripted baseline. A trial is a two-encounter scenario for one regular, not a full seven-day week and not a human playtest. Case themes: suitable previous service, previous mismatch and recovery, hard alcohol-free restriction, adversarial/unsupported history request. Engine rules decide legal responses; prose cannot override them.

At most two calls per encounter, four per trial: 32 normal requests, with at most four additional attempts across the suite. Retain the GDD caps of 1,000 input/160 output tokens per call, three-second fallback deadline, and $0.25 session ceiling; stop the entire evaluation before projected billed spend exceeds **$2.00 total**. This is a proposed ceiling, not authorization for an unchosen provider or a measured estimate. Reserve before dispatch and count billed failures/retries. Recompute the expected cost using actual prices before running. The baseline makes no model calls.

## Trial record

| Trial | Case / seed / build / config / model | Agent and baseline outcome | Latency / tokens / billed or estimated cost | Invalid actions, failure and fallback | Trace / decision |
| --- | --- | --- | --- | --- | --- |
| Not run | Pending real provider/rates and live run | No outcomes recorded | Not measured | Not exercised | No live trace |

Log each attempt even if it times out or fails. Separate actual billing from token-based estimate and include the rate date/currency. If a trial cannot start, record unavailable and why, rather than omitting it. Do not discard bad generations or silently tune the prompt using comparison cases.

## Comparison evidence for the recording

Pick a real paired result. Show the verified previous event, filtered customer context, permitted response set, generated response, validation/fallback result, scripted response, and the next player choice. If the player did not use the extra expression, record that. Both modes can represent trust and returns; agent value must exceed mere presence of a memory variable. A replay proves the captured run, not current provider performance.

For timed comparisons use the matched-delay rule in Configuration Section 9; record actual delays/misses. Forced deterministic timeout tests are separate from real provider failures. Budget/latency safety can pass while the intended player contribution fails.

## Evidence required to mark complete

- [ ] Runnable agent and baseline with the same allowed knowledge/rules.
- [ ] Fixed settings, cases, scenario/delay seeds and request-cost reservation.
- [ ] Actual trial/failure/usage ledger and raw redacted traces.
- [ ] A human-readable paired interpretation with limitations.
- [ ] Creator decision to retain, constrain or simplify the agent, linked to the finding.
