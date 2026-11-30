# SipDiary 2 — Combined G2/G3 Review Index

Updated November 30, 2026 (America/New_York). The native First Playable is implemented. The G2/G3 evidence package is incomplete.

Current working build `godot-0.3.0`, export schema 21, with uncommitted changes on local HEAD `115e958`. Daily recipe cards and unlocks, hand-drawn art, and native audio are integrated. The drink-discovery redesign remains a proposal. Remote CI and course repository access remain unverified. [Current production tracker](PRODUCTION-TRACKER.md)

Authority: the user-supplied G2/G3 assignment and [GDF reader v2.1](https://github.com/columbia-university-ai-games/game-dev-f26/blob/main/docs/gdf.md), especially Gates 2/3 and Sections 3.3–3.4, 5.2, 5.4–5.6, and 5.9. The reader was inspected through authenticated GitHub on November 25. The assignment controls deadlines; reader examples do not create additional required features.

## Two separate decisions

- **G2 Prototype:** What evidence supports the core experience, including the agent's contribution? Approve authorizes further refinement and production planning. A Hold identifies a missing/unsupported experience claim or failure requiring correction.
- **G3 Production:** Can the agreed game be finished with remaining resources? Approve locks the identified production plan. A Hold requires narrower scope, capacity evidence, concrete fallbacks, or another specified correction. Good prototype evidence alone does not establish production feasibility.

Neither decision has been supplied. Do not label the proposed scope Final or Approve on the instructor's behalf.

## Evidence matrix

| Required evidence | Current local evidence | Missing to claim completion |
| --- | --- | --- |
| Core loop played with in-game agent | Daily recipe cards → planning → seat dialogue → preparation/pass → delivery → cleaning → receipt → seven-day result. Both offline fixture weeks complete with local player Agents. The November 28 live smoke accepted 10 real replies in fresh encounters. [Offline verification](agent-team/handoffs/P08-latest-2026-11-30.md) · [Live smoke](evidence/LIVE-EVALUATION.md) | Actual narrated play with a real model-driven customer and an observed history-informed choice |
| Agent versus scripted contribution | Both modes share verified history, bounded dialogue, fallback and a seeded matched delay. P08 independently passes offline. [P08 verification](agent-team/handoffs/P08-latest-2026-11-30.md) | Matched live traces with prior service history and an observed next player decision |
| One player outside the course | Creator/Agent observations exist; [external log](evidence/INITIAL-PLAYTEST-LOG.md) is still empty | Consent, outside-course eligibility, raw actions before interpretation, build/config and resulting change/open question |
| Two tailored starter agents | v1.0.0 [manifest/run guide](agent-team/README.md), located starter provenance, game-specific contracts and actual desktop H001 implementation; independent review recorded in route | Original reader extension-format acceptance remains unverified; actual CLI startup failed on user-state access; desktop review is separately attributed |
| Routed handoff, human decision | [H001](agent-team/handoffs/H001-pressure-review.md) records sender output, tests and actual reviewer route | Creator accept/revise/reject and recording remain pending; see current route for independent review status |
| Deterministic CI on every PR | [Native workflow](.github/workflows/godot-tests.yml) and [Web workflow](.github/workflows/deterministic-tests.yml) trigger on PRs. Latest P08 independent local run passed 377 domain, 85 synthetic scene and 21 pressure checks. [Runner evidence](agent-team/handoffs/P08-latest-2026-11-30.md) | Passing remote run/PR URL and exact SHA for submission |
| Budgeted live evaluation | November 28 smoke accepted 10 replies at 1,038–2,331 ms. Estimated token cost was $0.001131. [Ledger](evidence/LIVE-EVALUATION.md) | Formal paired trials on the current build with usage, failures, latency and trace evidence |
| Scope lock and tracker | [Updated tasks, acceptance and fallbacks](PRODUCTION-TRACKER.md), native target and current menu recorded | Remaining human capacity, gate decision and accepted baseline; no Final scope claimed |
| Role coverage, PPP, risks | [Coverage](agent-team/coverage-map.md), [November 28 PPP](production/PPP-2026-11-28.md), [risks](RISK-REGISTER.md) and executed [H001 handoff](agent-team/handoffs/H001-pressure-review.md) are recorded | Refresh production evidence as human testing, remote CI and release validation are completed |
| Recording and post | 4:30 outline below; required document paths exist | 3–5 minute played recording, accessible URL and course thread |
| Correct repository and revision | Local HEAD `115e958` with uncommitted native changes. The configured origin is personal `Annniway026/Sip_Diary2`. | Designated `columbia-university-ai-games/final-Annniway026` access, exact post cutoff and submission revision on its `main`. The latest recorded access check is from November 25. |

**Priority before capture.** Confirm course access and cutoff, record the creator's handoff decision, run the external session and matched budgeted model evaluation, and capture a passing remote CI run for the submission revision. G3 feasibility still depends on remaining capacity and the agreed scope.

## Recording outline: target 4 minutes 30 seconds

This is a capture plan, not a finished recording or narrated result.

| Time | Show on screen | Narration evidence |
| --- | --- | --- |
| 0:00–1:10 | First playable: recommend, prepare/pass, deliver, inspect reaction, choose next action | Name act/respond/interpret/next action; show the agent's actual contribution |
| 1:10–1:45 | One matched agent/scripted trace | Point to the verified prior event, resulting response, and the particular player decision affected; state what remains possible in the baseline |
| 1:45–2:15 | Consented external playtest moment and log | Describe what the player did before proposing a cause; name build/config and change or open question |
| 2:15–2:45 | Two executable starter configurations and completed routed handoff | Show tools/write boundaries, sender/recipient artifacts, and separate the creator's decision from agent recommendations |
| 2:45–3:15 | Actual PR CI run and live evaluation ledger | State tests, trials, outcomes, cost, failures, and limits |
| 3:15–4:00 | Scope tracker and milestone checks | State included/excluded work and concrete trigger/action fallbacks through Alpha, Beta, Gold |
| 4:00–4:30 | Separate G2 and G3 requests | State next commitments and corrective evidence a Hold would need |

If a required evidence item remains absent, state that limitation and request the appropriate correction/review rather than substituting old G1 slides or an unplayed walkthrough. The recording must show actual play.

## Post and review checklist

- [ ] Confirm actual post deadline and timezone; November 30 is the review date, not a supplied post cutoff.
- [ ] Obtain the designated course final repository and keep it separate from the old single-player project.
- [ ] Pin build/config/prompt versions and publish the complete evidence on course `main` before cutoff.
- [ ] README links recording, Update documents, coverage, actual handoff/origin notes, playtest log, tracker, PPP, risks, CI, and evaluation.
- [ ] Post one SipDiary thread with recording and repository links.
- [ ] By Monday November 30, reply to three classmates with fewer than three replies; watch each recording and inspect one repository claim on GitHub. Do not clone/run their tools or agent files.
- [ ] Check the course repository's Gate decisions issue by December 1 for separate G2/G3 decisions. If Hold, do the named correction and reply in that issue.
- [ ] Record G3-approved baseline before describing the project plan as Final.

## Milestones

Review: November 30. Decisions by December 1. Alpha: Wednesday December 2. Beta: Friday December 4. Gold recording: Saturday December 5. Detailed acceptance and fallbacks live in [PRODUCTION-TRACKER.md](PRODUCTION-TRACKER.md).
