# SipDiary 2 — Production Tracker and Proposed Scope Lock

> **Living proposed G3 tracker, updated November30.** Current playable remains godot-0.3.0/schema21 at game checkpoint d0cf4f7. Completed implementation/evidence and planned scope changes are distinguished below; no G3 approval inferred.

## November 30, 2026 progress

The native Godot First Playable runs through seven shifts and a weekly result. The current working build is `godot-0.3.0`, export schema 21, at game source checkpoint `d0cf4f7`; current documentation edits do not change that runtime. [Evidence status](SUBMISSION-STATUS.md). The plan remains an Update / proposed G3 baseline. H001 creator acceptance is recorded; G3 scope/instructor decisions and P08 creator acceptance remain pending.

| Area | Status and evidence |
| --- | --- |
| Daily drink progression | Implemented in the default Personality Pilot. Day 1 introduces Sparkling Water and Gin & Tonic; Days 2–7 add Daiquiri, Margarita, Negroni, Espresso Martini, Old Fashioned and Mojito in that order. Illustrated cards appear before planning. The menu and ingredient selector respect the unlock day. Standard retains its original flow. [Rules and schedule](agent-team/tasks/daily-drink-unlocks.md) |
| Presentation | Single-player art sources were brought into the repo. The current bar uses integrated hand-drawn art and character sprites. Contextual ingredient hints, compact dialogue, visible patience strips and Noto Sans SC are in the native scene. The scoped art and UI reviews reported no remaining blockers. Creator visual acceptance is pending. [Art review](agent-team/handoffs/art-integration-review.md) · [UI review](agent-team/handoffs/UI-cleanup-review.md) · [Typography review](agent-team/handoffs/UI-typography-review.md) |
| Audio | The single-player music track and five recordings are integrated alongside procedural sound cues. Music and effects can be toggled separately. Listening acceptance on physical hardware and distribution attribution evidence are pending. [Audio behavior](godot/README.md#audio) · [Credits](godot/assets/audio/CREDITS.md) |
| P08 comparison and telemetry | Recorded-worktree independent review found no blocking P08 issue and reproduced 377 domain, 85 synthetic scene and 21 pressure checks with zero failures. Both automated seven-day runs completed. Creator acceptance and physical input acceptance remain pending. Automated matched-history pairs HPAIR-01 and HPAIR-02 are recorded separately; the formal evaluation suite and observed human contribution remain incomplete. [Latest independent verification](agent-team/handoffs/P08-latest-2026-11-30.md) |
| Live guest integration | November 28 exploratory smoke accepted 10 real responses in fresh encounters. Two limited automated matched-history pairs are recorded: HPAIR-01 accepted one live reply with the same decision/ticket as Scripted; HPAIR-02 accepted one live reply that immediately accepts where Scripted hesitates then accepts after recall, with the same final water ticket. The larger formal suite, model-history causality and observed human consequence remain unverified. [Live evaluation ledger](evidence/LIVE-EVALUATION.md) |
| First Playable acceptance | PT-01 records one consented outside-course Standard Human/Agent session with Scripted guests; findings F1–F3 feed T16–T18. P09 two-human usability, physical keyboard/gamepad acceptance and PT-01 retest remain pending. Automated HPAIR-01/HPAIR-02 do not establish a human paired comparison. [External playtest log](evidence/INITIAL-PLAYTEST-LOG.md) |

Earlier dated build checkpoints (P02–P07 Web builds, Godot migration, six cocktails) are indexed in the [README development history](README.md#development-history); this tracker keeps only the plan, tasks, acceptance and fallbacks.

Actual remaining hours, remote course-main submission, cutoff and instructor decisions are unverified. Local course import f88795f and the reviewed/unpublished root CI repair are recorded in [the CI handoff](agent-team/handoffs/course-ci.md). This Markdown file is the local tracker.

The creator owns each task; role names describe responsibility. Estimates below preserve the November 28 plan; they have not been recalculated after completed team/CI/document work and must not be read as current remaining hours. The creator now selects the existing drink-discovery draft as planned scope revision T19, with capacity/instructor approval and implementation still pending.

## Baseline record

| Field | Current value |
| --- | --- |
| Experience | Two people coordinate shared service under visible clock/patience pressure and use a regular's verified service history in a later recommendation |
| Included | One native Godot bar, two local players, same-keyboard and keyboard/P2-pad target, seven cocktails plus water with daily recipe cards, integrated bar art and audio, three daily returning personalities, purchasing/stock, shared ownership/ledger, seven shifts, verified history, bounded customer adapter, matched Scripted/Agent timing, fallback and exports |
| Proposed reduction from G1 | Keep the implemented pilot/menu for the current capture; planned T19 replaces persuasion with bounded drink discovery, rather than adding a second dialogue system. Two regulars/two distinguishable recipes remain a contingency if validation fails. One outside-course participant is the required initial test; larger studies are deferred |
| Excluded | Online play, further art/music expansion, decoration, staff, voice, campaign, free-text world editing, save/resume, cross-week relationships, a full interactive tutorial |
| Protected feature | Player-owned interpretation of dialogue and verified-service memory for the next drink decision; planned T19 prevents model acceptance from bypassing that inference/confirmation |
| Approval | Creator selects T19 direction November30 from HPAIR-02 reflection; implementation acceptance, remaining capacity and instructor G3 approval remain pending. Record instructor conditions before calling the plan Final |
| Final baseline on G3 approval | Record decision issue URL, date, scope revision, build/config revision, accepted exclusions, and approved fallbacks here |

## November 30 scope revision — HPAIR-02 reflection

**Observed evidence:** [HPAIR-02 trace](evidence/history-pair/HPAIR-02-ava-live.json) shows Agent firstaccept versus Scripted firsthesitate→player recall→accept; same final water ticket. **Creator interpretation:** the Agent's different decision bypasses the explicit memory-use interaction that the design intends to give the player. This is an observed automated branch, not proof about human cognition or model-history causality.

**Creator scope direction:** select/refine [conversational drink discovery](design/DRINK-DISCOVERY-SPEC.md) as T19: the engine owns an immutable hidden target; dialogue offers legal clues tied to that target/own verified history; players interpret/guess and confirm. The Agent expresses permitted clues rather than accepting a recommendation that changes what the customer wants. The Nov28 draft predates the run; this Nov30 finding motivates its scope selection/refinement, not its original authorship.

Current godot-0.3.0 capture/evidence remains the existing recommendation game. T19 is **planned, not implemented**. Carry it into the proposed G3 plan with capacity/dependency checks; do not assert instructor approval. Avoid unrelated content expansion. If Alpha/Beta trigger F11 is reached, use its explicit scope decision path instead of silently claiming the new experience works.

## Tasks through Gold

Due dates are proposed working dates in America/New_York. Recording/post work must move earlier if the actual cutoff requires it. No PR or test result is claimed where the evidence cell says pending.

| ID | Outcome / owner role | Due | Nov 28 hours estimate (not re-estimated) | Dependencies | Acceptance criteria | Status / PR or test evidence |
| --- | --- | --- | ---: | --- | --- | --- |
| T01 | Course repo/cutoff/capacity — Producer, Publishing | Nov 28–29, before capture | 1 | Course access | Record official repo, post cutoff, remaining hours and tested/pushed revision | Local course import f88795f includes d0cf4f7 under SipDiary2/; remote main/cutoff and actual available hours unverified |
| T02 | Pressure acceptance — Tech Lead/QA | Nov 29 | 0.5 | Native build | Clock/patience/pause/expiry/closing checks pass; human urgency cues reviewed | Implemented/local checks recorded in [native evidence](evidence/GODOT-NATIVE-2026-11-28.md); human acceptance pending |
| T03 | History/menu acceptance — Design/QA | Nov 29 | 0.5 | T02 | Verify return reaction, restriction, recipe/payment/history binding and readable choices | Native checks cover recipe unlocks and refusal of future drinks in Planning and POS. Human readability and history-informed choices are pending. [Current native suite](godot/tests/run_tests.gd) |
| T04 | Customer adapter/live readiness — Tech Lead | Nov 29 before T08/T09 | 1 | T03, provider configuration/rates | Real provider reaches native loop; legal/stale/timeout/budget rules and Scripted mode retained | November 28 native smoke accepted ten real replies. Baseline/fallback pass offline. Formal trials on the current build are pending. [Live ledger](evidence/LIVE-EVALUATION.md) |
| T05 | Tailor actual starter pair — Tech Lead/QA | Nov 29 before capture | 2 | Locate starter artifacts | Two actual game-specific configs with suitable tools/write permissions and human approval boundary | v1.0.0 adapted from located starters; [manifest/run guide](agent-team/README.md); actual desktop implementation and fresh independent review executed, all 333 checks pass; CLI startup access failure retained |
| T06 | Remote deterministic PR checks — QA/Publishing | Nov 29 before capture | 1 | T01 | Native/Web PR workflows pass; retain run URL and exact SHA | Personal CI pass links recorded in H001. Course root native-job repair is local/reviewed; course remote run pending. [CI handoff](agent-team/handoffs/course-ci.md) |
| T07 | Routed handoff — Implementation to independent QA | Nov 29 before capture | 1 | T05, T02 | Sender/recipient outputs, input/output/acceptance/evidence and actual creator decision | [H001](agent-team/handoffs/H001-pressure-review.md) sender executed (288 native / 24 UI / 21 pressure checks); fresh independent reviewer reproduced all 333 checks, no blocking findings; creator accept recorded November 30 |
| T08 | External playtest — Design/BI | Nov 29 before capture | 2 | T04, recruitment/consent | One outside-course player; actions before interpretation; build/config, consent, change/open question | **Done Nov 30.** PT-01: P-EXT-01, verbal consent, `godot-0.3.0` / `d0cf4f7`, Standard Human/Agent, Scripted customers; findings F1–F3 → T16–T18. [Log](evidence/INITIAL-PLAYTEST-LOG.md#session-pt-01--november-30-2026) |
| T09 | Budgeted live comparison — QA/BI | Nov 29 before capture | 2 | T04, fixed cases/rates/budget | Trials/outcomes/cost/failures and paired scripted trace; state player consequence or absent benefit | [P08 tooling verified offline](agent-team/handoffs/P08-latest-2026-11-30.md); [HPAIR-01](evidence/HISTORY-PAIR-2026-11-30.md) attempted: actual Day 1 history/Day 2 paired context match; initial Agent network-error retained; approved correction passed42/0 with one accepted reply at2732ms, $0.0001068 estimate. Same decision/ticket in both modes; [HPAIR-02 Ava](evidence/AVA-HISTORY-PAIR-2026-11-30.md) adds firstdecision Agentaccept vs Scriptedhesitate/recallaccept with samewater ticket,one fewer response opportunity; human contribution/model-memory causality and larger suite remain pending in the [live ledger](evidence/LIVE-EVALUATION.md) |
| T10 | G2/G3 recording/post — Producer/Publishing | Nov 29 target; actual cutoff governs | 2 | T01, T06–T09 | 3–5 minute actual play, evidence links, course main, separate G2/G3 requests | Pending; [outline](G2-G3-REVIEW.md) |
| T11 | Three Braintrust replies — Creator/Design | Nov 30 | 1 | Classmate posts | Three posts with fewer than three replies; specific observed moment/file and checked GitHub claim | Pending; no replies sent |
| T12 | Gate decisions — Producer | Dec 1 | 1 | Instructor issue | Record both decisions; address/reply to Hold; identify accepted baseline | Pending |
| T13 | Alpha integration and hardware — Tech Lead/QA | Dec 2 | 2 | T12 | Alpha checks below; actual two-human week and input findings recorded | Pending; automated runs do not replace hardware/human acceptance |
| T14 | Beta lock/retest — Design/QA | Dec 4 | 2 | T13 | Beta checks below; external finding and fallback cases retested | Pending |
| T15 | Gold native package/capture — Publishing/QA | Dec 5 | 3 | T14 | Gold checks below; clean-checkout/package boot and complete played run, exact candidate pinned | Development PCK startup verified; optimized production package/full distribution week pending |
| T16 | Unified interact key (PT-01 F1) — Tech Lead/QA | Dec 2 (Alpha) | 1.5 | T08 | Dialogue choices, preparation and delivery use one context interact key (E/Enter/A); only take/place separate; on-screen key hint; tests updated | Pending |
| T17 | Player-Agent role and service load (PT-01 F2) — Design/Tech Lead | Dec 2 (Alpha) | 2 | T08 | Agent no longer takes work the human is about to do (pace cap or claimed/assigned tasks); daily load raised; two-human session in T13 shows both players active | Pending |
| T18 | Distinct mixing methods decision (PT-01 F3) — Design | Dec 1 scope lock; Beta if kept | 0.5 decision | T08, T12 | Creator decides keep (shake/stir/build differ) or exclude/defer; recorded in scope lock | Pending decision |
| T19 | Conversational drink-discovery replacement — Design/Tech Lead/QA, creator decides | Alpha Dec2 feasibility slice; Beta Dec4 validated lock | Not estimated; re-plan with actual hours | HPAIR-02 finding, T12 scope decision, capacity check; T16 input work | Engine target fixed; legal/verified memory clue; player guess/confirmation cannot be skipped by model; stale/false clues rejected; one external inference/choice observed on identified build; Scripted/Agent comparison and fallback checked | Planned only; [design](design/DRINK-DISCOVERY-SPEC.md), [rationale](evidence/LIVE-EVALUATION.md#critical-reflection--observed-branch-and-creator-scope-decision); no PR/test result yet |
|  | **Historical planned work estimate** |  | **22** |  | Not recalculated after completed work; not current remaining capacity |  |
|  | **Integration/rework reserve** |  | **6** |  | **Historical 28h total; requires re-estimation** | Creator capacity still unknown |

The earlier T01–T10 estimate was 13 hours before reserve; it is not recalculated remaining work. They slipped from earlier Nov 26–28 targets and are concentrated before capture; do not treat revised dates as proof that they fit. Recruit/prepare consent and formal trial evidence; starter artifacts and H001 execution/acceptance already exist. Confirm actual cutoff/capacity first; if essential evidence cannot fit, use F08/F09 and request correction/Hold. Additional feature design is deferred.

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
| F03 | Current three-personality/seven-cocktail-plus-water pilot has blocking defects at capture freeze or Alpha | Retain two recurring regulars and two distinguishable recipes, including an alcohol-free option | Keep history-informed choice; reduced content is a proposal requiring appropriate approval |
| F04 | Reply invalid/stale, provider error, or three-second deadline reached | Show an authored legal response for that encounter, ignore late reply, log cause; do not mutate rules/history from rejected prose | Native fallback implemented and deterministically checked; one real network-error fallback retained in HPAIR-01; broader provider-failure cases pending |
| F05 | Next call would exceed attempt/token/session cost limit, or provider access is unavailable | Stop dispatch, continue authored mode, flag technical status and log all attempts | Do not count fallback play as live agent evidence |
| F06 | Unsupported memory claim in adversarial suite before review/Beta | Block free prose, restrict expression to validated event slots, rerun cases and preserve failed trace | If this removes claimed agent value, request revised scope/Hold; do not claim scripting satisfies the contribution test |
| F07 | Larger participant study cannot fit before capture | Run one consented external participant with creator as teammate; disclose small sample and no causal/generalized conclusion | Course minimum is still one outside-course player; creator-only tests do not replace it |
| F08 | No external participant or no live-agent evidence by capture cutoff | Mark evidence missing, contact instructor/request correction/Hold, reschedule capture as allowed | Never fabricate consent, observations, traces, or runs |
| F09 | Course repository inaccessible at actual post cutoff | Preserve local revision and diagnostic, seek course access/help; personal repo may be a disclosed backup only if permitted | Does not satisfy required final-repository submission automatically |
| F10 | No safe integrated candidate at Beta or any release-blocking accounting/knowledge defect remains | Stop content additions, spend reserve on fixes, use the last verified scoped slice only with recorded scope approval; request Hold if essential experience is lost | No silent removal of in-game agent or cooperation |
| F11 | No integrated target→clue→player guess/confirmation slice by Alpha Dec2, or knowledge/stale/target-mutation failures remain at Beta Dec4 | Stop dialogue/content expansion; creator must re-scope or defer T19 explicitly and request revised G3/Hold if player-owned memory inference cannot be protected. Use the last verified recommendation build only as a disclosed fallback, preserving Agent/Scripted evidence and its known recall-bypass limitation | Proposed safeguard; no unapproved cut or tested redesign claimed |

## Baseline changes and tracker adoption

Record each later change with date, trigger/evidence, impact on time/quality/agent contribution, creator decision, and instructor approval when a gate commitment changes. The instructor's G3 decision makes the accepted plan Final; Update GDD/configuration remain Update until G4. Add the actual Asana/Notion tracker link after creating/adopting it, keep these task IDs, and link PR/CI/test evidence back to tasks.

Weekly coordination: [latest PPP, November 30](production/PPP-2026-11-30.md). Detailed risks: [RISK-REGISTER.md](RISK-REGISTER.md).
