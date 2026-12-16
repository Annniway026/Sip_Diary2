# SipDiary 2 — Gate 4 release checklist

Updated December 8, 2026 (America/New_York); items 4 and 5 updated December 16. Source: revised assignment text supplied by the creator on December 8. These dates replace the earlier working schedule; no gate approval is inferred.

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

Start one thread with the working title as its subject. README must index these items.

| Required item | Existing artifact / current gap |
| --- | --- |
| 1. Played, narrated Gold recording, 3–5 minutes | G2/G3 recording is historical. Gold recording pending; use the same identified candidate as the tag. |
| 2. Course repository and `gold` tag | Course repository confirmed: `columbia-university-ai-games/final-annniway026`. Gold candidate SHA, tag and push evidence not recorded here. |
| 3. Browser deployment, how to play, reproducible local release instructions | [Native run guide](../../godot/README.md) exists; only a Windows export preset was inspected. No deployed Gold browser link is recorded. Determine browser viability; if unavailable, explain why in the post and direct classmates to the recording. Frozen `src/` reference and design preview do not establish a deployed Gold build. Verify clean-checkout/package instructions. |
| 4. Final GDD and Configuration | **Drafted December 16:** [FINAL-GDD.md](../gdd/FINAL-GDD.md), [FINAL-CONFIGURATION.md](../gdd/FINAL-CONFIGURATION.md) and the course manifest [agent-config.json](../../agent-config.json) (all `course-1` fields), the two documents with a dated "Changes since G2/G3" section; the GDD also answers the G2/G3 creativity feedback. [Coverage map](../../agent-team/coverage-map.md) is rendered. Still open: the student's acceptance, the Gold commit/tag and build string in the release identity table, the accepted-defects list (GDD §19), and refreshing the docs if the UI revision changes behavior. |
| 5. Three-role chain, two handoffs, decisions and evidence-based agent revision | Design Lead added with an [origin note](../../agent-team/handoffs/2026-12-08-student-to-design.md) dated December 8 (role committed December 15; student accept December 8). Design → Tech → QA chains with a student decision on every handoff: T20, rule 6a, T22 ([table](../gdd/FINAL-CONFIGURATION.md#52-three-role-chains-with-the-students-decision-on-each-handoff)). Design and Tech roles revised December 16 from the QA T20 (F1) and T22 (Finding 1) reviews ([details](../gdd/FINAL-CONFIGURATION.md#53-agents-revised-because-a-handoff-exposed-a-weakness)); `validate` reports agents=3, origin_notes=1, no warnings; coverage shows both as `revised`. The student accepted both revisions December 16 and committed them locally; not pushed yet. |
| 6. Evaluation harness and results | [Native CI](../../.github/workflows/godot-tests.yml), [course CI](../../.github/workflows/final.yml), [live ledger](../../evidence/LIVE-EVALUATION.md). Historical CI/live results do not establish candidate acceptance. Link candidate CI; record live model/configuration, trials, outcomes, latency, cost and failed/unavailable runs. No new live calls authorized by this documentation task. |
| 7. Update Playtest Log | [PT-01](../../evidence/INITIAL-PLAYTEST-LOG.md) records one external player. Retest a revised encounter after G2/G3, link finding → change, and conduct a release playtest after Alpha and before recording. Across G2–G4 observe at least two distinct external players. For each problem record build, reproduction steps, consequence classification, owner and verification result; show at least one verified fix. |
| 8. Tracker, updated risks, accepted defects | [Tracker](PRODUCTION-TRACKER.md), [risks](RISK-REGISTER.md). Candidate-specific accepted defects list and creator rationale remain pending; tests or documentation do not accept defects on the creator's behalf. |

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
