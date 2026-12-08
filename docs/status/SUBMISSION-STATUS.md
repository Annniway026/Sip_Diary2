# SipDiary 2 — Submission status

Updated December 8, 2026 (America/New_York). **Current progress and historical G2/G3 evidence status.** [G2-G3-REVIEW.md](G2-G3-REVIEW.md) holds the decision framing, recording outline and post checklist; [README](../../README.md) indexes where each item lives. Historical reports retain their tested snapshots. The G2/G3 package is incomplete; no instructor gate decision is recorded.

## December 8 current progress / Gate 4

Revised assignment supplied by the creator: Alpha **December 10**, Beta **December 12**, Gate 4 class review **December 14**, post **December 14 at 11:59 p.m.**, replies **December 17 at 12:00 p.m.**, all America/New_York. Decision expected by December 15 in the gate issue. This supersedes the old working dates below. [Full Gate 4 requirements, recording and eight-link gap checklist](G4-RELEASE-CHECKLIST.md).

Committed baseline remains `godot-0.5.0` / schema 22 (`0e6fbbc`; HEAD `e077b45`). Existing uncommitted work changes dialogue tags and clue progression (flavor → strength → base; alcohol-free request first; stop asking after naming), recipe-book UI, ingredient layout and synchronized design preview/catalog tooling. These changes are development work, not a tagged or approved Gold release; preserve the working tree. T18/T19 core implementation is complete on the committed baseline; human/device acceptance, PT-01 retest and player-Agent workload tuning remain open.

G4 completion is not established: no candidate-specific Gold recording/tag/deployment, post-Alpha release playtest with two distinct external players across G2–G4, qualifying three-role/two-handoff chain plus evidence-based agent revision commit, Final GDD/configuration, candidate live/CI results or creator-accepted defects list is recorded here. Historical live and G2/G3 records below retain their original build/configuration boundaries.

## Offline verification — December 8

Current dirty working tree, based on HEAD `e077b45`; this is local verification, not candidate CI or independent release acceptance.

- `pwsh -File tools/test-godot.ps1`: Godot 4.5.2; domain **478 checks / 0 failures**, UI **104 checks / 0 failures** (synthetic input), pressure **21 checks / 0 failures**. Standard, Pilot recommendation and Pilot guess automated weeks each completed with 21 payments and Successful week (cash 140 / 161 / 176).
- `node --test design/drink-discovery-preview.test.mjs`: **5 tests passed, 0 failed** (catalog tags/synchronization, clue order, named-drink ask refusal, alcohol-free clues and strength filtering).
- Omitted: live customer calls, physical keyboard/gamepad/two-human acceptance, external playtests, remote candidate CI, browser deployment, clean-checkout/package release run and Gold recording. Offline passes do not establish these.

## Current build

| Item | Current state / evidence |
| --- | --- |
| Runtime | Current: native Godot/GDScript **godot-0.5.0**, export **schema 22**, on `main` (December 1, `0e6fbbc`): T18 shaker/shelves and T19 guess-the-drink ordering; Godot 4.5.2 Standard. The G2/G3 recording and evidence below used **godot-0.3.0**, schema 21, game source checkpoint **d0cf4f7**. [Run guide](../../godot/README.md) |
| Loop | Shared cards/planning → seated dialogue → preparation/pass → delivery → cup collection/washing → daily receipt → seven-day result. Physical two-human/controller acceptance remains pending. |
| Menu | Eight Pilot drinks: Day 1 Sparkling Water + Gin & Tonic; Days 2–7 Daiquiri, Margarita, Negroni, Espresso Martini, Old Fashioned, Mojito. Daily illustrated cards and unlock restrictions implemented. Standard retains its reference flow. [Rules](../../dev-agent-history/tasks/daily-drink-unlocks.md) |
| Presentation | Hand-drawn art/characters, native fonts/UI, music, five recordings and procedural effects integrated. Physical listening/readability and distribution provenance remain pending. [Audio credits](../../godot/assets/audio/CREDITS.md) |

## G2/G3 evidence matrix

| Required evidence | Current local evidence | Missing to claim completion |
| --- | --- | --- |
| Core loop played with in-game agent | Daily recipe cards → planning → seat dialogue → preparation/pass → delivery → cleaning → receipt → seven-day result. Both offline fixture weeks complete with local player Agents. The November 28 live smoke accepted 10 real replies in fresh encounters. [Offline verification](../../dev-agent-history/handoffs/P08-latest-2026-11-30.md) · [Live smoke](../../evidence/LIVE-EVALUATION.md) | Actual narrated play with a real model-driven customer and an observed history-informed choice |
| Agent versus scripted contribution | [HPAIR-02](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) shows Agent accept versus Scripted hesitate→recall→accept, same final water ticket. Trace supports different choice and skipped recall interaction; creator links finding to [planned T19 discovery replacement](PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection). [Four-row live ledger](../../evidence/LIVE-EVALUATION.md#trial-record--actual-runs-to-date) retains failures/costs | Observed human next choice, model-history causality and redesign implementation/retest remain missing |
| One player outside the course | [PT-01](../../evidence/INITIAL-PLAYTEST-LOG.md) records outside-course eligibility, verbal consent, build/config, observed actions before interpretation, and F1–F3 → T16–T18 | Capture excerpt/link, retest and separate customer-Agent/history contribution evidence remain pending |
| Two tailored starter agents | v1.0.0 [manifest/run guide](../../dev-agent-history/README.md), located starter provenance, game-specific contracts and actual desktop H001 implementation; independent review recorded in route | Original reader extension-format acceptance remains unverified; actual CLI startup failed on user-state access; desktop review is separately attributed |
| Routed handoff, human decision | [H001](../../dev-agent-history/handoffs/H001-pressure-review.md) records sender output, tests and actual reviewer route | Creator accept is recorded November 30; recording timestamp remains pending |
| Deterministic CI on every PR | Course repository Actions on `c9df789` (push to `main`, December 1): **Final #5** (agent team + native Godot) passed in 1m 9s, **Native Godot checks #1** passed in 1m 3s, **Deterministic tests #1** passed in 35s ([Actions](https://github.com/columbia-university-ai-games/final-annniway026/actions)). Earlier course runs retained: Final #1 (template initial commit) and Final #3 (`62e5f23`) failed; Final #2 (`f88795f`) and PR #2 Final #4 (`3484f0f`) passed. Personal native/Web CI passes are recorded in H001. [CI repair](../../dev-agent-history/handoffs/course-ci.md) | Link individual run URLs if a reviewer needs them; keep each later gate push green |
| Budgeted live evaluation | Exploratory runs to date: **14 dispatches, 12 accepted replies, $0.0013394 known token estimate (≈0.07% of the $2.00 ceiling)**, 2 network errors with unknown billing, 0 rejected outputs. Nov 28 smoke (10 fresh-visit replies); [HPAIR-01](../../evidence/HISTORY-PAIR-2026-11-30.md) Nico: same decision as Scripted; [HPAIR-02](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) Ava: first decision differs. [Ledger](../../evidence/LIVE-EVALUATION.md) | Formal eight-trial suite (restriction, adversarial, live no-history ablation); Nov 28 smoke traces are still only in ignored `.tools/` |
| Scope lock and tracker | [Updated tasks, acceptance and fallbacks](PRODUCTION-TRACKER.md), native target and current menu recorded | Remaining human capacity, gate decision and accepted baseline; no Final scope claimed |
| Role coverage, PPP, risks | [Coverage](../../dev-agent-history/coverage-map.md), [November 30 PPP](../../production/PPP-2026-11-30.md), [risks](RISK-REGISTER.md) and executed [H001 handoff](../../dev-agent-history/handoffs/H001-pressure-review.md) are recorded | Refresh production evidence as human testing, remote CI and release validation are completed |
| Recording | [3–5 minute played recording](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing) completed and posted (creator, December 1) | — |
| Correct repository and revision | Confirmed by the creator December 1: graded repository is the private `columbia-university-ai-games/final-annniway026` (git remote `course`), with the game at the repository root alongside the course team tooling (restructured December 1; previously under `SipDiary2/`). For Gate 4, the graded revision is the last push to `main` before December 14, 2026, 11:59 p.m. America/New_York (the post deadline); force-pushes to `main` are blocked. The personal `Annniway026/Sip_Diary2` repository mirrors the same `main` | Push each gate candidate to course `main` before its deadline |
| Braintrust replies (separately graded) | Three replies completed (creator, December 1) | — |

**Next priorities.** The G2/G3 recording, Braintrust replies and repository confirmation are done. Read the G2/G3 decisions in the repository's "Gate decisions" issue, verify the course root CI run, act on/retest PT-01 findings and run the matched budgeted model evaluation. H001 creator acceptance is already recorded. G3 feasibility still depends on remaining capacity and the agreed scope.

Historical schedule: review November 30; separate G2/G3 decisions expected by December 1. The December 8 revision above replaces the former Alpha/Beta/Gold working dates. Local review/configuration is not remote execution or gate approval.
