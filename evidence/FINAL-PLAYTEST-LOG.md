# SipDiary 2: Final Playtest Log

**Updated December 18, 2026, after the 7:00 p.m. Gate 5 deadline.** A development agent compiled this from the repository's evidence and the student's answers. "Not recorded" marks a gap, not a result. Showcase feedback will be added after the showcase.

This log brings together the [Initial](INITIAL-PLAYTEST-LOG.md) and [Update](UPDATE-PLAYTEST-LOG.md) playtest logs, which keep the full session records. In each section, what players did comes before any interpretation.

## 1. Hypotheses

The first three come from the [Initial GDD](../docs/gdd/INITIAL-GDD.md), sections 3 and 4. The fourth comes from the [Final GDD](../docs/gdd/FINAL-GDD.md) response to the G2/G3 feedback.

| ID | Hypothesis | What would show it | Result |
| --- | --- | --- | --- |
| H1 Cooperation | Both players make consequential choices and adapt at least one decision together. A player who only waits is evidence of a design problem. | Handoffs, talk about stock or the queue, both players active | **Not supported so far.** In PT-01 the player mostly watched the Agent teammate on Days 4–7. In the release session the two players barely worked together on Days 1–3. |
| H2 Replay | After a week, teams choose to play another week and name a change to their strategy. | A voluntary second week with a stated change | **Not tested.** No session recorded it. |
| H3 Readable consequences | Players can tell why a drink failed and what to do next. | Recovery without coaching | **Partly contradicted.** In the release session the players did not know a wrong drink could be poured out until they were told (R3). Glass contents became visible after a fix (R4). |
| H4 Customer agent | The model-driven guest gives the player something the Scripted guest does not. | A human comparison of Scripted and Agent guests | **Not tested with players.** PT-01 used Scripted guests, and the guest mode of the release session was not recorded. |

## 2. Sessions, consent and versions

| | PT-01 | Informal session | Release session |
| --- | --- | --- | --- |
| Date | November 30, 2026, 15:00–15:30 | Not recorded; before December 16 | December 17, 2026; time not recorded |
| Participants | Gloria, outside the course | Not recorded | haal and A, both outside the course |
| Consent | Verbal, given before play: to play, be recorded and be quoted | Not recorded | Both agreed to take part and be recorded; consent to be quoted is not recorded |
| Build | `godot-0.3.0`, schema 21, `d0cf4f7` | A build before `39f004d` | `godot-0.5.0`, schema 22, `f08266f` (`gold`) |
| Configuration | Standard, 7 days, Scripted guests; Gloria on the keyboard with the local Agent teammate | Not recorded | 7 days, two human players; guest mode, seed and devices not recorded |
| Coaching | The student named the keys during play | Not recorded | Once: a wrong drink can be poured out |
| Source | [PT-01](INITIAL-PLAYTEST-LOG.md#session-pt-01--november-30-2026) | [Update log](UPDATE-PLAYTEST-LOG.md#earlier-informal-session-before-the-held-cup-panels) | [Update log](UPDATE-PLAYTEST-LOG.md#release-playtest) |

Gloria, haal and A are code names, not real names. They are three different people, so **three external players** took part across G2–G4. The PT-01 record first used the same code name as haal; the student changed it to Gloria on December 18, 2026 to remove the confusion.

The time, devices, controllers and guest mode of the release session were not recorded.

## 3. Observations

### PT-01 (Gloria with the Agent teammate)

- Days 1–3: Gloria was still learning the controls and took a long time to act on a waiting guest. When Gloria hesitated, the Agent teammate started the order itself.
- Days 4–7: Gloria was mostly idle and watched the Agent serve.
- No guest left because patience ran out. Each day ended in under three minutes.
- Afterwards Gloria said that the keys were complicated and hard to remember, that there was little pressure, that playing with the Agent did not feel like cooperation, and that making drinks felt repetitive.

### Informal session

- Players could not see which ingredients they had already added to a glass.

### Release session (haal and A)

- Days 1–3: the players were learning the controls and only just finished three orders a day in time. They barely worked together.
- Days 4–7: the controls were familiar, but they often opened the recipe book, which took a long time.
- After making a wrong drink, they did not know they could pour it out until the student told them.
- They could see the ingredients they had added in the held-cup panel.
- They played all seven days.

## 4. Findings, changes and verification

| Finding | Interpretation | Change it prompted | Verification |
| --- | --- | --- | --- |
| **F1** (PT-01) Controls are hard to remember | Too many action keys, and their meaning varied | T18 reduced the Pilot controls to E, R and Q: [`cede93c`](https://github.com/columbia-university-ai-games/final-annniway026/commit/cede93c) | **Partly.** In the release session, controls still slowed Days 1–3 and were familiar later. The setups differ, so this is not a like-for-like retest. |
| **F2** (PT-01) The Agent does most of the work; little pressure | The Agent acts whenever the human hesitates | None. T17 (Agent pace and daily load) was planned and not done | **Open.** The release session had two humans, so it did not test this |
| **F3** (PT-01) Preparation feels repetitive | All drinks shared one sequence | T18 added a shared shaker and free-form mixing; T19 added guessing the drink: [`cede93c`](https://github.com/columbia-university-ai-games/final-annniway026/commit/cede93c), [`0e6fbbc`](https://github.com/columbia-university-ai-games/final-annniway026/commit/0e6fbbc). T19 was mainly prompted by [HPAIR-02](AVA-HISTORY-PAIR-2026-11-30.md), not by PT-01 | **Not verified.** No player was asked about repetition again |
| **R4** (informal) Glass contents not visible | The game did not show the contents | T22 held-cup panels: [`39f004d`](https://github.com/columbia-university-ai-games/final-annniway026/commit/39f004de6911d2894a4360e4cffb7b1b97a6c495) | **Verified.** In the release session, haal and A could see what they had added |
| **R1** (release) Little teamwork on Days 1–3 | Early days give two players no reason to split the work | First shift tutorial. It teaches the controls before Day 1. It does not change the workload or require teamwork | **Not verified with players** |
| **R2** (release) Recipes looked up often | Recipes are looked up, not learned in play | First shift tutorial. It walks through one recipe, Sparkling Water; the other seven are still looked up | **Not verified with players** |
| **R3** (release) Did not know a drink can be poured out | Pouring out is not signposted | First shift tutorial. It explains the Sink, but only when a player spoils the practice drink. The normal week has no new hint | **Not verified with players** |

**Decision on R1–R3.** The student made the First shift tutorial because of these three findings (stated December 18, 2026). It responds to part of each one, as the table says. Whether it helps needs a new session with players.

### Checks on the tutorial, without players

The tutorial is a candidate for a corrective release and is not in `gold`. These are automated and agent checks. They do not show that a new player understands it.

- An independent QA review found no blocking defect and one that should be fixed, **S1**: after filling the order glass at the water tap, the hint sent the player to a station that refused them.
- The hint was fixed and four checks were added. The new hint check failed before the fix and passed after it. QA re-reviewed the fix and marked S1 resolved.
- Results after the fix: native 879, UI 346 and pressure 21 checks, 0 failures.
- Record: [QA tutorial review](../agent-team/handoffs/2026-12-17-qa-tutorial-review.md).

## 5. Three classmates' Gold builds

This section is taken from the student's written replies to three classmates. Classmates are not named; each build is identified by its game. Dates, version numbers and play time were not recorded.

### Build 1: Before the Cut

- **What the student did:** played the game and questioned patients by speaking aloud in their own words.
- **What the student noticed:** the animations, the small details around the clinic and the art style looked like parts of one world.
- **Specific moment:** asking a patient a question out loud. It felt like really interviewing them to find out what had happened.
- **Interpretation:** the consistent style sold the feeling of a night shift at an underground clinic, and free speech made the player feel like the investigator.
- **Problems or suggestions:** none given. The student supported Gold approval.

### Build 2: Box Quick

- **What the student did:** watched the recording and played on a phone.
- **What the student noticed:** the controls were quick to pick up, and the student wanted to keep playing once they were familiar. It felt polished on mobile.
- **Specific moment:** in the recording, a playtester went from recognizing Rookie's patterns to anticipating how Club Boxer would respond.
- **Interpretation:** learning each opponent's patterns is what makes the opponents feel different.
- **Suggestion:** test whether a clearer glove-break cue helps new players tell what happened in the middle of a round. The student supported Gold approval.

### Build 3: Shadow Masque

- **What the student did:** played the browser build and backtracked near a gap.
- **What the student noticed:** the screen flashed briefly, and the platform next to the character looked different.
- **Specific moment:** after the flash, the student could not tell whether the character had dropped to another floor or the platform itself had changed.
- **Interpretation:** the change of view around a drop does not show the player where they now are. The student liked the idea of disguising yourself as a guard during a duel.
- **Suggestion:** a clearer camera transition around drops.

## 6. Showcase feedback on SipDiary 2

**Not available yet.** As of December 18, 2026, the date the instructor set for the showcase had not arrived (stated by the student). This table will be filled in afterwards, without names.

| From | Build they saw (browser, native or recording) | What they did or said | Your interpretation | Action or decision |
| --- | --- | --- | --- | --- |
| | | | | |
| | | | | |
| | | | | |

## 7. Limits

- The sessions are few and small. They point to problems; they do not measure how common they are.
- Both full sessions included coaching, and key setup details are missing from the release session.
- No session compared Scripted and Agent guests, so this log supports no claim that the model improves play.
- Automated runs finish the week successfully. That shows that the rules work, not that the game is fun or clear.

## 8. Recommendations for a next version

1. **Test the tutorial with two new players, without coaching.** Count wrong key presses and the time to the first served drink. This retests F1 and R3.
2. **Give Day 1 a task that needs both players**, then watch for handoffs. The tutorial does not do this. This addresses R1 and H1.
3. **Show the steps of a chosen recipe next to the glass**, and count how often players open the book. This addresses R2.
4. **Add a short hint for pouring out a wrong drink** during the normal week. This addresses R3.
5. **Compare Scripted and Agent guests with the same players**, and record questions asked, patience left and tips. This tests H4.
6. **Fill in a fixed session sheet before play starts**: build, guest mode, seed, devices, consent and prior experience. Several of these are missing from the release session.
