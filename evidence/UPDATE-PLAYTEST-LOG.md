# SipDiary 2 — Update Playtest Log draft

## G2/G3 finding → revised encounter

In PT-01 on November 30, one external player took time to act on waiting guests, received coaching on the keys and mostly watched the local Agent teammate serve on Days 4–7. PT-01 F1 identifies control recall as a problem worth retesting. The later build consolidated interaction around E / Enter / gamepad A, with a dedicated ask/add action and shake action. The first guest encounter is the proposed retest. [PT-01 observations and findings](INITIAL-PLAYTEST-LOG.md) · [Current controls](../godot/README.md#controls)

- **Build and date** [Commit SHA, build label, date/time and mode.]
- **Task** Ask the player to greet a guest, decide whether to ask for a clue, and take and serve an order. Start with the instructions a player would ordinarily receive.
- **Observation** [Actions in order, misinputs or pauses, and when any coaching occurred.]
- **Finding and verification** [What changed since PT-01, how the player responded, and what remains unclear. Record any differences such as scenario or teammate mode that affect the comparison.]

## Release playtest

**Status.** PT-01 establishes one external participant. On December 17, 2026 the student reported that the release session with a second distinct external participant has taken place, on the combined Alpha/Beta check build `f08266f` (`gold`). The fields below are not yet filled in from that session. Use a second distinct external participant across G2–G4 and record the release session after Alpha and before the Gold recording. If the same session covers the revised encounter and release playtest, link the two observations.

| Session field | Record |
| --- | --- |
| Date/time and relation to Alpha/recording | [Session date/time, Alpha build/date, recording date] |
| Participant and consent | [Anonymous participant ID, external status, prior familiarity, consent to play and any permission to record or quote] |
| Build and setup | [Commit SHA and build string, device/OS, controller modes, scenario, number of days, seed if available, customer mode and model/config when applicable] |
| Task and coaching | [Given instructions, who played each seat, exact point any help was given] |
| Evidence | [Consented footage timestamp or observation notes, log/export reference] |

Record the player’s actions and the immediate result before interpreting the cause. Classify each finding by its observed consequence, such as unable to continue, could continue after recovery, or brief confusion with no missed service.

| Finding | Observed behavior and consequence | Build and reproduction steps | Interpretation and owner | Change and verification |
| --- | --- | --- | --- | --- |
| [ID and moment] | [What the player did, what happened, consequence category] | [SHA, starting state, inputs in order] | [Likely cause and assigned owner] | [Fix commit and retest, or pending and reason] |

**One fix for the recording.** [Finding ID, original behavior, fix commit, retest build and observed result. State who verified it and by what method.]
