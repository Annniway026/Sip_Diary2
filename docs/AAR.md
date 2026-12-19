# SipDiary 2: After Action Review

**Updated December 18, 2026, after the 7:00 p.m. Gate 5 deadline.** A development agent drafted this from the repository's evidence. Events, dates and quoted decisions come from the linked records. The student reviewed and confirmed the Top Three lessons and the comparison with classmates' builds on December 18.

It follows the six parts of GDF reader 5.7. The [agent team](#the-agent-team) and the [student's decisions](#decisions-the-student-kept) are accounted for under Team & Communication.

## What was intended and what was delivered

**Intended** ([Initial GDD](gdd/INITIAL-GDD.md)): two friends run a bar for a week and feel achievement and fellowship as they get through each rush together. Remembering a regular changes what they recommend.

**Delivered** ([Final GDD](gdd/FINAL-GDD.md)): a native Godot game for two local players. It has seven days, eight drinks, three regulars, a shared stock and ledger, and guests who give clues to a drink the players must guess. An optional language model voices the guests, and scripted guests need no network. A browser build runs with scripted guests.

**The gap:** the full week works, but the fellowship at the centre of the idea was not seen. In the release playtest, the two players barely worked together on Days 1–3 ([R1](../evidence/UPDATE-PLAYTEST-LOG.md#release-playtest)).

## 1. Process

**What went right**

- **Evidence changed the design.** On November 30 a paired run, [HPAIR-02](../evidence/AVA-HISTORY-PAIR-2026-11-30.md), showed the model accepting a drink at once, where the scripted guest hesitated until the player recalled an earlier visit. The model's freedom had removed the player's decision. The student replaced persuasion with guess-the-drink, where the player always makes the guess. The core loop was in the game the next day ([`0e6fbbc`](https://github.com/columbia-university-ai-games/final-annniway026/commit/0e6fbbc)).
- **Scope was cut in the open.** Online play, saving and cross-week memory stayed out, and the two defects accepted for Gold are [listed with reasons](gdd/FINAL-GDD.md#19-accepted-defects).

**What went wrong**

- **Gate 4 was late.** The post was due on December 14. The last push to the course repository before then was `72c05a1`, on December 4. Gold was tagged on December 17 ([tracker](status/PRODUCTION-TRACKER.md#december-17-release-update)).
- **Alpha and Beta were not held** on December 10 and 12. On December 17 one build was named as both, so there was no separate point at which to stop adding features.
- **Gate 5 repeated the pattern.** On December 17 and 18, time went to a new tutorial and new art. This review and the final playtest log were drafted after the deadline.

**Causes visible in the record**

- The history has no commits between December 8 and December 15. Four large features then landed together on December 16 ([`39f004d`](https://github.com/columbia-university-ai-games/final-annniway026/commit/39f004de6911d2894a4360e4cffb7b1b97a6c495)).
- The plan estimated 28 hours in November and was never re-estimated. The tracker and [risk R09](status/RISK-REGISTER.md) kept noting this without acting on it.
- The student explains the gap: the new interface took a long time to design, generate and deploy. None of that work was committed while it was in progress, so the course repository showed no activity in the week of the deadline.

**What was learned:** a milestone with no consequence is only a date. Content should lock on the Beta date even if a wanted feature misses it, and the documents due at a gate should be started before any new feature. Long interface work should be committed in small steps, so that a working build always exists.

## 2. Production

**What went right**

- **Moving to native Godot** gave the game one engine for rules, input and interface. The earlier Web build was kept as a reference to check the rules against ([migration record](gdd/GODOT-MIGRATION.md)).
- **One file owns the outcomes.** Deadlines, stock, payments and results belong to `game.gd`. The model, the Agent teammate and the interface cannot invent them. As a result, large interface changes left the outcome of the automated weeks unchanged.
- **The game can be run by others.** There is a [browser build](https://annniway026.github.io/Sip_Diary2/), and a Windows package was exported from a clean clone at `gold` ([steps](../godot/README.md#windows-release-from-a-clean-checkout)).

**What went wrong**

- **Work piled up in large commits.** T20, T21, T22 and rule 6a share one commit, which makes it hard to link a change to its review or to undo one feature.
- **Unrelated changes were mixed after Gold.** The tutorial, new cup art and new station art were all uncommitted in one folder. During a QA review, another session changed `lounge.gd`. The reviewer noticed and stated that its results did not cover the change ([QA cup art review, R1](../agent-team/handoffs/2026-12-18-qa-cup-art-review.md)).
- **No full week has been verified** on the Windows package or in the browser by a person ([checklist](status/G4-RELEASE-CHECKLIST.md#required-post-links-and-evidence)).

**What was learned:** one change should be one branch and one commit. A review is only worth something if the files stay the same while it runs, so two agents should not edit the same folder.

## 3. Team & Communication

**What went right**

- **Independent review found what the builder missed.** Three examples:
  - T20: 7 of 39 model requests were over the input limit from Day 4 on, so those guests would have fallen back without reaching the model ([F1](../agent-team/handoffs/2026-12-16-qa-t20-review.md)).
  - T22: a panel's shadow was painted outside its area and tinted a dialogue card ([Finding 1](../agent-team/handoffs/2026-12-16-qa-cup-review.md)).
  - Tutorial: a hint sent the player to a station that refused them ([S1](../agent-team/handoffs/2026-12-17-qa-tutorial-review.md)).
- **Findings changed the agents, not only the code.** Design must now state the worst-case size of a model request. Tech must test what is painted, not only the planned layout ([role revisions](gdd/FINAL-CONFIGURATION.md#53-agents-revised-because-a-handoff-exposed-a-weakness), [`61786da`](https://github.com/columbia-university-ai-games/final-annniway026/commit/61786da)).

**What went wrong**

- **Design joined late.** T18 and T19 were built before there was a Design role. It was agreed on December 8 and committed on December 15 ([`fb538e7`](https://github.com/columbia-university-ai-games/final-annniway026/commit/fb538e7)).
- **Some work skipped the chain.** On December 16 the student skipped two QA re-reviews to finish Gate 4. The tutorial had no Design spec or Tech handoff (note N5 in its review).
- **Decisions were not always written down.** The student made the tutorial because of R1–R3, but this was recorded only on December 18.

**What was learned:** review works best when the reviewer starts fresh and cannot edit. Skipping it can be a fair choice under time pressure, but it needs to be written down, as it was here.

### The agent team

**Production agents**

| Agent | What it did | Limits | Evidence |
| --- | --- | --- | --- |
| **Implementation** (November) | Added deadline regressions and ran the native checks for H001; repaired course CI | One command-line reviewer launch failed before it started and is kept on record | [H001](../dev-agent-history/handoffs/H001-pressure-review.md), [course CI](../dev-agent-history/handoffs/course-ci.md) |
| **Reviewer** (November) | Reproduced the H001 checks with a fresh context and found no blocking defect | Reviewed only; repaired nothing | [H001 review](../dev-agent-history/handoffs/H001-review.md) |
| **Design Lead** | Wrote testable specs for live dialogue, table layout, handed-back glasses and cup panels | Never checked request size until QA found the problem; role revised | [Origin note](../agent-team/handoffs/2026-12-08-student-to-design.md), [T20 spec handoff](../agent-team/handoffs/2026-12-15-design-to-tech-t20.md), [role](../agent-team/roles/design.md) |
| **Tech Lead** | Built T20–T22 and rule 6a with tests and file hashes | Its tests missed painted shadows and request size; role revised | [T20 handoff](../agent-team/handoffs/2026-12-15-tech-to-qa-t20.md), [rule 6a handoff](../agent-team/handoffs/2026-12-16-tech-to-qa-rb.md), [role](../agent-team/roles/tech.md) |
| **QA** | Reviewed T20, rule 6a, T22, the tutorial and the cup art | Cannot judge fun, real devices or real players | [T20](../agent-team/handoffs/2026-12-16-qa-t20-review.md), [rule 6a](../agent-team/handoffs/2026-12-16-qa-rb-review.md), [T22](../agent-team/handoffs/2026-12-16-qa-cup-review.md), [tutorial](../agent-team/handoffs/2026-12-17-qa-tutorial-review.md), [cup art](../agent-team/handoffs/2026-12-18-qa-cup-art-review.md) |

The Implementation and Reviewer contracts became the Tech Lead and QA roles. The producer, art, narrative, data and release roles had no agent and [stayed with the student](../agent-team/other-roles.md). Coding assistants coordinated the roles and edited files directly, including this draft.

**In-game agents**

| Agent | What it does | What it cannot do | Evidence |
| --- | --- | --- | --- |
| **Customer agent** (optional language model) | Chooses which true clue a guest reveals, says it in character, and reacts to the drink | Choose or change the wanted drink, accept a delivery, or touch stock and money | [Configuration §2](gdd/FINAL-CONFIGURATION.md), [live results](../evidence/LIVE-EVALUATION.md) |
| **Agent teammate** (fixed rules, not a model) | Plays a seat with the same inputs as a person | See the hidden drink | [Configuration §3](gdd/FINAL-CONFIGURATION.md), PT-01 finding F2 |

### Decisions the student kept

| Date | Decision | Record |
| --- | --- | --- |
| Nov 30 | Accept H001; approve one paid live run for HPAIR-02 | [H001](../dev-agent-history/handoffs/H001-pressure-review.md), [HPAIR-02](../evidence/AVA-HISTORY-PAIR-2026-11-30.md) |
| Nov 30–Dec 1 | Replace persuasion with guess-the-drink; add a shaker and free-form mixing | [Tracker T18, T19](status/PRODUCTION-TRACKER.md#tasks-through-gold) |
| Dec 8 | Add a Design Lead; nothing goes to Tech until the student confirms the spec | [Origin note](../agent-team/handoffs/2026-12-08-student-to-design.md) |
| Dec 15 | Choose the model, at most 5 calls per guest, and that interrupting a guest costs patience | [T20 handoff](../agent-team/handoffs/2026-12-15-design-to-tech-t20.md) |
| Dec 15 | Choose the room layout and turn the bottle counter into a 6×2 cabinet | [Layout handoff](../agent-team/handoffs/2026-12-15-design-to-tech.md) |
| Dec 16 | Report that a refused drink could only be poured out, and let another guest accept it | [Rule 6a](../agent-team/handoffs/2026-12-16-design-to-tech-rb.md) |
| Dec 16 | "Fix them all" for the T20 findings; accept rule 6a | [T20 review](../agent-team/handoffs/2026-12-16-qa-t20-review.md), [rule 6a review](../agent-team/handoffs/2026-12-16-qa-rb-review.md) |
| Dec 16 | Skip two QA re-reviews to finish Gate 4 | [Shadow fix](../agent-team/handoffs/2026-12-16-tech-to-qa-cup-shadow.md), [cup fixes](../agent-team/handoffs/2026-12-16-tech-to-qa-cup-rect-fixes.md) |
| Dec 17 | Name the Gold candidate and accept defects AD-01 and AD-02 | [Final GDD §19](gdd/FINAL-GDD.md#19-accepted-defects) |
| Dec 17–18 | Make a tutorial in response to R1–R3; ship it, fix S1 first, and ship the cup art after a review | Stated in the development chat. Reviews: [tutorial](../agent-team/handoffs/2026-12-17-qa-tutorial-review.md), [cup art](../agent-team/handoffs/2026-12-18-qa-cup-art-review.md). Final acceptance after the reviews is not recorded yet |

## 4. Tech & Tools

**What went right**

- **The game does not depend on the model.** With no key, a timeout, an invalid reply or a spent budget, the guest uses a written line and play continues.
  - Automated checks cover a missing key, the three-second limit, late replies and call limits ([run_tests.gd](../godot/tests/run_tests.gd)). A week with no key gives the same result as a scripted week.
  - A real network error on November 30 also fell back correctly ([HPAIR-01](../evidence/HISTORY-PAIR-2026-11-30.md)).
- **CI passed on Gold**, `f08266f`: [Final](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296489), [Native Godot checks](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296460) and [Deterministic tests](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296521).
- **Live costs stayed tiny.** Recorded live runs are estimated at about $0.004 in total, plus two failed calls with unknown billing.

**What went wrong**

- **The model has not been shown to improve play.** In the December 15 live run, all 21 turns were accepted. But the model chose the first option in all four turns where two were tied, and mostly repeated the template wording ([results](../evidence/LIVE-EVALUATION.md#t20-live-guess-dialogue-smoke--december-15-2026)). The prompt was then changed, and no later live run is recorded.
- **The browser build has no live model**, because a key cannot be kept safely in a public page. Anyone who plays only there meets scripted guests.
- **Passing tests hid a gap.** QA broke the new cup art on purpose and all 346 interface checks still passed ([C2](../agent-team/handoffs/2026-12-18-qa-cup-art-review.md)).

**What was learned:** a model should have a small job that the rules can check. A test is only evidence if it fails when the thing it covers is broken.

**Still open:** a forced live timeout in the Gold recording (FC-03 in the configuration) is not confirmed.

## 5. Playtesting & QA

**What went right**

- **Findings led to changes.** The release findings R1–R3 prompted the First shift tutorial, which is not yet released or retested with players.
- **One finding went all the way round.** Players could not see what was in a glass (R4). Cup panels were added, and the release session showed that players could now see the contents ([log](../evidence/FINAL-PLAYTEST-LOG.md#4-findings-changes-and-verification)).
- **Outside players disagreed with the automated runs.** Automated weeks always succeeded. People were idle, confused by keys, or did not know they could pour out a drink.

**What went wrong**

- **The main promise was tested too late.** Two outside players first played together in a recorded session on December 17, the day Gold was tagged. By then, R1 could not be fixed and retested.
- **A known problem was left open.** PT-01 showed on November 30 that the Agent teammate does most of the work (F2). The planned fix, T17, was never done.
- **Records were incomplete.** The release session does not record the guest mode, devices or seed, and one earlier session has no date or participants.

**What was learned:** the riskiest claim should be tested first. Here that was two people cooperating, not the rules or the model.

**What three classmates' builds suggested** ([notes](../evidence/FINAL-PLAYTEST-LOG.md#5-three-classmates-gold-builds)). In two of them, the student's advice was the same: show the player more clearly what just happened, at a glove break in one and at a drop between floors in the other. SipDiary 2 had the same kind of problem in R3 and R4, where players could not tell what was in a glass or what to do with a wrong drink. The agent proposed this comparison and the student confirmed it.

**Showcase feedback:** not available yet. One lesson will be added after the showcase.

## 6. Top Three lessons

1. **Test the promise first.** The game promises fellowship, but two outside players were first recorded playing together on the day Gold was tagged. Next time, two people play a rough version in the first week, before more drinks, art or dialogue. *From: Playtesting & QA, R1 and F2.*
2. **Lock content on the Beta date.** New features kept arriving when the work should have been fixes and documents. Gate 4 was late, and so were the Gate 5 documents. Next time, the gate's documents come first and new ideas go on a list for the next version. *From: Process and Production.*
3. **Let agents build and check, and keep the decision.** Fresh reviewers caught real defects, and the best design change came from the student reading a trace and judging that the model had taken over the player's choice. Agents produced evidence; they could not say whether the game was worth playing. *From: Team & Communication, T20 and HPAIR-02.*

The student confirmed all three and singled out the second. In the student's words (December 18, translated from Chinese): "Especially locking content: I have never done this well, so I kept developing new content later on, and it took a lot of time."

## Release state

| Item | State on December 19, 2026 |
| --- | --- |
| Gold | Tag `gold` at `f08266f`, unchanged |
| Gate 4 approval | No decision is posted in the [Gate decisions issue](https://github.com/columbia-university-ai-games/final-annniway026/issues/1) |
| Corrective release | Tutorial, art and cleanup changes were committed on December 19 after a [QA review](../agent-team/handoffs/2026-12-19-qa-final-tree-review.md): not tagged, approved or tested with players |
| Browser build | Updated December 19 from `356169f`, so it is newer than `gold` and includes the tutorial. Scripted guests only ([why](../README.md#run-the-game)) |
| How to run the game | [README](../README.md#run-the-game) and the [native run guide](../godot/README.md) |
| Final Playtest Log | [evidence/FINAL-PLAYTEST-LOG.md](../evidence/FINAL-PLAYTEST-LOG.md) |
