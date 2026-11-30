# SipDiary 2 — Production Tracker and Proposed Scope Lock

## November 30, 2026 progress

The native Godot First Playable runs through seven shifts and a weekly result. The current working build is `godot-0.3.0`, export schema 21, based on local HEAD `115e958` with uncommitted game, asset and test changes. The plan remains an Update / proposed G3 baseline. The creator and instructor decisions are pending.

| Area | Status and evidence |
| --- | --- |
| Daily drink progression | Implemented in the default Personality Pilot. Day 1 introduces Sparkling Water and Gin & Tonic; Days 2–7 add Daiquiri, Margarita, Negroni, Espresso Martini, Old Fashioned and Mojito in that order. Illustrated cards appear before planning. The menu and ingredient selector respect the unlock day. Standard retains its original flow. [Rules and schedule](agent-team/tasks/daily-drink-unlocks.md) |
| Presentation | Single-player art sources were brought into the repo. The current bar uses integrated hand-drawn art and character sprites. Contextual ingredient hints, compact dialogue, visible patience strips and Noto Sans SC are in the native scene. The scoped art and UI reviews reported no remaining blockers. Creator visual acceptance is pending. [Art review](agent-team/handoffs/art-integration-review.md) · [UI review](agent-team/handoffs/UI-cleanup-review.md) · [Typography review](agent-team/handoffs/UI-typography-review.md) |
| Audio | The single-player music track and five recordings are integrated alongside procedural sound cues. Music and effects can be toggled separately. Listening acceptance on physical hardware and distribution attribution evidence are pending. [Audio behavior](godot/README.md#audio) · [Credits](godot/assets/audio/CREDITS.md) |
| P08 comparison and telemetry | Latest-worktree independent review found no blocking P08 issue and reproduced 377 domain, 85 synthetic scene and 21 pressure checks with zero failures. Both automated seven-day runs completed. Creator acceptance, live matched trials and physical input acceptance are pending. [Latest independent verification](agent-team/handoffs/P08-latest-2026-11-30.md) |
| Live guest integration | November 28 exploratory smoke accepted 10 real responses in fresh encounters. The formal matched evaluation with verified service history is pending. [Live evaluation ledger](evidence/LIVE-EVALUATION.md) |
| First Playable acceptance | P09 two-human usability, the outside-course session, and physical keyboard/gamepad checks have no completed evidence record. P10 paired comparison follows the usability pilot. [External playtest log](evidence/INITIAL-PLAYTEST-LOG.md) |

## Earlier development checkpoints

**Godot migration · November 28, 2026:** The creator confirmed pure Godot/GDScript and primary two-human keyboard / keyboard+gamepad acceptance. Native `godot-0.1.0` implements the seven-day loop, pixel UI, ownership/preparation/dining/POS/economy, customer dialogue/history, local agents, native HTTP fallback and export. [Native build/run/tests](godot/README.md) · [Evidence](evidence/GODOT-NATIVE-2026-11-28.md) · [G01–G15 matrix and stages](GODOT-MIGRATION.md). This supersedes historical engine/art-pipeline exclusions. Automated and rendering checks are recorded; physical devices, human seven-day play, live model acceptance and a production-template Gold release remain pending. No course-gate approval is inferred.


**November 28 dialogue pilot (`p07-0.17.0`, export schema 18):** Three daily returning personalities now support two-option turns, bounded model decisions/generated reactions, explicit order agreement and verified outcome recall. Scripted fallback remains available. [Rules and validation](P07-DIALOGUE-PILOT.md). Live model/human acceptance remains pending.

**November 28 P07 implementation (`p07-0.15.0`, export schema 16):** Agent customers now use a private local model adapter, constrained dialogue selection, strict reply validation, three-second fallback, stale-result rejection, personal patience suspension and enforced request/token/cost bounds. Scripted mode needs no credentials. [P07 setup, decisions and acceptance](P07-ACCEPTANCE.md). Automated mocked-provider and HTTP checks pass; live model/pricing preflight and human acceptance remain pending. This supersedes earlier “P07 not connected” descriptions below and does not imply instructor approval.

**November 27 grid/POS revision (`p06-0.14.0`):** Widened the island into seven grid cells: four upper seats, two right seats and bottom-right POS. The nearby operator opens an in-game panel with live inventory, current-menu editing for new arrivals and immediate End Shift settlement. Existing orders retain their recipes; dirty cups persist after closing. Map `bar-grid-pos-v1`, schema 15, player policy v8; 97 tests pass. [Current rules and evidence](P06-POS-ACCEPTANCE.md).


**November 27 complimentary-water update (`p06-0.13.0`):** Added WATER TAP beside SINK and spare glasses. At ≤50% patience, a complimentary water serving restores 20 actual waiting seconds once per visit. It is separate from formal drink preparation/payment/familiarity. All used water and drink cups must be washed before the seat reopens. Map v3, schema 14, player policy v7; 92 tests pass. [Rules and evidence](P06-WATER-ACCEPTANCE.md).


**November 27 island-layout revision (`p06-0.12.0`):** Upper Dining Area / lower Shared Work Area replaces left/right rooms. Two bar seats on the upper/right island edges provide service from inside the work area; three perimeter tables require leaving it. Guests reserve bar seats first at arrival, then overflow to tables, and order at their seats. Unified seat states: Empty → Occupied → Eating → Dirty → Clean. Map `island-dining-v2`, schema 13, player policy v6; three daily guests remain. [Current rules and acceptance](P06-ISLAND-ACCEPTANCE.md) supersede the prior dining-room layout below.


**November 27 dining-room development update (`p06-0.11.0`):** Creator requested a larger dining map, self-selected seating, memory-based table delivery and dirty-cup collection/washing. Current default is **three customers per day**, two tables and a 1440×720 floor. Multiple active orders/cups can coexist. Seats remain unavailable until the cup is collected and washed at SINK; neglected dirty state persists across days. Export schema 12; player policy `local-service-agent-v5`; customer-model integration remains future P07 work. [Rules, acceptance and evidence](P06-DINING-ACCEPTANCE.md) supersede older eight-arrival, single-active-order and counter-delivery runtime descriptions below. Workload, route length and human readability still need creator playtesting.


Actual remaining hours, course-main submission, cutoff and instructor decisions are unverified. This Markdown file is the local tracker.

The creator owns each task; role names describe responsibility. Estimates below are remaining work, revised from the old P04 implementation plan. Untracked drink-discovery design files are proposals outside this baseline.

## Baseline record

| Field | Current value |
| --- | --- |
| Experience | Two people coordinate shared service under visible clock/patience pressure and use a regular's verified service history in a later recommendation |
| Included | One native Godot bar, two local players, same-keyboard and keyboard/P2-pad target, seven cocktails plus water with daily recipe cards, integrated bar art and audio, three daily returning personalities, purchasing/stock, shared ownership/ledger, seven shifts, verified history, bounded customer adapter, matched Scripted/Agent timing, fallback and exports |
| Proposed reduction from G1 | Keep the implemented pilot/menu; add no new systems before review. Two regulars/two distinguishable recipes remain a contingency if validation fails. One outside-course participant is the required initial test; larger studies are deferred |
| Excluded | Online play, further art/music expansion, decoration, staff, voice, campaign, free-text world editing, save/resume, cross-week relationships, acquired-clue recommendation redesign and a full interactive tutorial |
| Protected feature | A customer's permitted response references actual prior service and gives the two players usable information for a next decision; compare to authored memory acknowledgments |
| Approval | Pending. No proposed reduction is represented as approved; record instructor scope decision and any conditions |
| Final baseline on G3 approval | Record decision issue URL, date, scope revision, build/config revision, accepted exclusions, and approved fallbacks here |

## Tasks through Gold

Due dates are proposed working dates in America/New_York. Recording/post work must move earlier if the actual cutoff requires it. No PR or test result is claimed where the evidence cell says pending.

| ID | Outcome / owner role | Due | Remaining hours estimate | Dependencies | Acceptance criteria | Status / PR or test evidence |
| --- | --- | --- | ---: | --- | --- | --- |
| T01 | Course repo/cutoff/capacity — Producer, Publishing | Nov 28–29, before capture | 1 | Course access | Record official repo, post cutoff, remaining hours and tested/pushed revision | Pending; personal origin confirmed locally, Nov 25 404 historical |
| T02 | Pressure acceptance — Tech Lead/QA | Nov 29 | 0.5 | Native build | Clock/patience/pause/expiry/closing checks pass; human urgency cues reviewed | Implemented/local checks recorded in [native evidence](evidence/GODOT-NATIVE-2026-11-28.md); human acceptance pending |
| T03 | History/menu acceptance — Design/QA | Nov 29 | 0.5 | T02 | Verify return reaction, restriction, recipe/payment/history binding and readable choices | Native checks cover recipe unlocks and refusal of future drinks in Planning and POS. Human readability and history-informed choices are pending. [Current native suite](godot/tests/run_tests.gd) |
| T04 | Customer adapter/live readiness — Tech Lead | Nov 29 before T08/T09 | 1 | T03, provider configuration/rates | Real provider reaches native loop; legal/stale/timeout/budget rules and Scripted mode retained | November 28 native smoke accepted ten real replies. Baseline/fallback pass offline. Formal trials on the current build are pending. [Live ledger](evidence/LIVE-EVALUATION.md) |
| T05 | Tailor actual starter pair — Tech Lead/QA | Nov 29 before capture | 2 | Locate starter artifacts | Two actual game-specific configs with suitable tools/write permissions and human approval boundary | v1.0.0 adapted from located starters; [manifest/run guide](agent-team/README.md); actual desktop implementation and fresh independent review executed, all 333 checks pass; CLI startup access failure retained |
| T06 | Remote deterministic PR checks — QA/Publishing | Nov 29 before capture | 1 | T01 | Native/Web PR workflows pass; retain run URL and exact SHA | Both workflows exist; remote success unverified |
| T07 | Routed handoff — Implementation to independent QA | Nov 29 before capture | 1 | T05, T02 | Sender/recipient outputs, input/output/acceptance/evidence and actual creator decision | [H001](agent-team/handoffs/H001-pressure-review.md) sender executed (288 native / 24 UI / 21 pressure checks); fresh independent reviewer reproduced all 333 checks, no blocking findings; creator decision pending |
| T08 | External playtest — Design/BI | Nov 29 before capture | 2 | T04, recruitment/consent | One outside-course player; actions before interpretation; build/config, consent, change/open question | [Log](evidence/INITIAL-PLAYTEST-LOG.md) pending |
| T09 | Budgeted live comparison — QA/BI | Nov 29 before capture | 2 | T04, fixed cases/rates/budget | Trials/outcomes/cost/failures and paired scripted trace; state player consequence or absent benefit | [P08 tooling verified offline](agent-team/handoffs/P08-latest-2026-11-30.md); formal paired trials pending in the [live ledger](evidence/LIVE-EVALUATION.md) |
| T10 | G2/G3 recording/post — Producer/Publishing | Nov 29 target; actual cutoff governs | 2 | T01, T06–T09 | 3–5 minute actual play, evidence links, course main, separate G2/G3 requests | Pending; [outline](G2-G3-REVIEW.md) |
| T11 | Three Braintrust replies — Creator/Design | Nov 30 | 1 | Classmate posts | Three posts with fewer than three replies; specific observed moment/file and checked GitHub claim | Pending; no replies sent |
| T12 | Gate decisions — Producer | Dec 1 | 1 | Instructor issue | Record both decisions; address/reply to Hold; identify accepted baseline | Pending |
| T13 | Alpha integration and hardware — Tech Lead/QA | Dec 2 | 2 | T12 | Alpha checks below; actual two-human week and input findings recorded | Pending; automated runs do not replace hardware/human acceptance |
| T14 | Beta lock/retest — Design/QA | Dec 4 | 2 | T13 | Beta checks below; external finding and fallback cases retested | Pending |
| T15 | Gold native package/capture — Publishing/QA | Dec 5 | 3 | T14 | Gold checks below; clean-checkout/package boot and complete played run, exact candidate pinned | Development PCK startup verified; optimized production package/full distribution week pending |
|  | **Revised remaining work** |  | **22** |  | Planning estimate, not measured or confirmed capacity |  |
|  | **Integration/rework reserve** |  | **6** |  | **28 human hours required by this estimate** | Creator capacity still unknown |

T01–T10 now estimate 13 hours before reserve. They slipped from earlier Nov 26–28 targets and are concentrated before capture; do not treat revised dates as proof that they fit. Recruit/prepare consent and locate starter artifacts while integration proceeds. Confirm actual cutoff/capacity first; if essential evidence cannot fit, use F08/F09 and request correction/Hold. Additional feature design is deferred.

## Milestone acceptance

| Milestone | Acceptance check | Required evidence |
| --- | --- | --- |
| Alpha — Dec 2 | A clean start reaches service, repeated regular encounter, daily settlement, and weekly result under agreed scope; both players contribute; agent and baseline modes work; no duplicate stock/payment/rent; timeout and budget limits continue safely | Identified build/config, CI run, one integrated trace, known defects and any decision conditions |
| Beta — Dec 4 | Agreed recipes/regulars/text/controls complete and locked; all protected loops present; external finding retested; context-leak, stale reply, provider error, cost cap, pause and expiry cases pass; no release-blocking defect | Test/CI links, before/after external observation, live ledger with failures, locked content list |
| Gold recording — Dec 5 | Identified candidate runs from clean checkout; same build is played in recording; links, settings, attribution and instructions match; fallback behavior verified; unresolved issues disclosed | Revision/config/prompt IDs, final CI and smoke evidence, optimized native package with complete played run, recording URL, archive/release checklist |

Gold here is the assignment's capture milestone; it does not substitute for instructor G4 release approval.

## Fallbacks with triggers and actions

| ID | Trigger / decision point | Concrete action | Protected boundary / status |
| --- | --- | --- | --- |
| F01 | Physical gamepad acceptance still missing at capture freeze (recheck Alpha Dec 2) | Use two tested keyboard layouts for capture/release candidate; label gamepad experimental or remove it from promised support | Preserve two simultaneous players; creator must accept control-scope change |
| F02 | Expiry/double-charge regression fails before capture or Alpha | Reduce simultaneous queue to one active order plus one waiting customer and fix deadline logic before adding content | Preserve visible clock and individual patience; test reduced queue and record scope change |
| F03 | Current three-personality/six-cocktail pilot has blocking defects at capture freeze or Alpha | Retain two recurring regulars and two distinguishable recipes, including an alcohol-free option | Keep history-informed choice; reduced content is a proposal requiring appropriate approval |
| F04 | Reply invalid/stale, provider error, or three-second deadline reached | Show an authored legal response for that encounter, ignore late reply, log cause; do not mutate rules/history from rejected prose | Native fallback implemented and deterministically checked; live failure evidence pending |
| F05 | Next call would exceed attempt/token/session cost limit, or provider access is unavailable | Stop dispatch, continue authored mode, flag technical status and log all attempts | Do not count fallback play as live agent evidence |
| F06 | Unsupported memory claim in adversarial suite before review/Beta | Block free prose, restrict expression to validated event slots, rerun cases and preserve failed trace | If this removes claimed agent value, request revised scope/Hold; do not claim scripting satisfies the contribution test |
| F07 | Larger participant study cannot fit before capture | Run one consented external participant with creator as teammate; disclose small sample and no causal/generalized conclusion | Course minimum is still one outside-course player; creator-only tests do not replace it |
| F08 | No external participant or no live-agent evidence by capture cutoff | Mark evidence missing, contact instructor/request correction/Hold, reschedule capture as allowed | Never fabricate consent, observations, traces, or runs |
| F09 | Course repository inaccessible at actual post cutoff | Preserve local revision and diagnostic, seek course access/help; personal repo may be a disclosed backup only if permitted | Does not satisfy required final-repository submission automatically |
| F10 | No safe integrated candidate at Beta or any release-blocking accounting/knowledge defect remains | Stop content additions, spend reserve on fixes, use the last verified scoped slice only with recorded scope approval; request Hold if essential experience is lost | No silent removal of in-game agent or cooperation |

## Baseline changes and tracker adoption

Record each later change with date, trigger/evidence, impact on time/quality/agent contribution, creator decision, and instructor approval when a gate commitment changes. The instructor's G3 decision makes the accepted plan Final; Update GDD/configuration remain Update until G4. Add the actual Asana/Notion tracker link after creating/adopting it, keep these task IDs, and link PR/CI/test evidence back to tasks.

Weekly coordination: [latest PPP, November 28](production/PPP-2026-11-28.md). Detailed risks: [RISK-REGISTER.md](RISK-REGISTER.md).
