# P04 Player-Agent Coordination — Playtest Finding and Fix

**Later UI decision, p04-0.4.3:** The creator requested removing pre-session task definitions and task/next-plan/destination displays, and reported a plain-text page. Those v0.4.2 interface additions described below are historical. Controller selection remains; fixed tray/return-to-MIX behavior stays internal. Intention events remain in exports but are hidden from the page log. Schema 6 omits the user-selected team plan. Relative URLs, an index route, startup error messages and actual HTTP resource/MIME tests address loading failure paths. Thirty-one checks pass with loopback permission; real-browser visual acceptance and the precise cause of the earlier page remain unverified.

Recorded November 25, 2026 from the creator's supplied chat excerpt. The complete JSON, device details, participant eligibility, consent and exact source build header were not supplied. This is a creator-reported observation and partial trace analysis, **not a qualifying external playtest record**. Event shape matches the prior local player policy; no live model behavior is involved.

## Observation before interpretation

The creator reported that a human cannot easily tell what an Agent intends to do, so both may attempt the same task, and that P1/P2 appear connected during movement.

| Supplied event | Directly observed record |
| --- | --- |
| Frame 1860, 30,982 ms | Both inputs move left. P1 x=390.9646 and P2 x=454.1354, approximately 63.17 pixels apart |
| Frame 1870, 31,149 ms | Agent P1 prepares order-14/drink-14; holder/owner P1; cash 179 |
| Frame 1871, 31,166 ms | Agent P1 passes the same drink; holder/owner P2 |
| Frames 1875–1920 | Both move right with nearly identical inputs and approximately 63.23 pixels separation |
| Frame 1934, 32,216 ms | Agent P2 delivers the same drink; cash increases from 179 to 194; separation approximately 60.56 pixels |
| Frame 1936, 32,249 ms | Agent-driven close charges 10 rent; final cash 184 |

The excerpt shows one preparation, one pass, one delivery and one rent action. It does not demonstrate duplicate preparation/payment, and it does not show actual avatar overlap: the displayed radius is 18 pixels, so a roughly 60-pixel center separation exceeds their combined diameter. Duplicate intentions remain a reported usability concern, distinct from an accounting failure.

## Cause established by source inspection

The v1 policy makes an empty-handed player target the moving holder's position plus a fixed offset, without distinguishing a maker who has already handed off from a server waiting to receive. Therefore P1 follows P2 to SERVE after passing, and the next order can make the pair travel back together. There is no visible task agreement or forward intent beyond movement/holding counters.

## Change in p04-0.4.2

- Add a pre-session preparation/delivery agreement. Either P1 or P2 can prepare; the other collects/delivers. Tasks can swap only between orders or outside service, not mid-order.
- Agent maker prepares at MIX, stages at a fixed TRAY approach, and returns to MIX after handoff. Agent server waits at a separate fixed TRAY approach, picks up and goes to SERVE. Neither targets the teammate's moving position.
- Keep direct human passes legal. If a human prepares despite the nominal task agreement, the Agent yields to a same-frame human interaction, then takes the complementary role based on who actually made the drink.
- Show a shared task plan, per-player task/Agent next-intent text, and a matching destination marker. Log `agent_intent` changes with task, target, order and policy, and log `team_roles` changes. Export schema 5 carries the latest team plan; session start and role-change records preserve its history.
- Keep deterministic engine validation of ownership, ingredient use and payment. Task agreement coordinates the bot; it does not remove a human's ability to interact or invent a second drink.

This fix removes policy-driven tethering. It does **not** add solid-body collisions: a human can still walk through another avatar. No stronger collision claim is made from this trace.

## Verification and next observation

`npm test`: 30 passing deterministic tests after the policy change. New regressions reconstruct the post-pass positions and assert that P1 heads back toward MIX rather than right after P2; verify fixed/separate tray approaches; verify same-frame Agent yielding to a human; verify reversed preparation/delivery and blocked mid-order swapping. Existing full-week and mixed service tests pass with tray pickup/delivery through normal validation.

The simulated-DOM check covers visible task text, role-change logs and export metadata. It is not real-browser visual inspection or proof that the new coordination feels clear. Next manual test: ask a human, without coaching, to state the Agent's next task before it happens; observe whether they can use TRAY without following the Agent, repeat with reversed roles, and record confusion or unnecessary waiting. Preserve any unchanged problem as an open question.
