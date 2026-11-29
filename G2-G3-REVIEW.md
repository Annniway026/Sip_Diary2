# SipDiary 2 — Combined G2/G3 Review Index

Updated November 28, 2026 (America/New_York). Status: implemented native first playable; G2/G3 evidence package incomplete.

Current source checkpoint: `9472241`; native build `godot-0.2.0`, schema 20. Untracked drink-discovery design files are proposals, not accepted scope. This update uses the supplied assignment and local repository evidence; it does not assert a fresh remote CI/access check.

Authority: the user-supplied G2/G3 assignment and [GDF reader v2.1](https://github.com/columbia-university-ai-games/game-dev-f26/blob/main/docs/gdf.md), especially Gates 2/3 and Sections 3.3–3.4, 5.2, 5.4–5.6, and 5.9. The reader was inspected through authenticated GitHub on November 25. The assignment controls deadlines; reader examples do not create additional required features.

## Two separate decisions

- **G2 Prototype:** What evidence supports the core experience, including the agent's contribution? Approve authorizes further refinement and production planning. A Hold identifies a missing/unsupported experience claim or failure requiring correction.
- **G3 Production:** Can the agreed game be finished with remaining resources? Approve locks the identified production plan. A Hold requires narrower scope, capacity evidence, concrete fallbacks, or another specified correction. Good prototype evidence alone does not establish production feasibility.

Neither decision has been supplied. Do not label the proposed scope Final or Approve on the instructor's behalf.

## Evidence matrix

| Required evidence | Current local evidence | Missing to claim completion |
| --- | --- | --- |
| Core loop played with in-game agent | Native planning → seat dialogue → preparation/pass → delivery → cleaning → receipt → seven-day result; deterministic local player Agents complete weeks. [Native evidence](evidence/GODOT-NATIVE-2026-11-28.md), [six-cocktail increment](evidence/GODOT-SIX-COCKTAILS-2026-11-28.md) | Actual narrated play with a real model-driven customer; local player policies and mocked provider checks do not prove model contribution |
| Agent versus scripted contribution | Scripted/Agent selection, verified history, bounded customer HTTP adapter, validation and fallback implemented | Matched live agent/scripted traces and an observed next player decision; contribution hypothesis remains unconfirmed |
| One player outside the course | Creator/Agent observations exist; [external log](evidence/INITIAL-PLAYTEST-LOG.md) is still empty | Consent, outside-course eligibility, raw actions before interpretation, build/config and resulting change/open question |
| Two tailored starter agents | [Coverage map](agent-team/coverage-map.md) and [contracts](agent-team/starter-agent-contracts.md) exist | Actual two starter configurations, game-specific tools/write limits and execution evidence; one coding assistant or in-game Agents do not meet this requirement |
| Routed handoff, human decision | [H001](agent-team/handoffs/H001-pressure-review.md) remains an unexecuted scaffold | Sender output, independent recipient report, evidence and creator's actual accept/revise/reject decision |
| Deterministic CI on every PR | [Native workflow](.github/workflows/godot-tests.yml) and [Web workflow](.github/workflows/deterministic-tests.yml) both trigger on PRs; local native evidence records 245 domain + 20 scene checks | Passing remote run/PR URL and exact SHA for submission; workflow text/local results alone do not establish CI success |
| Budgeted live evaluation | Adapter/runtime limits implemented; [ledger](evidence/LIVE-EVALUATION.md) remains planned | Real trials, outcomes, measured usage/cost, failures, latency and paired traces; no live trials recorded |
| Scope lock and tracker | [Updated tasks, acceptance and fallbacks](PRODUCTION-TRACKER.md), native target and current menu recorded | Remaining human capacity, gate decision and accepted baseline; no Final scope claimed |
| Role coverage, PPP, risks | [Coverage](agent-team/coverage-map.md), [November 28 PPP](production/PPP-2026-11-28.md), [risks](RISK-REGISTER.md) updated | Actual starter execution and new evidence as tests/evaluations occur |
| Recording and post | 4:30 outline below; required document paths exist | 3–5 minute played recording, accessible URL and course thread |
| Correct repository and revision | Local HEAD `9472241`; configured origin is personal `Annniway026/Sip_Diary2` | Designated `columbia-university-ai-games/final-Annniway026` access, exact post cutoff and final push to its `main`; November 25 lookup failure is historical, not a fresh check |

**Priority before capture:** resolve course access/cutoff; complete the real starter handoff; run a consented external session and matched budgeted model evaluation; retain passing remote CI evidence; then capture and post. These are evidence dependencies, not reasons to add more game systems. G2 support is partial; G3 feasibility is still conditional on capacity and closing these gaps.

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
