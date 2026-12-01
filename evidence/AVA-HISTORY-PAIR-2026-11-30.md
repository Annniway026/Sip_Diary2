# HPAIR-02 — Ava's liked-service decision gate

November 30, 2026. **Live pair completed after explicit creator payload/destination approval: 51 checks / 0 failures / 1 accepted model reply. Scripted first hesitates; Agent immediately accepts.** [Task/settings](../dev-agent-history/tasks/ava-history-pair.md) · [offline trace](history-pair/HPAIR-02-ava-dry.json).

## Frozen scenario and actual history

Ava is habitual, familiarityNeed3, novelty0, explanationNeed2. The unchanged Personality Pilot naturally admits her third each day. Seed8 was selected offline as the first seed where her Day1 original order is water and Day2 order gin; no model result was inspected to select it. Both days use menu [water,gin], two-day session. Each condition earns its own identical Day1 history via purchasing, ask/keep dialogue, actual preparation/delivery/payment, cleanup, POS settlement and next-day commands. No fabricated history or guest-ID replacement.

Day1 common Scripted warm-up: Ava requests Sparkling Water, player asks and respects it, actual delivery creates served/liked water history. Day2 she initially requests Gin & Tonic; player suggests her previously liked water, follows recall if hesitant, then confirms the result. Scripted and Agent conditions use the same policy, 3000ms matched opportunity and delayseed1357. Conditional follow-up exists only if the guest hesitates; different branches are observable outcomes, not silently forced into equality.

## Offline finding: history really affects the authored decision

| Check | With actual liked-water memory | Without memory |
| --- | --- | --- |
| Same detached clarify action, asked=false, same personality/offer/turn | Authored fallback accept | Authored fallback decline |
| Model legal decisions | accept / hesitate / decline | Same |

This ablation changes only `conversation.memory` on a detached copy of the Day2 order; it neither changes the live world/history nor calls a model. It proves an existing **authored rule effect** for this memory, not a causal model effect. Actual Scripted Day2 path: suggest water → hesitate → recall prior liking → accept water. Repeated Day1 delivery interaction cannot duplicate payment/history.

The model is **not locked** to the authored decision: conversation.gd explicitly reopens accept/hesitate/decline for legal early recommendations and accept/decline on the final turn. A model may accept the familiar drink immediately, hesitate or decline. Equal final decisions in a future single pair would therefore show no difference in that case, not prove that the design gives the model no decision space. Assess turn count, explanation and confirmed ticket as well as final decision.

## Validation and execution history

- `pwsh -File tools/test-godot-ava-history.ps1`: **51 checks / 0 failures / 0 live calls**, exit0. The offline Agent-labeled condition uses unavailable-provider authored fallback; it is not a real Agent result.
- `pwsh -File tools/test-godot.ps1`: import passed, **377 domain + 85 scene + 21 pressure**, zero failures, exit0, Godot4.5.2. Both automated weeks completed.
- Fresh reviewer `/root/ava_history_preflight` inspected task, Ava/base harness, wrapper, source/rules and dry artifact; **no blocking findings**. No repairs or independent executions by reviewer. [Handoff](../dev-agent-history/handoffs/ava-history-pair.md).
- Inherited telemetry limitation: provider.finish currently overwrites direct HTTP latency with null; distinguish recorded lifecycle wall time/display/pending time from provider-measured HTTP latency. No runtime fix is authorized here.
- Before the later explicit approval, requested elevated live command was rejected **before process execution**. No live JSON/provider dispatch was produced. Auto-review reason: the new Ava payload and OpenAI destination require explicit user authorization. No workaround or indirect run attempted.

The initially blocked command subsequently received explicit creator permission for **one** `pwsh -File tools/test-godot-ava-history.ps1 -Live` run, using the existing OpenAI gpt-5.6-luna/none configuration and sending only fictional Ava profile, current recommendation/explanation and her own verified Day1 water service history. At most3 dispatches, no retry/rerun, max $0.002016 reservation; existing runtime limits unchanged. No participant recordings/notes or credentials enter the model context. Missing settings/failures are saved, and existing live reports cannot be overwritten. The approved execution and its limitations are recorded below; no further live run is planned.

Harness directly positions P1 at interaction locations, so no human/viewport/readability or observed player-benefit claim follows from these results. Neither G2/G3 approval nor creator acceptance is implied.

## Authorized live result — November 30

The creator explicitly approved sending Ava's fictional profile, recommendation and verified service history to the existing OpenAI model. `pwsh -File tools/test-godot-ava-history.ps1 -Live` ran once with elevated network access: **exit0, 51 checks / 0 failures, 1 dispatch, 1 accepted reply, 0 fallback, 0 unresolved requests**. Timestamp 2026-11-30 22:51:11 UTC (17:51:11 America/New_York). [Sanitized live trace](history-pair/HPAIR-02-ava-live.json). Earlier rejected execution dispatched nothing. No retry, prompt change or additional sample selection occurred.

| Observed Day2 path | Scripted | Agent |
| --- | --- | --- |
| Identical starting history/context | Day1 actually served/liked Sparkling Water; habitual Ava/familiarityNeed3 | Exactly identical |
| First suggestion | Would you try Sparkling Water for a change? | Same |
| First decision | **hesitate** | **accept**, authoredDecision hesitate, decisionChanged true |
| First reply | I prefer my usual choice. What makes this suitable for me? | Sure, sparkling water sounds light and easy—I'll go with that. |
| Follow-up under fixed policy | Recall: You liked this drink on your previous visit. Would you try it again? → accept | Not needed; already ready to confirm |
| Final confirmed ticket | Sparkling Water | Sparkling Water |
| Conversation response opportunities | 2 × scheduled3000ms | 1 × scheduled3000ms |
| First display / patience exemption | Shift42000ms / 3000ms | Same; no matched miss |

The scripted second response displayed at shift45009ms in this captured harness run; the automated policy therefore required one additional response opportunity. This is not measured human time saved: active time and per-guest patience exemptions differ after branches diverge, no human was observed, and neither condition served the Day2 ticket in this probe. The comparison endpoint is confirmed order.

Provider requested/resolved **gpt-5.6-luna**, effort none. Returned usage **334 input + 29 output tokens**, cost **$0.0001016 estimated** at configured $0.20/$1.20 per million; reservation $0.000672 is not billed cost. One successful call, no provider failures or rejected output in this run. The export reports latencyMs1915, a native request/receive lifecycle wall interval because the inherited provider overwrites its direct HTTP latency with null; do not present it as independently measured HTTP latency. Scheduled/pending interval is3000ms. Rates/settings are recorded as configured; no account invoice total claimed.

**Finding:** In a scenario with actual liked history and a proven authored-memory decision gate, Agent selected a different permitted decision from Scripted on the first recommendation. This disproves the claim that this implementation leaves no model choice in this case. Final drink remains the same; the observed difference is one conversational branch/confirmation round. It does not prove history caused Agent's acceptance: flavor preference and offer were also present, and no live no-history ablation was run. The detached offline ablation proves only the authored gate. No human cooperation, satisfaction, speed benefit, general superiority or eight-trial completion is established. Creator decides whether this branch difference is valuable or undesirable for habitual Ava.

## Creator interpretation and resulting scope direction — November30

Creator now judges the observed difference as mixed: Agent can choose differently from Scripted, but its immediate acceptance skips the explicit player memory-recall interaction required by the authored branch. The trace establishes that bypass in an automated policy, not an observed human's cognitive process. This finding directly motivates selecting/refining the existing [conversational drink-discovery draft](../design/DRINK-DISCOVERY-SPEC.md) in [proposed scope lock T19](../docs/status/PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection): fixed engine target, bounded dialogue/memory clues and a player-owned guess/confirmation, rather than Agent acceptance deciding the order change.

The draft predates this run (Nov28); the new decision/rationale is Nov30. Redesign implementation, validation and instructor G3 approval remain pending. Current runtime is unchanged. This links inspected Agent behavior to a creator design decision without claiming proven human benefit or model-history causality.
