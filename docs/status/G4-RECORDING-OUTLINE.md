# SipDiary 2 — Gold recording outline (draft)

Draft by the development agent, December 17, 2026. The student records, narrates and decides what to keep. Target length 4:30 (the assignment allows 3–5 minutes). It follows the "Recording coverage" list in the [G4 checklist](G4-RELEASE-CHECKLIST.md#recording-coverage).

**Build to record:** the `gold` tag, commit `f08266f`, build string `godot-0.5.0` / schema 22. Record the native Windows build so the live model can take part. The browser build uses scripted guests only.

## Before recording

1. Check out `gold` or use the packaged `godot/build/gold-windows/SipDiary2.exe`. Show the commit or tag on screen once: in the terminal, or on the GitHub tag page.
2. Set the live model variables ([godot/README.md, Optional Agent guests](../../godot/README.md#optional-agent-guests)) and switch guests from **Scripted** to **Agent + fallback** in the title screen Settings. Each run costs money; stay inside the $0.25 per-process reservation.
3. Plan the forced failure: turn off Wi-Fi (or unplug the network) during one guest's turn. The adapter records `network-error`, and the connection banner at the top left of service shows the fallback status. A `timeout` is any reply slower than 3 s and cannot be forced reliably by hand.
4. Open these tabs ahead of time: the [Update Playtest Log](../../evidence/UPDATE-PLAYTEST-LOG.md), the [Final Configuration role chains §5.2–5.3](../gdd/FINAL-CONFIGURATION.md#52-three-role-chains-with-the-students-decision-on-each-handoff), the course repository's Actions page filtered to `f08266f`, the [live evaluation ledger](../../evidence/LIVE-EVALUATION.md) and [Final GDD §19](../gdd/FINAL-GDD.md#19-accepted-defects).

## Segments

| Time | Show | Say (the student's own words; points to cover) |
| --- | --- | --- |
| 0:00–0:20 | Title screen, then the `gold` tag page | The game in one line: two players run a bar for a week and guess what each guest wants from hints. This is the proposed Gold build `f08266f`. |
| 0:20–1:30 | One evening with Agent guests: greet, ask for a clue, mix, serve, the reaction, the settlement list | Point out what the model does: it picks which true clue to reveal and says it in the guest's voice. The engine owns the target, cash, stock and tips. |
| 1:30–1:55 | Turn off the network during a guest's turn; the guest still gives a clue; the status banner shows the fallback | Model unavailable means the guest gives the scripted line with the same clue. Play continues. |
| 1:55–2:10 | Skip to the week result (or cut from a prepared full week) | Start to end in one run, as the checklist asks. |
| 2:10–2:50 | Update Playtest Log: the December 17 session, R1–R3, then R4 | Two external players, haal and A. State what they did before giving the cause. R4: they could not see what was in the glass. Fixed by the T22 held-cup panel; in the retest they could see the added ingredients. Show the panel in game. |
| 2:50–3:30 | Final Configuration §5.2–5.3 | Three roles (Design → Tech → QA) and the student's decision on each handoff. Two agents were revised because a handoff exposed a weakness: Design for request sizing, Tech for paint outside its rect. |
| 3:30–3:55 | Actions page for `f08266f` (three green runs), then the live ledger with failures | Deterministic CI passes on the candidate. Live results include failed and unavailable runs, with cost. |
| 3:55–4:15 | Final GDD §19 | Accepted defects: AD-01 proportions not modeled; AD-02 restocking. Why each can ship: the service and accounting rules still hold. |
| 4:15–4:30 | Back to the title screen | Request Gold approval for `gold` / `f08266f`. If Hold: the corrective work would be [student's choice, for example R3's empty-glass hint and AD-02], released with its own tag, tests and approval in the gate issue. |

## Not covered by this draft

- The live evaluation on `f08266f` has not been run yet (Final GDD F01). Record its results in the ledger before the 3:30 segment, including any failures.
- The browser build and the late post are not in the checklist's coverage list. Mention them only if the student wants to.
