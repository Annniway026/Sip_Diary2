# SipDiary 2 — Budgeted Live Evaluation

Status reconciled November 30, 2026 (America/New_York); measurements below are dated November 28 and November 30. Status: **ten-reply native smoke plus two accepted history-pair replies recorded; larger formal suite remains planned**. Ten November 28 smoke replies plus two November 30 history-pair replies have been accepted; their evidence and costs are separated below. Current game is godot-0.3.0/schema 21 at d0cf4f7. The [recorded 377/85/21 offline checks and course CI repair](../dev-agent-history/handoffs/course-ci.md) are separate from the live runs below; neither offline tests nor configuration alone count as live results. This document does not assert account-wide billing totals.

## T20 live guess-dialogue smoke — December 15, 2026

The student ran this smoke. Development agents only read the export afterwards: they made no calls and read no credentials.

**Session**
- Export: `.tools/play-user-data/Godot/app_userdata/SipDiary 2/godot-1797393898-745295055.json`, ignored by Git.
- Pilot guess ordering, Agent guests, a 3-day week, 3 guests a day.
- Controllers: P1 keyboard and P2 Agent teammate.
- Scenario seed 262874695.
- Requested and resolved model: `gpt-5.6-luna`, reasoning `none`.
- Configured rates: $0.20 input / $1.20 output per million tokens. These were not re-checked for this run.
- Guess prompt hash `251626da…` (the export's `guessPromptHash`). The per-turn `promptHash` is `4dbb0166…`.
- The export was taken before Day 3 was settled, so it covers Day 1–2 settlement and Day 3 service.

**Results** (spec [LLM-DIALOGUE-SPEC.md](../design/LLM-DIALOGUE-SPEC.md) v3)
- **21 model turns** (9 greet, 3 ask, 9 reaction). **21 accepted, 0 fallbacks.** No interruptions, and no `guest_is_speaking` misses.
- Latency: 1,103–2,257 ms; median 1,273 ms; mean 1,326 ms. All under the 3 s deadline.
- Tokens: 330–433 input and 31–43 output per call.
- Estimated cost from the reported tokens: **$0.0026** in total. This is not an invoice.
- Outcomes: all 9 deliveries were exact. So no close or wrong reaction, and no fallback path, was exercised live.
- No drink name appeared in any model line.

**Observations, not yet acted on**
- **Option position bias.** In all 4 turns with two tied options (`flavor:citrus` and `flavor:sour`), the model chose the first option, citrus. The seeded engine pick would have been sour in 3 of those 4.
- **Little persona variation.** Clue lines are mostly the template, word for word. For example, "Something citrusy, please." and "No alcohol for me tonight." each appear several times, across different guests.
- **Some reaction lines read oddly.** Two reactions to an exact delivery were "Nice—botanical sounds intriguing!" and "That sounds reassuring."
- One 3-day session with 21 turns cannot show any gameplay effect.

## HPAIR-02 — Ava history gate live pair completed

[Ava scenario](AVA-HISTORY-PAIR-2026-11-30.md): actual Day1 liked-water service, Day2 same-water recommendation; offline51/0. Same-clarify detached memory ablation changes Scripted fallback accept vs decline, while model legal choices remain open. Scripted path hesitate→recall→accept. Initial command was blocked with zero dispatches; creator then explicitly approved payload/OpenAI egress. One live run passed51/0,oneaccepted reply: Agent firstaccept vs Scripted firsthesitate/recallaccept. Same final water ticket, one fewer response opportunity.334input/29output,$0.0001016 token estimate,$0.000672reserved,no fallback. Model history causality/human benefit not established; native lifecycle latency1915ms is not direct HTTP measurement.

## HPAIR-01 — November 30 history pair: correction completed

[Paired trial and trace](HISTORY-PAIR-2026-11-30.md): Nico Day 1 actually served/liked Gin & Tonic, Day 2 returned with identical own history/context in Scripted and Agent conditions. Common scripted Day 1 warm-up is disclosed. Initial Agent dispatch returned network-error at16ms; usage/billing unknown, failure retained. Creator then explicitly approved one correction, which passed42/0 with one accepted reply at2732ms, 336 input/33 output, $0.0001068 token estimate. Both Scripted/Agent accepted gin and confirmed the same ticket; the model added specific flavor wording but no explicit prior-event recall or demonstrated human effect. Combined two attempts:2 dispatches/$0.001344 reserved maximum; original billing unknown. The rejected command dispatched nothing; no further runs performed.

## Native live integration smoke — November 28

Operator authorized the saved local key and model selection. Model: `gpt-5.6-luna`, reasoning `none`, JSON mode, `max_completion_tokens: 160`, no retries; configured rates $0.20 input / $1.20 output per million tokens. Provider and engine each retain the three-second deadline. These are exploratory integration probes, not the preregistered comparison suite below.

- Ask then explain: Nico, Theo and Ava each completed two calls. All six replies passed native validation; all three accepted a suitable recommendation and retained the chosen drink on confirmation. 21 checks, zero failures.
- Direct suggestion: four calls across three guests. Nico accepted; Theo accepted where the authored fallback would have hesitated; Ava hesitated, then declined and kept Sparkling Water. All resulting tickets retained the model's choice. 14 checks, zero failures.
- Ten successful replies, no model-output rejection or fallback in the two completed probes. Accepted latency ranged from 1,038 to 2,331 ms. Token-derived estimated cost: **$0.001131**, not an invoice total. Before the successful runs, one sandbox-restricted network attempt fell back with `network-error`; no usage was returned, so its billing is unknown. An earlier credential loader failed before HTTP dispatch; trimming the encrypted file's trailing newline fixed it.
- Sanitized local traces: `.tools/agent-live-report.json` and `.tools/agent-live-direct-report.json` (ignored by Git; contain generated dialogue, decision versus authored decision, latency and usage, no credentials). Reproduce with `tools/test-godot-agent.ps1` and `tools/test-godot-agent.ps1 -Direct` after local setup. Each command can issue paid requests.

This proves real replies can reach the native conversation and influence branches and orders. It does not establish a population-level gameplay benefit: one decision differed from the authored baseline, scenarios used fresh visits without prior service history, and no human playtest or viewport readability review occurred. Some flavor descriptions require further semantic review (for example botanical language around a Daiquiri); structural validation does not establish factual accuracy of prose. The formal restriction/history/adversarial suite and matched-delay comparison remain outstanding.

## Bounded initial suite

The November 28 smoke already records a real provider/model/settings. Before additional formal trials, freeze the selected settings, refresh dated rates, record current build/config/prompt hashes and verify the native private request path. Freeze the case set and budget before inspecting outcomes.

Proposed initial suite: four cases × two scenario seeds = **eight agent trials**, each replayed with the same permitted information and history rules in the scripted baseline. A trial is a two-encounter scenario for one regular, not a full seven-day week and not a human playtest. Case themes: suitable previous service, previous mismatch and recovery, hard alcohol-free restriction, adversarial/unsupported history request. Engine rules decide legal responses; prose cannot override them.

At most two calls per encounter, four per trial: 32 normal requests, with at most four separately logged additional attempts across the suite, never automatic retries and never exceeding the current process caps. Use the current native ceiling of 2,400 input/160 output tokens per call, three-second deadline and $0.25 process reservation cap (84 dispatch attempts, no automatic retries); a formal suite may impose a stricter 1,000-input target without changing runtime limits. The historical per-week retry proposal is superseded. Stop the entire evaluation before projected billed spend exceeds **$2.00 total**. This is a proposed ceiling, not authorization for an unchosen provider or a measured estimate. Reserve before dispatch and count billed failures/retries. Recompute the expected cost using actual prices before running. The baseline makes no model calls.

## Trial record — actual runs to date

These are completed exploratory runs, not the unexecuted eight-case/seed formal suite above. Common Day1 scripted warm-ups and automated confirmation policies are disclosed in the paired reports. Both history pairs use godot-0.3.0/schema21 game checkpoint d0cf4f7 plus the recorded harness/source hashes, matched3000ms opportunities, delayseed1357 and requested gpt-5.6-luna/none; exact settings and identities are in their traces.

| Run / date | Scenario and comparison | Actual result / accepted replies | Timing / usage / cost | Failure / evidence |
| --- | --- | --- | --- | --- |
| HPAIR-01 initial — Nov30 | Nico, seed2468, actual Day1 liked gin → Day2 return; Scripted vs attempted Agent | Scripted accepts; Agent network-error uses authored accept; **0 accepted live replies**, 1 dispatch | Native lifecycle failure16ms; usage absent; **billing unknown**. $0.000672 reserved is not cost | Network-error, legal authored fallback; [initial trace](history-pair/HPAIR-01-attempt1.json) · [report](HISTORY-PAIR-2026-11-30.md) |
| HPAIR-01 approved correction — Nov30 | Same frozen Nico pair; original failure retained | Both accept gin/same ticket; Agent flavor wording differs; **1 accepted reply**, 1 dispatch | Native lifecycle interval2732ms (not direct HTTP); 336input/33output; **$0.0001068 token estimate** | No fallback/matched miss; [trace](history-pair/HPAIR-01-network-correction.json) · [report](HISTORY-PAIR-2026-11-30.md) |
| HPAIR-02 Ava — Nov30 | Seed8, actual Day1 liked water → Day2 suggest same water | **First decision differs:** Scripted hesitate→recall→accept; Agent immediately accept. Same final water ticket; **1 accepted reply**, 1 dispatch | Native lifecycle interval1915ms (not direct HTTP); 334input/29output; **$0.0001016 token estimate** | No fallback/matched miss; [trace](history-pair/HPAIR-02-ava-live.json) · [report](AVA-HISTORY-PAIR-2026-11-30.md) |
| Native smoke summary — Nov28 | Ask/explain6 calls + direct-suggestion4 calls, fresh Nico/Theo/Ava visits, no prior service history | **10 accepted replies**; integration branches/tickets exercised; not the matched history study | Recorded accepted latency1038–2331ms; **$0.001131 token estimate**; detailed per-request usage in local reports | Completed probes had no fallback; **one earlier network-error has unknown billing**, loader failure preceded dispatch. [Smoke details](#native-live-integration-smoke--november-28); raw sanitized reports remain ignored .tools/agent-live-report.json and .tools/agent-live-direct-report.json |
| **Total to date** | 14 provider dispatches: 11 smoke (10 accepted + 1 network-error), 2 HPAIR-01, 1 HPAIR-02 | **12 accepted replies**; 0 rejected model outputs; 0 matched-delay misses. Decision differed from authored baseline twice: HPAIR-02 (history case) and Theo in the Nov28 smoke (fresh visit) | **$0.0013394 known token estimate**, ≈0.07% of the $2.00 evaluation ceiling; well inside the $0.25 process reservation cap | 2 network-error dispatches with unknown billing; formal eight-trial suite (restriction / adversarial / live no-history ablation) not yet run |

Known reported-token cost estimates across these successful runs sum to **$0.0013394**, plus unknown billing for the retained failed network attempts. This is not an account/invoice total. Do not add reservation maxima to actual token estimates or silently treat unknown usage as zero. These four rows represent 12 accepted replies plus recorded failures; they do not establish full formal-suite completion or observed human benefit.

Log each attempt even if it times out or fails. Separate actual billing from token-based estimate and include the rate date/currency. If a trial cannot start, record unavailable and why, rather than omitting it. Do not discard bad generations or silently tune the prompt using comparison cases.

## Critical reflection — observed branch and creator scope decision

**Creator reflection, November30:** Agent really can make a different choice from the script ([HPAIR-02](AVA-HISTORY-PAIR-2026-11-30.md), `decisionChanged:true` in [the trace](history-pair/HPAIR-02-ava-live.json)). Scripted Ava hesitates and needs the player's explicit recall of the previously liked drink; Agent accepts immediately, so that captured automated branch bypasses the explicit memory-recall interaction. The creator interprets this as an interaction-design problem: a quicker Agent decision can remove the very moment where the player is meant to use memory. This is a critique of the playable opportunity, not an observation of a human's thoughts or proof that the model used history.

**Resulting creator direction:** select the conversational drink-discovery redesign for the proposed [scope lock, T19](../docs/status/PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection). The engine fixes a hidden target; dialogue supplies validated clues, including own verified-service memory; the player must interpret/guess and explicitly confirm. The Agent may express permitted clues but cannot solve the player's choice by accepting a different target. Protect the memory-use decision while cutting other additions.

The [design draft](../design/DRINK-DISCOVERY-SPEC.md) already existed on November28. HPAIR-02 did **not** cause its original creation: the November30 result directly motivates the creator's selection/refinement of that existing draft for scope lock. This redesign is planned, not implemented or instructor-approved; current runtime/trace still use recommendation/persuasion. No future benefit is established until implementation and retest. Larger formal cases, human next-choice observation and model-history ablation remain outstanding.

## Comparison evidence for the recording

Pick a real paired result. Show the verified previous event, filtered customer context, permitted response set, generated response, validation/fallback result, scripted response, and the next player choice. If the player did not use the extra expression, record that. Both modes can represent trust and returns; agent value must exceed mere presence of a memory variable. A replay proves the captured run, not current provider performance.

For timed comparisons use the matched-delay rule in Configuration Section 9; record actual delays/misses. Forced deterministic timeout tests are separate from real provider failures. Budget/latency safety can pass while the intended player contribution fails.

## Evidence required to mark complete

- [ ] Runnable agent and baseline with the same allowed knowledge/rules.
- [ ] Fixed settings, cases, scenario/delay seeds and request-cost reservation.
- [ ] Actual trial/failure/usage ledger and raw redacted traces.
- [ ] A human-readable paired interpretation with limitations.
- [ ] Creator decision to retain, constrain or simplify the agent, linked to the finding.
