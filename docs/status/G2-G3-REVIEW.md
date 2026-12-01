# SipDiary 2 — Combined G2/G3 Review Index

Updated December 1, 2026 (America/New_York). The native First Playable is implemented. The G2/G3 recording is posted: [recording](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing). Remaining evidence gaps are tracked in SUBMISSION-STATUS.

The G2/G3 recording used `godot-0.3.0`, export schema 21, source checkpoint `d0cf4f7`. The current build on `main` is `godot-0.5.0`, schema 22 (December 1: T18 shaker and shelves, T19 guess-the-drink ordering). Daily recipe cards and unlocks, hand-drawn art, and native audio are integrated. The creator now selects the existing drink-discovery draft as planned scope replacement T19 after HPAIR-02 revealed an explicit memory-recall bypass; implementation/G3 approval remain pending. Personal CI passes are recorded in H001. A local course import and reviewed root CI repair exist; course remote main/run remain unverified. [Current status](SUBMISSION-STATUS.md). [Current production tracker](PRODUCTION-TRACKER.md)

Authority: the user-supplied G2/G3 assignment and [GDF reader v2.1](https://github.com/columbia-university-ai-games/game-dev-f26/blob/main/docs/gdf.md), especially Gates 2/3 and Sections 3.3–3.4, 5.2, 5.4–5.6, and 5.9. The reader was inspected through authenticated GitHub on November 25. The assignment controls deadlines; reader examples do not create additional required features.

## Two separate decisions

- **G2 Prototype:** What evidence supports the core experience, including the agent's contribution? Approve authorizes further refinement and production planning. A Hold identifies a missing/unsupported experience claim or failure requiring correction.
- **G3 Production:** Can the agreed game be finished with remaining resources? Approve locks the identified production plan. A Hold requires narrower scope, capacity evidence, concrete fallbacks, or another specified correction. Good prototype evidence alone does not establish production feasibility.

Neither decision has been supplied. Do not label the proposed scope Final or Approve on the instructor's behalf.

## Evidence status

The evidence matrix and remaining gaps now live in one place: **[SUBMISSION-STATUS.md](SUBMISSION-STATUS.md#g2g3-evidence-matrix)**. Update that file, not this one, when evidence changes.

## Recording outline: target 4 minutes 30 seconds

This was the capture plan. The finished recording is [here](https://drive.google.com/file/d/1Oc2fPLxuyWskakBLH9-psWZ0rdyW1R_n/view?usp=sharing).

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

- [x] Graded repository confirmed: `columbia-university-ai-games/final-annniway026`; each gate grades the last push to `main` before that gate's recording deadline.
- [x] Local course import exists under a separate worktree; remote main still requires verification.
- [ ] Pin build/config/prompt versions and publish the complete evidence on course `main` before cutoff.
- [x] README links the recording, Update documents, coverage, actual handoff/origin notes, playtest log, tracker, PPP, risks, CI, and evaluation.
- [x] By Monday November 30, reply to three classmates with fewer than three replies; watch each recording and inspect one repository claim on GitHub. Do not clone/run their tools or agent files.
- [ ] Check the "Gate decisions" issue in `columbia-university-ai-games/final-annniway026` by December 1 for separate G2/G3 decisions. If Hold, do the named correction and reply in that issue.
- [ ] Record G3-approved baseline before describing the project plan as Final.

## Milestones

Review: November 30. Decisions by December 1. Alpha: Wednesday December 2. Beta: Friday December 4. Gold recording: Saturday December 5. Detailed acceptance and fallbacks live in [PRODUCTION-TRACKER.md](PRODUCTION-TRACKER.md).
