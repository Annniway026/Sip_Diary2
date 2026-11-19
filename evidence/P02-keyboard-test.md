# P02 keyboard acceptance — November 19, 2026

Result: **Keyboard mode passed, as reported by the creator and supported by the supplied session log. Physical gamepad testing remains pending.**

Source: creator-supplied `P02_test.json`, retained in Downloads (not copied into the repository). SHA-256: `A50F9A1CC3225D7CF74BC84FB8FE49C5EA5C8F5CFE1BE75AAC8C87C550E31914`.

Build: `p02-0.2.0`; schema: 1; session: `be5184f5-64b5-4e70-8347-d631d8bbca5b`. Capture: November 19, 2026, 15:04:27–15:08:15 America/New_York (20:04:27–20:08:15 UTC). Reported browser: Chrome 157 on Windows 10/11 (Windows NT 10.0 user-agent); exact keyboard model unspecified. The session starts with P2 in `keyboard` mode and contains no mode-change or gamepad-device events.

## Checked evidence

| Criterion | Observed record |
| --- | --- |
| Both players move simultaneously | Four `dual_move_start` / `dual_move_end` intervals; 0.6999 active seconds cumulative; three movement samples contain nonzero input for both players |
| Both interactions trigger in one frame | Frame **2837**, active time **47247 ms**: P1 → `mix`, P2 → `serve`, plus `dual_interaction` |
| Repeat same-frame interactions | Frame **4421**, active time **73624 ms**: P1 → `mix`, P2 → `serve`, plus `dual_interaction` |
| Independent successful interactions | P1: **10**; P2: **14**. Individual interaction records and final player counters agree with the exported summary |
| Out-of-range feedback path | One `interaction_missed` event |
| Pause lifecycle | Pause and resume at frame **4710**, active time **78440 ms**; final pause and export at frame **6149**, active time **102423 ms** |
| Log capture | 168 records; summary's two dual interactions match both same-frame event groups |

The creator reported the keyboard test passed, including the on-screen experience. Log review confirms simultaneous player streams and interactions. No screen recording was supplied; human participant count, keyboard model, held-key behavior, and visual details cannot be independently established from JSON alone. Focus/suspend events are present, but the log alone does not establish every manual focus-loss check.

## Remaining acceptance

Test P1 keyboard + P2 physical standard-mapped gamepad: simultaneous movement and interaction, stick deadzone / D-pad / south button, holding and releasing interaction, unplug/reconnect, and pause/focus recovery. Export a separate session log and record the controller model. Keep P02's keyboard result passed while this hardware path remains pending.
