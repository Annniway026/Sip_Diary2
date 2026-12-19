# SipDiary 2 — Update Playtest Log draft

## G2/G3 finding → revised encounter

In PT-01 on November 30, one external player took time to act on waiting guests, received coaching on the keys and mostly watched the local Agent teammate serve on Days 4–7. PT-01 F1 identifies control recall as a problem worth retesting. The later build consolidated interaction around E / Enter / gamepad A, with a dedicated ask/add action and shake action. The first guest encounter is the proposed retest. [PT-01 observations and findings](INITIAL-PLAYTEST-LOG.md) · [Current controls](../godot/README.md#controls)

- **Build and date** December 17, 2026, on the UI-update build (`f08266f`, `gold`; same game files as `a2d7410`), `godot-0.5.0`. Same session as the release playtest.
- **Task** Ask the player to greet a guest, decide whether to ask for a clue, and take and serve an order. Start with the instructions a player would ordinarily receive.
- **Observation** Both players spent Days 1–3 learning the controls and only just finished three orders a day within the time limit.
- **Finding and verification** Control recall (PT-01 F1) still slowed the first three days, and the players became familiar with them later in the week. Unlike PT-01, both seats were played by external players rather than one player with the local Agent teammate, so the comparison is not like for like.

## Earlier informal session (before the held-cup panels)

Before T22's held-cup panels were added on December 16 ([`39f004d`](https://github.com/columbia-university-ai-games/final-annniway026/commit/39f004de6911d2894a4360e4cffb7b1b97a6c495)), the student ran a less formal session. Its date, participants and exact build were not recorded; the student recalls it as distinct from the December 17 release session below.

| Finding | Observed behavior and consequence | Build and reproduction steps | Interpretation and owner | Change and verification |
| --- | --- | --- | --- | --- |
| R4 · While mixing | The players could not see which ingredients they had already added to the glass, so they did not know how far along a drink was. **Could continue; brief confusion.** | A build before `39f004d`; add ingredients to a glass and look for its contents | The glass contents were not shown to the player. Owner: Tech (spec by Design) | Fixed by T22 held-cup panels in `39f004d` ([HELD-CUP-PANEL-SPEC.md](../design/HELD-CUP-PANEL-SPEC.md)), with the held-cup art revised in `a2d7410`; included in `f08266f`. Retest: the December 17 release session below, on `f08266f`: the players could see the ingredients they had added in the held-cup panel. **Verified** by the student's observation |

## Release playtest

**Status.** PT-01 establishes one external participant. The release session took place on December 17, 2026 with two external participants, **haal** and **A**, recorded by the student. They are distinct from the PT-01 participant (code name Gloria), which brings the G2–G4 total to three external players. Use a second distinct external participant across G2–G4 and record the release session after Alpha and before the Gold recording. If the same session covers the revised encounter and release playtest, link the two observations.

| Session field | Record |
| --- | --- |
| Date/time and relation to Alpha/recording | December 17, 2026 (time not recorded). The combined Alpha/Beta check build `f08266f` was designated the same day; the [Gold recording](https://drive.google.com/file/d/1WuKEYOU9F1RxsKf9UUcH5A5m0iXb7w5r/view) was added later the same day. |
| Participant and consent | **haal** and **A** (anonymous IDs), both outside the course. Both agreed to take part and to be recorded. Prior familiarity is not recorded. |
| Build and setup | `f08266f` (`gold`; game files identical to `a2d7410`), `godot-0.5.0`, export schema 22. Full seven-day week, two local human players. Device, controller modes, seed and customer mode not recorded. |
| Task and coaching | The players played all seven days. One coaching moment: the student told them that a wrong drink can be poured out. |
| Evidence | The student's observation notes, summarized below. No footage or export reference recorded. |

Record the player’s actions and the immediate result before interpreting the cause. Classify each finding by its observed consequence, such as unable to continue, could continue after recovery, or brief confusion with no missed service.

| Finding | Observed behavior and consequence | Build and reproduction steps | Interpretation and owner | Change and verification |
| --- | --- | --- | --- | --- |
| R1 · Days 1–3 | The players were still learning the controls and only just completed three orders a day in time. They barely worked together. **Could continue; slow service.** | `f08266f`; Days 1–3 from a new week | The game does not yet give two players a reason to split work early on. Owner: Design | Pending; no change made |
| R2 · Days 4–7 | Once the controls were familiar, the players still did not know the recipes and often opened the recipe book to check them, which took a long time. **Could continue; slow service.** | `f08266f`; any order on Days 4–7 | Recipes must be looked up rather than learned in play. Owner: Design | Pending; no change made |
| R3 · During service | After making a wrong drink, the players did not know they could pour it out until the student told them. **Could continue only after coaching.** | `f08266f`; make a drink that does not match the order | Discarding a drink is not signposted. Owner: Design | Pending; no change made |

**Proposed handling of R1–R3 (draft by the development agent, December 17; the student decides).** Content is locked at `f08266f`, and any code change now needs a corrective release with its own tag, tests and approval in the gate issue. So the draft proposes no fix before the post:

| Finding | Proposed decision | Reason | Possible later change |
| --- | --- | --- | --- |
| R1 players barely coordinated on Days 1–3 | Defer; disclose | Players could still serve, and the same pattern is tracked as risk R04. Fixing it is a design change, not a bug fix | Give early days a task that needs both players, for example one stays at the bar while the other mixes |
| R2 recipes looked up in the book | Accept for this release; disclose | Service continued; the book is the intended reference, and it is open while the clock runs | Show the target recipe's steps in the held-cup panel or a short recipe card at the cabinet |
| R3 did not know a wrong drink can be poured out | Defer; disclose | Players recovered once told; no rule is broken | A short hint on the held-cup panel when the glass matches no recipe, naming the key that empties it |

**Student decision, December 18, 2026** (development chat, translated from Chinese): "The beginner tutorial was made because of R1–R3." Recorded as: the First shift tutorial is the response to R1–R3, for a corrective release. It is not in `gold` and has not been retested with players. The proposals above are kept as the earlier draft.

**One fix for the recording.** R4: in the earlier informal session, players could not see what they had added to a glass. Fix: T22 held-cup panels (`39f004d`), included in `f08266f`. Retest: the December 17 release session on `f08266f`, observed by the student: the players could clearly see the ingredients they had added in the held-cup panel.
