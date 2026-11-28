# SipDiary 2 — Combined G2/G3 Review Index

Updated November 25, 2026. Status: preparation and gap audit, not submission-complete.

Authority: the user-supplied G2/G3 assignment and [GDF reader v2.1](https://github.com/columbia-university-ai-games/game-dev-f26/blob/main/docs/gdf.md), especially Gates 2/3 and Sections 3.3–3.4, 5.2, 5.4–5.6, and 5.9. The reader was inspected through authenticated GitHub on November 25. The assignment controls deadlines; reader examples do not create additional required features.

## Two separate decisions

- **G2 Prototype:** What evidence supports the core experience, including the agent's contribution? Approve authorizes further refinement and production planning. A Hold identifies a missing/unsupported experience claim or failure requiring correction.
- **G3 Production:** Can the agreed game be finished with remaining resources? Approve locks the identified production plan. A Hold requires narrower scope, capacity evidence, concrete fallbacks, or another specified correction. Good prototype evidence alone does not establish production feasibility.

Neither decision has been supplied. Do not label the proposed scope Final or Approve on the instructor's behalf.

## Evidence matrix

| Required evidence | Current local evidence | Missing to claim completion |
| --- | --- | --- |
| Core loop played with in-game agent | P03 keyboard service trace; P04 economy/tests | Integrated pressure, customer memory, legal recommendations, actual customer-agent participation |
| Agent versus scripted contribution | Hypothesis and bounded contract in Update documents | Actual comparable traces/result and an observed player decision, including failures |
| One player outside the course | No qualifying session supplied | Consent, anonymous eligibility, build/config identifiers, raw actions before interpretation, resulting change/open question |
| Two tailored starter agents | Draft adaptation contract and current coverage map | Actual midterm configurations, executable artifacts/manifests, independent execution records |
| Routed handoff, human decision | H001 pending scaffold | Sender output, recipient review, evidence links, creator's actual accept/revise/reject decision |
| Deterministic CI on every PR | 21 checks pass locally; workflow prepared | Course-repository PR, passing workflow URL, exact tested commit |
| Budgeted live evaluation | Proposed bounded suite | Trial records, outcomes, costs, failures, latency and traces; do not count deterministic tests as live calls |
| Scope lock and tracker | Dated proposed tasks through Gold, owners/acceptance/dependencies | Real available hours, tracker adoption, G3 decision and baseline revision |
| Role coverage, PPP, risks | Local documents linked in README | Keep evidence/rating changes current; do not equate planned assignment with executed agent use |
| Correct repository and submission revision | Personal remote remains `Annniway026/Sip_Diary2` | Access to `columbia-university-ai-games/final-Annniway026`; last push to its `main` before actual post cutoff |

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
