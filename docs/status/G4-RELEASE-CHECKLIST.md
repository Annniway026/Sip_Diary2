# SipDiary 2 — Gate 4 release checklist

Updated December 16, 2026 (America/New_York). The schedule follows the revised assignment supplied by the creator on December 8. The [project history index](../history/README.md) links to the G2/G3 submission, recording and earlier builds.

## Schedule

| Event | Revised date (America/New_York) |
| --- | --- |
| Alpha acceptance | December 10, 2026 |
| Beta acceptance | December 12, 2026 |
| Gate 4 in-class review | Monday December 14, 2026 |
| Gate 4 post | Monday December 14, 2026, 11:59 p.m. |
| Gold Approve / Hold decision | By December 15, in the repository's "Gate decisions" issue |
| Three Braintrust replies | Thursday December 17, 2026, 12:00 p.m., before class |

The question is whether an identified build is ready for release/showcase. The graded version is the last push to course `main` before the post deadline. The proposed Gold commit must have a pushed `gold` tag. After approval, retain that tag; corrective releases need a recorded patch, tests, approval in the gate issue and their own tag. Only the instructor approves Gold. Six to eight students present live; others are reviewed from their recording. Gate 4 is 30 points (five categories of six); replies are separately graded, five points each.

## Required post links and evidence

Start one thread with the working title as its subject. The [project README](../../README.md#where-things-live) links here for the eight submission items.

| Required item | Existing artifact / current gap |
| --- | --- |
| 1. Played, narrated Gold recording, 3–5 minutes | [Gold recording](https://drive.google.com/file/d/1WuKEYOU9F1RxsKf9UUcH5A5m0iXb7w5r/view) (Google Drive), added by the student on December 17. A [segment outline](G4-RECORDING-OUTLINE.md) is drafted for the student. Record the build identified by the proposed Gold tag. The earlier [G2/G3 recording](../history/README.md#g2g3-submission) is indexed in the project history. |
| 2. Course repository and `gold` tag | [Course repository](https://github.com/columbia-university-ai-games/final-annniway026). Proposed Gold: [`gold`](https://github.com/columbia-university-ai-games/final-annniway026/releases/tag/gold) → `f08266f`, build `godot-0.5.0` / schema 22, tagged and pushed December 17 with candidate CI passing; see the [release identity table](../gdd/FINAL-GDD.md#release-identity-the-student-fills-this-in-when-tagging). The push came after the December 14 post deadline. Alpha and Beta were not held on December 10 and 12; on December 17 the student designated `f08266f` as the combined Alpha/Beta check build. |
| 3. Browser deployment, how to play, reproducible local release instructions | [Native run guide](../../godot/README.md). (The link has served a newer build, `356169f`, since December 19; the rest of this row describes the Gate 4 build.) Browser build: [annniway026.github.io/Sip_Diary2](https://annniway026.github.io/Sip_Diary2/), deployed December 17 from the `gh-pages` branch of the personal repository. It is the `gold` commit `f08266f` plus one web-only scaling setting (`3687b1e`, so the game fills the window), exported with the Godot 4.5.2 single-threaded Web template, so guests use scripted replies (no API key in the browser). Checked online: the title screen loads with no console errors and fills a 1280×800 window. A full two-player keyboard session in the browser is not yet verified. [Web export steps](../../godot/README.md#web-build). Windows release package checked December 17 from a clean clone at `gold`: template export, headless and windowed launches exited 0 with no errors ([steps](../../godot/README.md#windows-release-from-a-clean-checkout)); a full played week on the package is not yet verified. |
| 4. Final GDD and Configuration | The December 16 drafts and course manifest were committed at `61786da`. Both drafts include “Changes since G2/G3.” The GDD answers the earlier creativity feedback. Student acceptance, release identity and candidate-specific UI documentation remain open. [Final GDD](../gdd/FINAL-GDD.md) · [Final Configuration](../gdd/FINAL-CONFIGURATION.md) · [Course manifest](../../agent-config.json) |
| 5. Three-role chain, two handoffs, decisions and evidence-based agent revision | The Design → Tech → QA chains for T20, rule 6a and T22 have recorded student decisions. The student accepted the Design and Tech revisions on December 16. The team validation record reports three agents, one origin note and zero warnings. [Design origin note](../../agent-team/handoffs/2026-12-08-student-to-design.md) · [Handoff chains](../gdd/FINAL-CONFIGURATION.md#52-three-role-chains-with-the-students-decision-on-each-handoff) · [Role revisions](../gdd/FINAL-CONFIGURATION.md#53-agents-revised-because-a-handoff-exposed-a-weakness) · [Coverage map](../../agent-team/coverage-map.md) |
| 6. Evaluation harness and results | The Final GDD records offline checks at `39f004d`, and the live ledger records the December 15 v3 smoke. Candidate CI and live evaluation results remain open. Record the candidate build, model and configuration, trial outcomes, latency, cost, and failed or unavailable runs. [Recorded offline checks](../gdd/FINAL-GDD.md#release-identity-the-student-fills-this-in-when-tagging) · [Course and native CI](../../.github/workflows/final.yml) · [December 15 live smoke](../../evidence/LIVE-EVALUATION.md#t20-live-guess-dialogue-smoke--december-15-2026) |
| 7. Update Playtest Log | [PT-01](../../evidence/INITIAL-PLAYTEST-LOG.md) records one external player. The working-tree draft at `evidence/UPDATE-PLAYTEST-LOG.md` has fields for the revised encounter and release playtest observations. The December 17 release playtest with two external players (haal and A) on `f08266f` is recorded in the log with findings R1–R3; both players consented to play and be recorded. Verified fix: R4 (glass contents not visible), seen in an earlier informal session, fixed by the T22 held-cup panels in `39f004d` and retested in the December 17 session. Across G2–G4, observe at least two distinct external players. Conduct the release session after Alpha and before recording. For each problem record build, reproduction steps, observed consequence, owner and verification result. Link each finding to its change and show at least one verified fix. |
| 8. Tracker, updated risks, accepted defects | The tracker and risk register are available. The student accepted two defects for `f08266f` on December 17: drink proportions are not modeled (AD-01) and restocking does not yet work well (AD-02). [Tracker](PRODUCTION-TRACKER.md) · [Risks](RISK-REGISTER.md) · [Accepted defects](../gdd/FINAL-GDD.md#19-accepted-defects) |

## Recording coverage

- Start to ending, with the in-game agent participating.
- Force model timeout/unavailability on purpose and show the player's fallback experience.
- Show the post-Alpha external playtest: observed actions before explanations, classify problems by consequence and show one verified fix.
- Show the three-role/two-handoff chain, creator decisions and the agent revised from handoff evidence.
- Show passing deterministic CI and live results, including failed/unavailable runs.
- Disclose accepted defects and why they can ship.
- Request Gold approval for the tagged build; state corrective work a Hold would require.

## Replies and decisions

By December 17 at noon, reply to three classmates with fewer than three replies. Play only their deployed browser builds; otherwise review their recording. Do not run classmates' local builds or open their repositories with an assistant. Name a specific moment, describe the experience before suggesting its cause, and prioritize blocking defects or unclear next actions. Check the gate issue for the instructor's December 15 decision and reply there after acting on any Hold.

## Suggested sequence (not acceptance)

1. By Alpha December 10: identify candidate, finish scoped interaction changes, check both players and the integrated agent/fallback loop; record actual acceptance evidence.
2. After Alpha, before recording: recruit a second distinct external player, retest the revised encounter, triage the release session and verify a fix.
3. By Beta December 12: lock content, complete release checks/role-chain evidence, finalize configuration and disclose unresolved defects for creator decision.
4. Before the December 14 post: candidate CI, clean release run, browser deployment or documented reason, final docs, Gold recording and creator-authorized tag/push/post.

Capacity, instructor decisions and creator acceptance remain unrecorded. This checklist does not create approvals or perform publication.
