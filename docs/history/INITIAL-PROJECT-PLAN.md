# SipDiary 2 — Initial Project Plan

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

**Native migration update · November 28, 2026:** The current target is pure Godot/GDScript with a pixel-art UI. The creator confirmed same-keyboard two-player and keyboard + P2 gamepad acceptance. [Native run/controls/tests](../../godot/README.md) and [migration evidence](../../evidence/GODOT-NATIVE-2026-11-28.md) supersede historical browser-only or engine-migration exclusions below. Physical-device and live model acceptance remain pending.

**November 28 P07 implementation (`p07-0.15.0`, export schema 16):** Agent customers now use a private local model adapter, constrained dialogue selection, strict reply validation, three-second fallback, stale-result rejection, personal patience suspension and enforced request/token/cost bounds. Scripted mode needs no credentials. [P07 setup, decisions and acceptance](../acceptance/P07-ACCEPTANCE.md). Automated mocked-provider and HTTP checks pass; live model/pricing preflight and human acceptance remain pending. This supersedes earlier “P07 not connected” descriptions below and does not imply instructor approval.

**November 27 P06 implementation:** Regular profiles, verified history, trust/return tables, legal recommendations and public diary are implemented in `p06-0.9.0`. [Acceptance and evidence](../acceptance/P06-ACCEPTANCE.md): 69 automated checks pass; browser UI smoke passes; creator relationship/readability acceptance pending. P07 customer-model integration remains planned. Existing work is preserved; this is not instructor gate approval.

## November 25, 2026 update: combined G2/G3 review

This file preserves the historical G1 plan and the P02–P04 notes. The current dated task plan and proposed scope lock now live in [PRODUCTION-TRACKER.md](../status/PRODUCTION-TRACKER.md), with [Risk Register](../status/RISK-REGISTER.md), [weekly PPP](../../production/PPP-2026-11-25.md), and [review/evidence index](../status/G2-G3-REVIEW.md). Historical statements below about unknown G2/G3 dates or all tasks being Planned are superseded by that update.

The supplied assignment sets the combined review on November 30, decisions by December 1, Alpha December 2, Beta December 4, and Gold recording December 5. It does not state the post cutoff time. The project plan becomes Final at instructor G3 approval, not when this draft is written. Existing P04 changes and this documentation update remain uncommitted; do not confuse working-tree status with the last push to course `main`.

Version: 0.1 · November 15, 2026  
Status: Initial plan for the two-player cooperative prototype  
Repository: https://github.com/Annniway026/Sip_Diary2  
Related documents: [Initial GDD](../gdd/INITIAL-GDD.md), [Initial Configuration Document](../gdd/INITIAL-CONFIGURATION.md)

## 1. Objective and baseline

Build a small local cooperative bar game in which two players complete a seven-day service cycle, then test whether bounded customer-agent responses add useful relationship discovery beyond scripted customers with the same memory rules.

This project has its own repository and scope. The earlier single-player SipDiary is a reference/candidate source of reviewed components. Its completion and test results are not completion evidence for this plan. The current cooperative materials are design documents; the implementation tasks below are planned, not completed.

The human creator owns delivery, design decisions, integration, participant contact, and approval. Development-assistance roles can help with critique, implementation, testing, and documentation, subject to human review.

**November 19 implementation note:** The creator authorized proceeding with the bounded P02 input spike while instructor feedback remains pending. P02 now has a runnable browser scaffold and automated checks. Keyboard acceptance passed per the creator and the [reviewed session log](../../evidence/P02-keyboard-test.md); physical gamepad acceptance remains pending. See [P02 acceptance and evidence](../acceptance/P02-ACCEPTANCE.md). This does not resolve P01 or record a G1 approval. The task table below preserves the original planning baseline.

## 2. Gate dates and course checkpoints

**November 19 P03 completion note:** The creator reported P03 testing passed. The browser scaffold implements a single shared order, direct/tray handoff, atomic recipe deduction, ownership markers, and one-time payment. All 16 automated checks pass. The [reviewed keyboard session](../../evidence/P03-keyboard-test.md) confirms P1 preparation/passing, P2 tray handling/delivery, consistent ownership, and one $12 payment. P03 is accepted for the keyboard path; physical gamepad testing remains pending. See [P03 acceptance](../acceptance/P03-ACCEPTANCE.md). P05–P12 remain planned; this note does not record instructor gate approval.

Dates below come from the supplied assignment unless explicitly marked open. No official G2/G3 dates were provided; do not treat relative work windows as course deadlines.

| Checkpoint | Date | Required evidence / action |
| --- | --- | --- |
| G1 pitch review | November 16, 2026 | 3–5 minute recording, deck, linked initial documents, scope, six-dimension risk profile, and decision request |
| G1 decision | By November 17, 2026 | Read Approve/Hold comment and record authorized scope or required correction |
| Braintrust replies | By Thursday, November 19, 2026 | Two specific replies to classmates with fewer than two replies; observe a moment before proposing its cause |
| Graded feedback | By November 23, 2026 | Record design implications separately from the gate decision |
| G2 | **OPEN DATE: confirm with course calendar/instructor** | Runnable cooperative slice, first measured evidence, task owners/acceptance/dependencies in Asana |
| G3 | **OPEN DATE: confirm with course calendar/instructor** | Revised scope/build, fuller risk register, and documented retain/simplify decision for customer generation |

**First scheduling action:** Confirm G2/G3 dates and available work hours at G1. This is a dependency for a calendar-complete plan. Do not promise the full study until those dates and participant availability support it.

## 3. Included prototype and cut order

Included: two simultaneous local players, one stable bar, a three-recipe starting menu, finite stock, planning and settlement, seven short shifts, visible clock and patience, three regulars, engine-managed service memory, a scripted/agent switch, fallback, and session logs.

Excluded: online networking, accounts, decoration, staff management, branching campaign, voice generation, complex liquid physics, and cross-week customer memory.

Cut extra variants/animation first, then dialogue variety, the third recipe, generic customer variety, and shift duration. Preserve two active players, at least two distinguishable recipes, returning customers, verified history, and the comparison switch. If those essentials cannot fit the confirmed schedule, request a Hold/re-scope.

## 4. First tasks through G2

Effort below is a preliminary estimate in **human working hours**, including review and integration. It is not agent runtime or a claim of actual progress. All tasks remain **Planned**. The creator is the accountable owner of every task until real collaborators accept assignments.

| ID | Task | Hours | Depends on | Acceptance criteria |
| --- | --- | ---: | --- | --- |
| P01 | Confirm gates, available hours, Section 5.2, and actual prior concepts | 1 | G1 feedback | Official dates recorded, missing reader fields identified, concept history confirmed |
| P02 | Create clean cooperative scaffold and input spike | 2 | G1 authorization | Two distinct input streams move/interact simultaneously on target machine |
| P03 | Implement order/object ownership and basic service | 4 | P02 | Both players can complete an order; conflicts cannot duplicate stock, objects, or payment |
| P04 | Add stock purchases, menu, ledger, and seven-day flow | 3 | P03 | A scripted week completes; purchases and rent reconcile with cash exactly |
| P05 | Add shift clock, queue, patience, pause, and overtime | 3 | P03 | Visible 20:00–00:00 clock; tested expiry/delivery tie, pause, closing, and overtime behavior |
| P06 | Add regular profiles, verified history, trust tables, and diary | 4 | P04, P05 | Earlier verified service changes a later legal response; no invented event enters memory |
| P07 | Implement bounded agent requests, validator, fallback, and caps | 3 | P06, provider preflight | Agent/scripted switch works; invalid/late replies fall back; no key appears in client/logs |
| P08 | Add usage logging and matched response-delay comparison | 2 | P07 | Capture seeds/build/prompt hashes, latency/tokens/cost, and equal scheduled response delays |
| P09 | Run two-player usability pilot and revise timing/controls | 2 | P04, P05, P06 | Both players contribute; collect wait/idle evidence and revise the largest bottleneck |
| P10 | Run initial agent/scripted comparison and summarize | 4 | P08, P09, consent/recruitment | Target four pairs with two conditions; report actual sample, counterbalance, failures, and raw decision counts |
| P11 | Prepare clean-checkout handoff and attribution review | 2 | P07, P09 | Tested setup guide, configuration/build versions, asset-source register, known limitations |
| P12 | Assemble G2 review package and scope decision | 1 | P10, P11 | Playable slice, measured budget, evidence summary, updated risks, next decision |
|  | **Estimated planned work** | **31** |  |  |
|  | **Integration/rework reserve** | **6** |  | Approximately 20% of planned work |
|  | **Initial capacity requirement** | **37** |  | Re-estimate after P02 and official gate confirmation |

P05 can follow basic service while economy work continues, but one human owner should avoid splitting attention across unfinished integration. P09 should begin before visual polish. Recruit pairs early after defining consent and duration; P10's estimate assumes scheduled attendance and roughly 40–50 minutes per pair plus brief analysis. If actual sessions run longer, use the reserve or reduce content before weakening the comparison.

## 5. Work sequence and scheduling rule

Use relative work windows until the official G2 date is known:

| Window | Planned emphasis | Decision at exit |
| --- | --- | --- |
| G1 through decision | Finish submission materials, inspect feedback, confirm dates | Approved slice or corrective work |
| First 3–7 authorized hours | P01–P03: hardware, scaffold, shared service | Continue only if two simultaneous players can act meaningfully |
| Next 10 hours | P04–P06: business loop, pressure, regular history | Simplify recipes/controls if the cooperative loop is unreadable |
| Next 7 hours | P07–P09: bounded agent, logging, pilot | Freeze controls/rules and decide whether generation is ready to compare |
| Final 7 planned hours | P10–P12: comparison, handoff, G2 evidence | Retain generation, revise it, or use authored customers |
| Reserve | 6 hours, protected for failures and integration | Spend against recorded problems; do not pre-fill with content |

The windows total the same 31 planned hours plus six reserve hours. Actual calendar placement depends on approved scope, G2 date, participant availability, and the creator's capacity. A shortfall triggers the cut order and explicit revision of acceptance targets.

## 6. G2 acceptance and evidence

- Two players on one machine can complete a shared seven-day run. Each can identify a consequential contribution.
- Clock, patience, stock, payment, rent, and overtime obey documented rules, including conflicting-input and deadline cases.
- Returning customers have verified histories; the customer agent cannot change world rules or inspect hidden future schedules.
- Scripted and agent conditions share memory/rules/UI and the matched-delay comparison protocol.
- A failed call or exhausted allowance continues through authored feedback. Record actual latency, tokens, cost, and fallback frequency.
- Present the initial playtest sample honestly. Four pairs is the target, not a guaranteed completed study. If recruitment fails, document the missing evidence and do not claim validation.
- Supply clean-checkout instructions, configuration/prompt versions, attribution status, known defects, and an updated scope decision.

## 7. Initial risks and dependencies

| Dimension | Rating / basis | Planned response and task |
| --- | --- | --- |
| IP / Concept | Medium: asset provenance and applicable generation/download terms incomplete | P11 verifies exact assets or replaces unresolved ones |
| Business / Audience | Medium: no supplied cooperative replay evidence | P09/P10 observe contribution, voluntary replay, and intended strategy change |
| Technology | High: simultaneous input and live customer integration unproven | P02 tests input first; P07 retains authored fallback and bounded responses |
| Team | High: one accountable human owns integration and evaluation | One task at a time, human review, six-hour reserve, content cuts |
| Genre / Mechanics | High: dialogue may conflict with rush pressure or leave one player idle | P09 measures bottlenecks before polish; shorten dialogue/simplify preparation |
| Timeline | High: G2/G3 dates and available hours unconfirmed | P01 resolves dates; re-estimate after P02; use cut order or Hold |

The High risks share a cause: simultaneous cooperation and customer generation add coupled work for one owner. A working authored cooperative slice comes before live generation. External dependencies are target input hardware, model/provider access and dated pricing, official gate dates, consented participant availability, and documented asset rights.

## 8. Asana transition after G1

After G1, transfer P01–P12 into Asana. Preserve task IDs and add the accountable owner, estimate, start/due dates, acceptance criteria, dependencies, and evidence links. Do not assign fictional team members or mark tasks complete based on assistant drafts.

Planned assistance coverage: design critique; gameplay implementation support; customer-agent integration support; QA/evaluation support; documentation/attribution support. These are role categories, not active agent assignments. The creator approves changes and owns final interpretation.

At G2/G3 expand the initial risk table into a full Risk Register with owner, likelihood/impact, trigger, mitigation, contingency, status, and evidence. Carry unresolved Hold conditions explicitly rather than hiding them as completed tasks.

## 9. Decision and contingencies

**Approve:** Authorize the bounded prototype work above, including live customer tests only after provider/configuration preflight and within $0.25 model cost per week/session.

**Hold:** Supply the requested correction first. Likely corrections include a functioning input/ownership spike, a smaller menu, a fully specified customer response contract, a fairer baseline, or a dated plan that fits actual capacity. Record the corrective artifact and request review before representing the scope as approved.

If generation adds no useful player benefit, keep the verified relationship system and ship authored customer responses for the prototype. The result is a documented design finding, not a reason to conceal comparison evidence.

## 10. Pending confirmations

1. Official G2/G3 dates and available working hours.
2. Actual two concepts explored before the selected direction.
3. Target input hardware and final recipe/pressure tuning.
4. Model/provider, actual rates, credential service, and latency pilot.
5. Participant availability and data-handling plan.
6. Section 5.2 document requirements and final asset provenance.

No Asana task creation, repository upload, recording publication, or gate approval is implied by this plan.

**November 21 P04 implementation:** Stock purchase drafts, two Ready confirmations, three recipes, active menu, cash ledger, receipts, and seven-day outcomes are implemented. The scripted week reconciles $100 opening cash + $210 sales - $56 purchases - $70 rent = $184 ending cash ($84 profit). All 21 automated checks pass. Human acceptance remains pending; see [P04 acceptance](../acceptance/P04-ACCEPTANCE.md). Planning and service closing are manual pending P05.

**November 25 creator acceptance:** P04 passed per creator report, with follow-up requests for random customer orders from the player-defined menu and a front-counter arrival marker. Both are implemented in p04-0.4.4; follow-up playtest pending. See [P04 acceptance](../acceptance/P04-ACCEPTANCE.md).
