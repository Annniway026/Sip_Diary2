# SipDiary 2 — Production Tracker and Proposed Scope Lock

**Godot migration · November 28, 2026:** The creator confirmed pure Godot/GDScript and primary two-human keyboard / keyboard+gamepad acceptance. Native `godot-0.1.0` implements the seven-day loop, pixel UI, ownership/preparation/dining/POS/economy, customer dialogue/history, local agents, native HTTP fallback and export. [Native build/run/tests](godot/README.md) · [Evidence](evidence/GODOT-NATIVE-2026-11-28.md) · [G01–G15 matrix and stages](GODOT-MIGRATION.md). This supersedes historical engine/art-pipeline exclusions. Automated and rendering checks are recorded; physical devices, human seven-day play, live model acceptance and a production-template Gold release remain pending. No course-gate approval is inferred.


**November 28 dialogue pilot (`p07-0.17.0`, export schema 18):** Three daily returning personalities now support two-option turns, bounded model decisions/generated reactions, explicit order agreement and verified outcome recall. Scripted fallback remains available. [Rules and validation](P07-DIALOGUE-PILOT.md). Live model/human acceptance remains pending.

**November 28 P07 implementation (`p07-0.15.0`, export schema 16):** Agent customers now use a private local model adapter, constrained dialogue selection, strict reply validation, three-second fallback, stale-result rejection, personal patience suspension and enforced request/token/cost bounds. Scripted mode needs no credentials. [P07 setup, decisions and acceptance](P07-ACCEPTANCE.md). Automated mocked-provider and HTTP checks pass; live model/pricing preflight and human acceptance remain pending. This supersedes earlier “P07 not connected” descriptions below and does not imply instructor approval.

**November 27 grid/POS revision (`p06-0.14.0`):** Widened the island into seven grid cells: four upper seats, two right seats and bottom-right POS. The nearby operator opens an in-game panel with live inventory, current-menu editing for new arrivals and immediate End Shift settlement. Existing orders retain their recipes; dirty cups persist after closing. Map `bar-grid-pos-v1`, schema 15, player policy v8; 97 tests pass. [Current rules and evidence](P06-POS-ACCEPTANCE.md).


**November 27 complimentary-water update (`p06-0.13.0`):** Added WATER TAP beside SINK and spare glasses. At ≤50% patience, a complimentary water serving restores 20 actual waiting seconds once per visit. It is separate from formal drink preparation/payment/familiarity. All used water and drink cups must be washed before the seat reopens. Map v3, schema 14, player policy v7; 92 tests pass. [Rules and evidence](P06-WATER-ACCEPTANCE.md).


**November 27 island-layout revision (`p06-0.12.0`):** Upper Dining Area / lower Shared Work Area replaces left/right rooms. Two bar seats on the upper/right island edges provide service from inside the work area; three perimeter tables require leaving it. Guests reserve bar seats first at arrival, then overflow to tables, and order at their seats. Unified seat states: Empty → Occupied → Eating → Dirty → Clean. Map `island-dining-v2`, schema 13, player policy v6; three daily guests remain. [Current rules and acceptance](P06-ISLAND-ACCEPTANCE.md) supersede the prior dining-room layout below.


**November 27 dining-room development update (`p06-0.11.0`):** Creator requested a larger dining map, self-selected seating, memory-based table delivery and dirty-cup collection/washing. Current default is **three customers per day**, two tables and a 1440×720 floor. Multiple active orders/cups can coexist. Seats remain unavailable until the cup is collected and washed at SINK; neglected dirty state persists across days. Export schema 12; player policy `local-service-agent-v5`; customer-model integration remains future P07 work. [Rules, acceptance and evidence](P06-DINING-ACCEPTANCE.md) supersede older eight-arrival, single-active-order and counter-delivery runtime descriptions below. Workload, route length and human readability still need creator playtesting.


Updated November 27, 2026 (P06 implementation status); other planning fields retain the November 25 baseline. Plan status: **Update / proposed G3 baseline**. Instructor G3 decision, final-repository revision, post cutoff, available working hours, and actual external tracker URL are pending. This file supplies the task fields for transfer to Asana/Notion; it is not evidence that those external tracker records exist.

All accountable owners are the creator. Role names identify the responsibility; proposed assistant execution does not transfer accountability. Current P04 work is dirty/uncommitted over `90fdd1f`; P02/P03 are historical keyboard acceptances. Existing work in progress is preserved, not reset.

## Baseline record

| Field | Current value |
| --- | --- |
| Experience | Two people coordinate shared service under visible clock/patience pressure and use a regular's verified service history in a later recommendation |
| Included | One browser bar, two keyboard layouts, two active cocktail/water options minimum, purchasing/stock, shared ownership and ledger, compressed seven-day result, two recurring regulars minimum, bounded in-game customer agent, scripted comparison, fallback, logs |
| Proposed reduction from G1 | Two regulars minimum instead of three; third recipe remains only if already stable. Four-pair study is an aspiration, not a pre-G2 requirement; one external participant is mandatory |
| Excluded | Engine migration, online play, new art/music pipeline, decoration, staff, voice, campaign, free-text world editing, save/resume and cross-week relationships |
| Protected feature | A customer's permitted response references actual prior service and gives the two players usable information for a next decision; compare to authored memory acknowledgments |
| Approval | Pending. No proposed reduction is represented as approved; record instructor scope decision and any conditions |
| Final baseline on G3 approval | Record decision issue URL, date, scope revision, build/config revision, accepted exclusions, and approved fallbacks here |

## Tasks through Gold

Due dates are proposed working dates in America/New_York. Recording/post work must move earlier if the actual cutoff requires it. No PR or test result is claimed where the evidence cell says pending.

| ID | Outcome / owner role | Due | Hours estimate | Dependencies | Acceptance criteria | Status / PR or test evidence |
| --- | --- | --- | ---: | --- | --- | --- |
| T01 | Course repo/cutoff/capacity — Producer, Publishing | Nov 26 | 1 | Course access | Confirm official final repo, post cutoff, remaining hours, tracker URL; preserve separate cooperative history | Pending; repository lookup 404 |
| T02 | Pressure slice — Tech Lead | Nov 26 | 4 | P04 | Clock, queue, patience, pause, expiry/delivery tie and closing/overtime pass deterministic checks; both players see urgency | Implemented in [P05](P05-ACCEPTANCE.md). Automated and browser smoke checks complete. Two-player tuning acceptance pending. |
| T03 | Regular history and legal responses — Design/Tech Lead | Nov 27 | 3 | T02 | Two regulars recur, only verified events enter memory, restrictions/trust rules are explicit and tested | Implemented in [P06](P06-ACCEPTANCE.md), three regulars. 69 automated checks pass; browser UI smoke passes. Creator relationship/readability acceptance pending. |
| T04 | Customer agent and authored baseline — Tech Lead | Nov 27 | 4 | T03, provider preflight | Actual customer-agent call participates in loop; validate reply/knowledge/staleness; scripted switch and timeout/cost fallback work | Pending; [configuration](INITIAL-CONFIGURATION.md) |
| T05 | Adapt actual starter agents — Tech Lead, QA | Nov 26 | 2 | Locate midterm artifacts | Two executable configurations/manifests with tailored contexts/tools/write limits; at least one executable extension artifact identified | Pending; [contracts](agent-team/starter-agent-contracts.md) |
| T06 | Publish deterministic PR checks — QA/Publishing | Nov 27 | 1 | T01 | Every PR triggers test workflow; store passing run/PR URL and exact SHA | Local workflow prepared, remote run pending |
| T07 | Execute routed handoff — Tech Lead to independent QA | Nov 28 | 1 | T02, T05 | Actual sender/recipient outputs, reproducible review result, evidence links and creator decision | [H001](agent-team/handoffs/H001-pressure-review.md) is an unexecuted scaffold |
| T08 | External playtest — Design Lead/BI | Nov 28 | 2 | T04, consent/recruitment | At least one non-course player uses agent-integrated loop; record actions first, version, coaching, finding/change or open question | [Log](evidence/INITIAL-PLAYTEST-LOG.md) pending |
| T09 | Budgeted live evaluation — QA/BI | Nov 28 | 1 | T04 | Up to eight agent trials plus matched scripted cases; log all attempts/failures, outcomes, tokens, actual cost and trace comparison | [Evaluation](evidence/LIVE-EVALUATION.md) planned, not run |
| T10 | G2/G3 capture/post package — Producer/Publishing | Nov 29 target | 2 | T01, T06–T09 | 3–5 minute played recording, correct main revision, README index, risks/PPP/scope and separate decision requests | Pending; adjust to actual post cutoff |
| T11 | Three Braintrust replies — Creator/Design | Nov 30 | 1 | Classmate posts | Three eligible posts, each with a specific recording/file observation and one GitHub claim checked; leave tools unrun | Pending; no messages sent |
| T12 | Act on G2/G3 decisions — Producer | Dec 1 | 1 | Instructor issue | Record both decisions; address Hold and reply if required; identify approved baseline | Pending |
| T13 | Alpha integration/fixes — Tech Lead/QA | Dec 2 | 2 | T12 | Meet Alpha checklist below against agreed scope, with no blocking invariant failure | Pending |
| T14 | Beta content lock/retest — Design/QA | Dec 4 | 2 | T13 | Meet Beta checklist; replay external finding and fallback cases; content locked | Pending |
| T15 | Gold capture/archive — Publishing/QA | Dec 5 | 2 | T14 | Meet Gold checklist, pin release candidate, verify accessible links and record actual played build | Pending |
|  | **Planned remaining work** |  | **29** |  | Preliminary estimate, not confirmed capacity |  |
|  | **Protected integration/rework reserve** |  | **6** |  | Total capacity requirement: **35 human hours** |  |

The pre-review path T01–T10 totals 21 hours, before reserve. Recruit the external player while T02–T04 progress, but do not run an unconsented session. T01 and T05 can proceed without completed customer integration. If actual capacity cannot cover the essential path plus repair/capture, narrow scope and request an explicit Hold/correction. A table is not evidence of feasibility without available hours.

## Milestone acceptance

| Milestone | Acceptance check | Required evidence |
| --- | --- | --- |
| Alpha — Dec 2 | A clean start reaches service, repeated regular encounter, daily settlement, and weekly result under agreed scope; both players contribute; agent and baseline modes work; no duplicate stock/payment/rent; timeout and budget limits continue safely | Identified build/config, CI run, one integrated trace, known defects and any decision conditions |
| Beta — Dec 4 | Agreed recipes/regulars/text/controls complete and locked; all protected loops present; external finding retested; context-leak, stale reply, provider error, cost cap, pause and expiry cases pass; no release-blocking defect | Test/CI links, before/after external observation, live ledger with failures, locked content list |
| Gold recording — Dec 5 | Identified candidate runs from clean checkout; same build is played in recording; links, settings, attribution and instructions match; fallback behavior verified; unresolved issues disclosed | Revision/config/prompt IDs, final CI and smoke evidence, recording URL, archive/release checklist |

Gold here is the assignment's capture milestone; it does not substitute for instructor G4 release approval.

## Fallbacks with triggers and actions

| ID | Trigger / decision point | Concrete action | Protected boundary / status |
| --- | --- | --- | --- |
| F01 | Physical gamepad acceptance still missing at Nov 27 integration freeze | Use two tested keyboard layouts for capture/release candidate; label gamepad experimental or remove it from promised support | Preserve two simultaneous players; creator must accept control-scope change |
| F02 | Pressure implementation has unresolved expiry/double-charge failures at Nov 27 | Reduce simultaneous queue to one active order plus one waiting customer and fix deadline logic before adding content | Preserve visible clock and individual patience; test reduced queue and record scope change |
| F03 | More than two regulars or a third recipe jeopardize protected path at Nov 27 | Retain two recurring regulars and two distinguishable recipes, including an alcohol-free option | Keep history-informed choice; reduced content is a proposal requiring appropriate approval |
| F04 | Reply invalid/stale, provider error, or three-second deadline reached | Show an authored legal response for that encounter, ignore late reply, log cause; do not mutate rules/history from rejected prose | Runtime fallback implementation/test pending |
| F05 | Next call would exceed attempt/token/session cost limit, or provider access is unavailable | Stop dispatch, continue authored mode, flag technical status and log all attempts | Do not count fallback play as live agent evidence |
| F06 | Unsupported memory claim in adversarial suite before review/Beta | Block free prose, restrict expression to validated event slots, rerun cases and preserve failed trace | If this removes claimed agent value, request revised scope/Hold; do not claim scripting satisfies the contribution test |
| F07 | Four-pair aspiration cannot be scheduled by Nov 28 | Run one consented external participant with creator as teammate; disclose small sample and no causal/generalized conclusion | Course minimum is still one outside-course player; creator-only tests do not replace it |
| F08 | No external participant or no live-agent evidence by capture cutoff | Mark evidence missing, contact instructor/request correction/Hold, reschedule capture as allowed | Never fabricate consent, observations, traces, or runs |
| F09 | Course repository inaccessible at actual post cutoff | Preserve local revision and diagnostic, seek course access/help; personal repo may be a disclosed backup only if permitted | Does not satisfy required final-repository submission automatically |
| F10 | No safe integrated candidate at Beta or any release-blocking accounting/knowledge defect remains | Stop content additions, spend reserve on fixes, use the last verified scoped slice only with recorded scope approval; request Hold if essential experience is lost | No silent removal of in-game agent or cooperation |

## Baseline changes and tracker adoption

Record each later change with date, trigger/evidence, impact on time/quality/agent contribution, creator decision, and instructor approval when a gate commitment changes. The instructor's G3 decision makes the accepted plan Final; Update GDD/configuration remain Update until G4. Add the actual Asana/Notion tracker link after creating/adopting it, keep these task IDs, and link PR/CI/test evidence back to tasks.

Weekly coordination: [PPP for week of November 23](production/PPP-2026-11-25.md). Detailed risks: [RISK-REGISTER.md](RISK-REGISTER.md).
