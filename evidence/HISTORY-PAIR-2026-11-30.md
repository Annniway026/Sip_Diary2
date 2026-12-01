# HPAIR-01 — two-day returning-customer paired trial

Date: November 30, 2026 (America/New_York). **Status: explicit creator-approved network correction completed successfully: 42 checks / 0 failures / 1 accepted model reply. Initial network failure retained separately.** No failed attempt is omitted and no fallback is counted as model success.

## Frozen design

Nico, Personality Pilot, scenario seed 2468, two days, starter menu Sparkling Water/Gin & Tonic both days. Each condition separately earns identical Day 1 history through actual purchasing, dialogue, preparation, delivery, payment, cleanup, POS settlement and next-day commands. Day 1 is a **common Scripted warm-up**, not an Agent response. Day 2 is Scripted first, Agent second, each run once. Matched display delay 3000ms; delay seed 1357; same initial permitted history/context and suggest/clarify automation policy. No random sampling or history insertion to force a favorable result.

Harness directly positions P1 at stations; this tests native rules/model integration, not human input skill, viewport readability or player benefit. Runtime source remains godot-0.3.0/schema 21 at game checkpoint d0cf4f7; the added harness/dirty documentation change the exported source/build hash. Exact build/config/prompt hashes and contexts are in the [sanitized trace](history-pair/HPAIR-01-attempt1.json). [Task/budget](../dev-agent-history/tasks/history-pair.md).

## Approved network correction — observed result

After the initial approval rejection, the creator explicitly authorized one network rerun in chat. `pwsh -File tools/test-godot-history-pair.ps1 -Live -NetworkRerun` ran once with network permission: **exit 0; 42 checks / 0 failures; 1 dispatch; 1 accepted model reply; 0 unresolved requests**. Report timestamp 2026-11-30 22:38:13 UTC (17:38:13 America/New_York). [Sanitized correction trace](history-pair/HPAIR-01-network-correction.json). The scenario, seed, prompts, Day 1 common warm-up and Day 2 choice policy were unchanged. Both histories and initial permitted contexts match exactly.

| Day 2 result | Scripted | Agent |
| --- | --- | --- |
| Visible reply | “That sounds interesting. Let me try it!” | “Sure, that sounds right up my alley—crisp, sparkling, and nicely botanical.” |
| Decision | accept | accept; authoredDecision accept; decisionChanged false |
| Confirmed next automated ticket | Gin & Tonic | Gin & Tonic |
| Scheduled display / patience exemption | 6000ms / 3000ms | Same; no matched-delay miss |
| Real provider latency | No provider call | 2732ms |
| Model / validation | Authored | Requested/resolved gpt-5.6-luna; accepted |
| Usage / estimated cost | Zero | 336 input + 33 output tokens; $0.0001068 estimate at configured rates |

Across both attempts: **2 total dispatches**, $0.001344 total reserved maximum. Known token-estimated spend is $0.0001068 for the successful request; initial network-error billing remains unknown. Neither reservations nor estimates are an invoice total. The correction had no fallback/rejection; the earlier failed attempt remains part of the ledger.

**Contribution finding:** this is a successful technical paired result with actual own service history, not a behavioral improvement result. Agent adds a more specific current flavor reaction, while Scripted reaches the same legal decision/ticket. The generated line does not explicitly recall Day 1; exact history is supplied by the separate engine memory presentation in both conditions. The current prompt asks for present reactions and prohibits narrating past events. The run therefore does not demonstrate that history caused the reply/decision, or that a player used it. No history ablation, human next action or wider effect is inferred. This is useful negative/limited evidence for scope: retain the bounded prototype pending creator interpretation; do not claim the agent outperformed the baseline.

The sections below preserve the initial failed attempt and original approval boundary as historical evidence. The later explicit approval and result above supersede their pending status. No additional live run is planned.

## Initial observed pair — network failure retained

| Evidence | Scripted | Agent attempt 1 |
| --- | --- | --- |
| Day 1 | Nico accepts Gin & Tonic, actually delivered/paid at service second 3; outcome served/liked, trust 1→2, familiarity 0→1 | Identical common Scripted warm-up and engine outcome |
| Verified Day 2 context | Own day 1 Gin & Tonic / served / liked | Exactly identical; no other-customer private history |
| Return memory | Engine: “On day 1, you served me Gin & Tonic. I liked it.” | Same engine memory; this alone is not generated expression |
| Current request/offer | Original Sparkling Water; suggest Gin & Tonic | Same |
| Allowed decisions | accept, hesitate, decline | Same |
| Reply displayed | “That sounds interesting. Let me try it!” | Same text from authored fallback, **not a real model reply** |
| Decision/next automated action | accept; confirm Gin & Tonic ticket | fallback accept; same confirmation |
| Display opportunity / patience exemption | Service second 6 / 3000ms | Same |
| Provider result | No calls | One dispatch, network-error at 16ms; 0 accepted replies |
| Usage/cost | Zero | Usage absent, resolved model unknown, billing unknown. $0.000672 is reserved maximum for the attempt, **not measured cost** |

Provider requested `gpt-5.6-luna`, reasoning none, JSON mode, 160 output cap; configured input/output rates $0.20/$1.20 per million. [Official model page](https://developers.openai.com/api/docs/models/gpt-5.6-luna) was checked November 30 for those rates. Provider/runtime retain 3s deadline, 2400-input/160-output limits, no automatic retries and existing $0.25 process reservation guard. This task narrows the total to three dispatches / $0.002016 maximum reservation, not a budget increase.

## What this supports

Actual service history reaches the same returning customer's permitted context; both conditions begin with identical history, offer and scheduled opportunity. Repeated Day 1 interaction cannot duplicate payment/history. The failure path preserves a legal order and a record of why fallback occurred.

**Initial attempt limitation:** no accepted model response existed in that failed attempt. See the approved correction above for its accepted reply and still-limited contribution finding. The identical decision/text is fallback behavior, not evidence that a working model is equivalent to Scripted. Even a future generated response with history would not alone prove that history caused its choice; that would need an ablation or further cases. No observed human next action was captured. The larger eight-trial history/restriction/adversarial suite remains incomplete.

## Commands, failures and approval boundary

- Offline harness final: `pwsh -File tools/test-godot-history-pair.ps1`: **41 checks / 0 failures / 0 live calls**. [Summary](history-pair/HPAIR-01-dry-summary.json). Earlier offline harness defects were corrected before live: catalog garnish ID, seating wait, paid status and export method; no runtime rule changed.
- Initial live: `pwsh -File tools/test-godot-history-pair.ps1 -Live`: **42 checks / 1 failure / 1 dispatch**, exit 1. The original harness required an accepted live reply; the failure was “at least one genuine Agent reply accepted.” Raw outcome/trace is retained unchanged. Corrected harness distinguishes capture completion from accepted-live contribution and saves missing/config-mismatch preflight failures.
- Fresh independent reviewer first requested revise for preflight failure saving and capture/success distinction; source re-review found no blocking findings after correction. [Handoff](../dev-agent-history/handoffs/history-pair.md). Independent review does not establish a live result.
- One explicit network correction was requested with unchanged scenario, separate output, at most **two further dispatches** (combined original three-call cap). Automatic approval rejected it before execution because it would send project-derived conversation/history to an external model and requires explicit approval of the corrective rerun and egress. No request was sent by that rejected command; no workaround used.

At the initial block, creator approval was needed for `pwsh -File tools/test-godot-history-pair.ps1 -Live -NetworkRerun`, sending only the fictional guest profile, current offer/explanation, permitted choices and own verified Day 1 service history through the existing configured OpenAI endpoint/model. No credentials or participant recordings/notes are included in model context. Existing failed report cannot be overwritten; all returned usage/failures remain recorded. The creator later granted that one correction, whose result is recorded above. No further rerun or prompt tuning is part of this task.
