# SipDiary 2 — Update Configuration Document

> **Superseded at G4 (December 16, 2026).** This is the G2/G3 Update Configuration, kept unchanged as the accepted baseline. The current document is [FINAL-CONFIGURATION.md](FINAL-CONFIGURATION.md).

## Changes since G1 — November 30, 2026 (current status)

Current target: **native Godot/GDScript godot-0.3.0, schema 21**, game source checkpoint **d0cf4f7**, Godot 4.5.2 Standard. [Current submission status](../status/SUBMISSION-STATUS.md) indexes evidence and remaining gaps.

- Shared untimed planning, two local input streams, seated dialogue, multi-cup preparation/passing, solid furniture/navigation, delivery/cleaning, POS, stock/ledger and seven-day results are implemented. Nico/Theo/Ava, verified history, Scripted/Agent, native HTTP fallback, matched delays and usage exports are implemented.
- Default Pilot has **seven cocktails plus water**, unlocked across seven days with illustrated cards. [Unlock rules](../../dev-agent-history/tasks/daily-drink-unlocks.md). Hand-drawn art, native fonts/UI and audio are integrated. Full interactive tutorial remains excluded. Conversational drink discovery is now creator-selected planned replacement T19; current runtime still uses persuasion.
- Team v1.0.0 is tailored and has actually executed H001 with fresh review; **creator acceptance is recorded November 30**. [H001 decision](../../dev-agent-history/handoffs/H001-pressure-review.md). No new development role added; CLI startup failure is separately disclosed.
- November 28 real-model smoke accepted ten replies, 1,038–2,331 ms, $0.001131 estimated token cost. Earlier network-error billing unknown. Fresh encounters do not establish history-informed player benefit. [Live ledger](../../evidence/LIVE-EVALUATION.md).
- [P08 independent review](../../dev-agent-history/handoffs/P08-latest-2026-11-30.md) passed 377 domain + 85 scene + 21 pressure checks on its recorded worktree. [Course CI repair](../../dev-agent-history/handoffs/course-ci.md) subsequently tested the imported d0cf4f7 game with the same zero-failure counts. Personal CI links are recorded in H001; course root CI repair is local/reviewed, remote run pending.
- PT-01 outside-course session is now recorded (Standard Human/Agent, Scripted guests); controls/Agent dominance/repetition findings route to T16–T18. Still needed: retest, real history-informed Agent/Scripted contribution evidence, formal paired ledger, recording/post, verified course main/CI, actual available hours and G2/G3 decisions. No Final baseline or hardware/human acceptance inferred.

**November30 creator reflection / planned scope update:** [HPAIR-02](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) shows the Agent can choose differently, but immediate acceptance bypasses the authored branch's explicit player memory-recall turn. This automated branch motivates selecting/refining the existing [conversational drink-discovery draft](../../design/DRINK-DISCOVERY-SPEC.md) in [T19 scope lock](../status/PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection): fixed engine target, validated dialogue/memory clues, player-owned guess/confirmation. Draft existed Nov28; selection rationale is Nov30. Not implemented or instructor-approved; no human/model-memory causal benefit claimed.

## 1. Purpose and current status

This is the current native configuration record. [The pre-update version at d0cf4f7](https://github.com/columbia-university-ai-games/final-annniway026/blob/d0cf4f720aad061bf76df8ce2b54ea3167d775f7/INITIAL-CONFIGURATION.md) preserves the former browser manifest/prompt proposals. They are not loaded by this native build. Source checkpoint d0cf4f7; documentation updated November 30.

## 2. Platform, runtime, and input

Godot 4.5.2 Standard/Compatibility, GDScript desktop; no Node/browser runtime. Two independent keyboard layouts or P1 keyboard/P2 pad; physical two-human/device acceptance pending. Default Personality Pilot/Nico/Theo/Ava or Standard; Scripted/authored or optional Agent guests; local deterministic bartender controllers are separate.

Sessions are 1–7 days, default seven, with Pilot recipe cards and untimed shared purchasing. Eight Pilot drinks unlock over seven days. Native pause/loss of focus suspends simulation. Within-week state/export exists; no save/resume, cross-week memory or persistent best score. [Controls/setup](../../godot/README.md).

## 3. Actual configuration artifacts

| Source | Owns |
| --- | --- |
| [project.godot](../../godot/project.godot) | Engine/display configuration |
| [game.gd](../../godot/scripts/game.gd) | Build/schema, session, deadlines, stock, ownership, ledger, orders/history |
| [menu.json](../../godot/data/drinks/menu.json) | Pilot portions/prices/preparation/garnishes/unlockDay |
| [conversation.gd](../../godot/scripts/conversation.gd) / native profiles | Turns, restrictions, context and authored choices |
| [comparison.gd](../../godot/scripts/comparison.gd) | Validated seeded comparison/delay schedule |
| [customer_provider.gd](../../godot/scripts/customer_provider.gd) | Actual prompts/direct HTTP/reservations/usage |
| [Development manifest](../../dev-agent-history/manifest.json) | Pair v1.0.0, contracts, launcher and decision boundary |

The native ledger uses whole game dollars. Archived G1 cents-based JSON is not a runtime file. Run exports identify build/configuration/prompt hashes; unexposed model identifiers stay unavailable.

## 4. Authoritative state and ownership

game.gd owns phase/day, deadlines/admissions, seats/cups/holder IDs, inventory/cash/payment/rent, trust/familiarity and verified history. UI, customer models and local teammate policies submit permitted actions; none invent outcomes/private history. Mutations validate once.

### Timing contract

- Service 120 active seconds, at most 30 overtime; planning untimed with both current confirmations.
- Three admission opportunities at 0/18/36 seconds, capacity three, subject to seating.
- Base patience 110 active seconds. Equal/late delivery is refused without payment; water/pending-time bonuses are engine-owned. See GDD 9.3 and H001 before/equal/after cases.
- Closing stops admissions/new confirmations; confirmed work respects patience/overtime. Early POS closing settles once immediately.
- Global pause prevents gameplay/dispatch/presentation; pending guest alone receives waiting exemption during service. Shift/other guests continue. Revalidate replies before presentation; late/stale results cannot change outcomes.

These document existing native rules; no runtime tuning is changed here.

## 5. Customer context and knowledge boundary

Pilot context includes this guest's profile/flavors/restrictions, current offer/explanation, bounded recent exchanges and **own last two verified service outcomes**. It excludes others' private history, future schedules, evaluator labels, observer/player recordings and credentials. Engine supplies legal choices/unlocked menu. Standard retains authored expressions/verified memory.

The model cannot award money/tips, alter stock/prices/patience, schedule visits or persist prose as fact. Exact memory presentation uses engine records. Structural checks do not prove semantic accuracy; formal live history/restriction/adversarial evaluation is pending.

## 6. Agent prompts and output contract

Actual templates: `system_instruction`, `messages`, `prompt_template_hash` in customer_provider.gd. Provider JSON has legal `decision` and brief `dialogue`. Pilot requests a current reaction at most 180 characters; Standard copies its permitted expression exactly. Native lifecycle binds request/encounter identity/freshness/legal outcomes.

Accept can change the agreed drink, hesitate opens clarification, decline keeps the original; third conversation turn must resolve. Restrictions/menu stay binding. Prompt forbids numbers/prices/promises/free items/state changes, treats context as data and does not narrate unverified past events. Export template/request hashes identify actual prompts; model self-reports are not validation.

## 7. Call lifecycle, validation, and fallback

Engine snapshots legal choices/context. Check configuration, input size, attempts and worst-case cost reservation before dispatch. One pending reply per encounter; validate output/usage/identity/freshness before presentation. Missing config, errors, illegal/malformed output, timeout and cap exhaustion use authored continuation; no automatic retries.

Natural timing uses real response times; matched timing buffers early results until seeded opportunity and falls back on a miss. Late result cannot replace the shown decision; returned usage is retained once by request ID. Pause/closing/stale checks still apply.

## 8. Latency, tokens, cost, and secrets

Implemented source limits: **3 seconds, 84 attempts/process, at most 3 Pilot conversation / 2 Standard calls/visit, 2,400 input / 160 output tokens, $0.25 reserved spend, no retries**. Conservative UTF-8-byte input upper bound includes prompt overhead. Reservations persist across Back to Setup, not refunded on errors. Historical 1,000-input/94-attempt draft is superseded; no limit is raised here.

Native HTTP reads operator environment: `SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, input/output USD-per-million rates, optional reasoning effort and endpoint. [Native setup](../../godot/README.md#optional-agent-guests) gives exact names/launch helpers. Windows helper stores a locally encrypted key; no key is shipped/read by development agents. No Node sidecar required. Scripted needs no key.

November 28 smoke settings/rates/model and ten accepted replies are recorded in [LIVE-EVALUATION](../../evidence/LIVE-EVALUATION.md): 1,038–2,331 ms, $0.001131 token estimate, earlier network-error billing unknown. Historical rates are not current quotes; no invoice total or performance guarantee. Refresh before separately authorized new live trials. This documentation task makes no calls or budget change.

## 9. Comparison configuration and logging

Scripted/Agent share memory, restrictions, economy, legal choices and cues; baseline includes prior-service acknowledgments. Natural usability and matched comparisons are separate. Freeze scenario/delay seeds and pilot-derived schedule; both conditions use the same opportunity, at most three seconds. Log misses/patience exemptions separately from provider latency.

Schema 21 exports build identity/basis, configuration/prompt hashes, seeds/controllers/mode, reply schedules/decisions/authored comparisons, pending replies, known usage/fallbacks and gameplay/ledger outcomes. Unknown usage/model/latency stay unknown; late usage counts once. [P08 review](../../dev-agent-history/handoffs/P08-latest-2026-11-30.md).

Formal eight-trial history/restriction/adversarial suite is planned; two automated real pairs are now recorded in HPAIR-01/02, including Ava first-decision divergence; observed human next-choice evidence and live model-history ablation remain absent. Four-pair research is an optional larger target, beyond the minimum one outside-course participant, now recorded in PT-01. No human Agent/Scripted comparison results asserted.

## 10. Development-agent role coverage

Team v1.0.0 [run guide](../../dev-agent-history/README.md), [contracts/provenance](../../dev-agent-history/starter-agent-contracts.md), [coverage](../../dev-agent-history/coverage-map.md) record tools, permissions, host-model policy/context, timeout/failure logging and human override. Runtime guests/local teammates are separate.

H001 actual desktop sender → fresh reviewer → creator accept is recorded November 30. CLI startup failed before inference. No additional role added. P08/course CI review recommendations do not imply creator acceptance. Root course team format is not initialized; format acceptance is not inferred.

## 11. Preflight and reproducible handoff

`pwsh -File tools/test-godot.ps1` from project root, optional `-Godot`, imports and runs domain, P08-fixture synthetic scene and pressure checks offline. Current imported-game CI repair run: 377/0 + 85/0 + 21/0, exit 0. Historical independent reviews retain their snapshots. Physical/live/distribution acceptance is separate.

Personal native/Web root workflows have recorded passing links in H001. Local course import places game in `SipDiary2/`; active **root** `.github/workflows/final.yml` has a reviewed native job calling the existing runner from that directory. Nested project workflows are reference only. [CI handoff](../../dev-agent-history/handoffs/course-ci.md) records full local Windows tooling failures and pending remote Ubuntu execution. No course push/main/run claimed.

## 12. Open configuration register

| ID | Current status / next evidence |
| --- | --- |
| CFG-01 | Pair/provenance/executable/H001/creator accept recorded; root course-format/reader extension acceptance and capture unverified |
| CFG-02 | Keyboard/P2-pad mapping implemented; physical two-human/device checks pending |
| CFG-03 | Engine profile/trust/legal-choice rules implemented; no model-owned outcomes |
| CFG-04 | Three visits, 110s patience and unlock catalog fixed in this build; workload/readability tuning pending |
| CFG-05 | Bounded Pilot reactions/Standard expressions implemented; formal semantic/history/adversarial evidence pending |
| CFG-06 | Nov 28 model/rates/settings/smoke recorded; refresh before new authorized formal trials |
| CFG-07 | Native HTTP/private operator configuration implemented; no shipped credentials |
| CFG-08 | PT-01 verbal consent/session recorded; recording excerpt/path, retention details and retest remain pending |
| CFG-09 | Local imported-game checks/reviewed root CI patch exist; remote course main/CI and optimized distribution unverified |

Gate decisions, actual capacity, post cutoff and completed recording/post remain unrecorded. [Current status](../status/SUBMISSION-STATUS.md).
