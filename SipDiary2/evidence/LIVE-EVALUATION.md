# SipDiary 2 — Budgeted Live Evaluation

Updated November 28, 2026 (America/New_York). Status: **native live integration smoke passed; formal paired evaluation below remains planned**. Ten genuine OpenAI requests have now been accepted by the native game. The 277 domain and 20 synthetic scene checks remain separate from live evidence. This document does not assert account-wide billing totals.

## Native live integration smoke — November 28

Operator authorized the saved local key and model selection. Model: `gpt-5.6-luna`, reasoning `none`, JSON mode, `max_completion_tokens: 160`, no retries; configured rates $0.20 input / $1.20 output per million tokens. Provider and engine each retain the three-second deadline. These are exploratory integration probes, not the preregistered comparison suite below.

- Ask then explain: Nico, Theo and Ava each completed two calls. All six replies passed native validation; all three accepted a suitable recommendation and retained the chosen drink on confirmation. 21 checks, zero failures.
- Direct suggestion: four calls across three guests. Nico accepted; Theo accepted where the authored fallback would have hesitated; Ava hesitated, then declined and kept Sparkling Water. All resulting tickets retained the model's choice. 14 checks, zero failures.
- Ten successful replies, no model-output rejection or fallback in the two completed probes. Accepted latency ranged from 1,038 to 2,331 ms. Token-derived estimated cost: **$0.001131**, not an invoice total. Before the successful runs, one sandbox-restricted network attempt fell back with `network-error`; no usage was returned, so its billing is unknown. An earlier credential loader failed before HTTP dispatch; trimming the encrypted file's trailing newline fixed it.
- Sanitized local traces: `.tools/agent-live-report.json` and `.tools/agent-live-direct-report.json` (ignored by Git; contain generated dialogue, decision versus authored decision, latency and usage, no credentials). Reproduce with `tools/test-godot-agent.ps1` and `tools/test-godot-agent.ps1 -Direct` after local setup. Each command can issue paid requests.

This proves real replies can reach the native conversation and influence branches and orders. It does not establish a population-level gameplay benefit: one decision differed from the authored baseline, scenarios used fresh visits without prior service history, and no human playtest or viewport readability review occurred. Some flavor descriptions require further semantic review (for example botanical language around a Daiquiri); structural validation does not establish factual accuracy of prose. The formal restriction/history/adversarial suite and matched-delay comparison remain outstanding.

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
