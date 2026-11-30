# SipDiary 2 — Submission status

Updated November 30, 2026 (America/New_York). **Single source of truth for G2/G3 evidence status.** [G2-G3-REVIEW.md](G2-G3-REVIEW.md) holds the decision framing, recording outline and post checklist; [README](README.md) indexes where each item lives. Historical reports retain their tested snapshots. The G2/G3 package is incomplete; no instructor gate decision is recorded.

## Current build

| Item | Current state / evidence |
| --- | --- |
| Runtime | Native Godot/GDScript **godot-0.3.0**, export **schema 21**, game source checkpoint **d0cf4f7**; Godot 4.5.2 Standard. Later documentation changes do not change the game build. [Run guide](godot/README.md) |
| Loop | Shared cards/planning → seated dialogue → preparation/pass → delivery → cup collection/washing → daily receipt → seven-day result. Physical two-human/controller acceptance remains pending. |
| Menu | Eight Pilot drinks: Day 1 Sparkling Water + Gin & Tonic; Days 2–7 Daiquiri, Margarita, Negroni, Espresso Martini, Old Fashioned, Mojito. Daily illustrated cards and unlock restrictions implemented. Standard retains its reference flow. [Rules](agent-team/tasks/daily-drink-unlocks.md) |
| Presentation | Hand-drawn art/characters, native fonts/UI, music, five recordings and procedural effects integrated. Physical listening/readability and distribution provenance remain pending. [Audio credits](godot/assets/audio/CREDITS.md) |

## G2/G3 evidence matrix

| Required evidence | Current local evidence | Missing to claim completion |
| --- | --- | --- |
| Core loop played with in-game agent | Daily recipe cards → planning → seat dialogue → preparation/pass → delivery → cleaning → receipt → seven-day result. Both offline fixture weeks complete with local player Agents. The November 28 live smoke accepted 10 real replies in fresh encounters. [Offline verification](agent-team/handoffs/P08-latest-2026-11-30.md) · [Live smoke](evidence/LIVE-EVALUATION.md) | Actual narrated play with a real model-driven customer and an observed history-informed choice |
| Agent versus scripted contribution | [HPAIR-02](evidence/AVA-HISTORY-PAIR-2026-11-30.md) shows Agent accept versus Scripted hesitate→recall→accept, same final water ticket. Trace supports different choice and skipped recall interaction; creator links finding to [planned T19 discovery replacement](PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection). [Four-row live ledger](evidence/LIVE-EVALUATION.md#trial-record--actual-runs-to-date) retains failures/costs | Observed human next choice, model-history causality and redesign implementation/retest remain missing |
| One player outside the course | [PT-01](evidence/INITIAL-PLAYTEST-LOG.md) records outside-course eligibility, verbal consent, build/config, observed actions before interpretation, and F1–F3 → T16–T18 | Capture excerpt/link, retest and separate customer-Agent/history contribution evidence remain pending |
| Two tailored starter agents | v1.0.0 [manifest/run guide](agent-team/README.md), located starter provenance, game-specific contracts and actual desktop H001 implementation; independent review recorded in route | Original reader extension-format acceptance remains unverified; actual CLI startup failed on user-state access; desktop review is separately attributed |
| Routed handoff, human decision | [H001](agent-team/handoffs/H001-pressure-review.md) records sender output, tests and actual reviewer route | Creator accept is recorded November 30; recording timestamp remains pending |
| Deterministic CI on every PR | Personal native/Web CI passes are recorded in H001. P08 independent snapshot passed 377/85/21 checks. Course-copy local runner also passed; reviewed active root workflow patch is local, not published. [CI repair](agent-team/handoffs/course-ci.md) | Course root workflow passing run/PR URL and exact graded main SHA |
| Budgeted live evaluation | Exploratory runs to date: **14 dispatches, 12 accepted replies, $0.0013394 known token estimate (≈0.07% of the $2.00 ceiling)**, 2 network errors with unknown billing, 0 rejected outputs. Nov 28 smoke (10 fresh-visit replies); [HPAIR-01](evidence/HISTORY-PAIR-2026-11-30.md) Nico: same decision as Scripted; [HPAIR-02](evidence/AVA-HISTORY-PAIR-2026-11-30.md) Ava: first decision differs. [Ledger](evidence/LIVE-EVALUATION.md) | Formal eight-trial suite (restriction, adversarial, live no-history ablation); Nov 28 smoke traces are still only in ignored `.tools/` |
| Scope lock and tracker | [Updated tasks, acceptance and fallbacks](PRODUCTION-TRACKER.md), native target and current menu recorded | Remaining human capacity, gate decision and accepted baseline; no Final scope claimed |
| Role coverage, PPP, risks | [Coverage](agent-team/coverage-map.md), [November 30 PPP](production/PPP-2026-11-30.md), [risks](RISK-REGISTER.md) and executed [H001 handoff](agent-team/handoffs/H001-pressure-review.md) are recorded | Refresh production evidence as human testing, remote CI and release validation are completed |
| Recording and post | 4:30 outline below; required document paths exist | 3–5 minute played recording, accessible URL and course thread |
| Correct repository and revision | Game checkpoint `d0cf4f7` on personal `Annniway026/Sip_Diary2` main (CI passing). Course remote-tracking ref `course/main` = `f88795f` (imports `d0cf4f7` under `SipDiary2/`) as last fetched on the creator's machine | Confirm on GitHub that course `main` holds the submission revision, sync later documentation, and record the actual post cutoff |
| Braintrust replies (separately graded) | — | Three replies due November 30 to posts with fewer than three replies; no completion record yet |

**Priority before capture.** Verify course main/cutoff and the repaired root CI run, act on/retest PT-01 findings and run the matched budgeted model evaluation, and capture the played submission. H001 creator acceptance is already recorded. G3 feasibility still depends on remaining capacity and the agreed scope.

Review November 30; separate G2/G3 decisions expected by December 1; Alpha December 2; Beta December 4; Gold recording December 5. Local review/configuration is not remote execution or gate approval.
