# P02 — Simultaneous local input spike

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Implementation date: November 19, 2026. Build: `p02-0.2.0`.

Status: **Keyboard acceptance passed (creator report + reviewed session JSON); physical gamepad acceptance pending.** Instructor feedback has not arrived. The creator authorized this bounded P02 spike; this does not record a course G1 approval. See the [November 19 keyboard evidence review](../../evidence/P02-keyboard-test.md).

This document records the historical P02 input baseline. The current app extends it with P03 service actions; follow [P03 acceptance](P03-ACCEPTANCE.md) to test the current build. The seven P02 core regression tests retain the original independent station acknowledgements. All interface text, test assertions, and manual test instructions are now in English.

## Run

Node.js 22 or later. No packages, install step, API key, or network access required.

```powershell
npm start
```

Open `http://127.0.0.1:4173` in a desktop browser, then click the bar. Keep the terminal running. Stop the server with Ctrl+C. The server listens only on loopback. If port 4173 is occupied, set `$env:PORT = '4174'` before starting and use that port.

```powershell
npm test
```

## Controls and behavior

| Player | Move | Interact |
| --- | --- | --- |
| P1 | WASD | E |
| P2, default | Standard-mapped gamepad left stick / D-pad | South face button (A on Xbox, Cross on PlayStation) |
| P2, selectable fallback | Arrow keys | Enter |

Connect a gamepad and press a button so the browser exposes it. The first connected standard-mapped device is assigned exclusively to P2; its index/name appear on screen and in device-change logs. Nonstandard devices remain unsupported. Missing/disconnected controllers produce neutral input. Keyboard fallback requires selecting it explicitly; it never silently takes over P2.

Both players start within a station's dashed interaction radius. Press once to trigger one independent acknowledgement, count, and brief floating message. Release before triggering again. Interacting outside range displays a failure message and emits `interaction_missed`. Movement is continuous and diagonal-normalized. Player overlap is allowed for this spike.

Pause and window/background focus loss suspend simulation and clear keyboard state. Held gamepad interaction cannot retrigger on resume until released. Toolbar focus does not send gameplay keys. Click the bar to return keyboard focus. **New round** clears this round's in-memory evidence; export first to keep it.

## Manual acceptance steps

1. Open the page, select the P2 input mode matching the actual device, and click the bar to focus gameplay.
2. Have two people control P1 and P2 and move simultaneously for about two seconds. Confirm both characters move, the "Time moving together" counter increases, and the log contains `dual_move_start` / `dual_move_end`.
3. Return each player to their station and press interact. Both success counters should increase, with separate `P1 OK!` / `P2 OK!` messages in the original P02 spike. Use **New round** to restore starting positions.
4. Coordinate a simultaneous interaction. If both press edges land in the same simulation frame, expect dual-interaction feedback, two `interaction` events with the same `frame`, and one `dual_interaction` event. Human presses may land on adjacent frames; retry as needed. Adjacent frames do not count as a same-frame success.
5. Have one player hold interact while the other releases and presses it several times. The second player must continue interacting independently; the player holding the button should trigger only once.
6. Pause and try input, then switch windows. Characters and counters should stop, with no stuck keyboard movement after resuming. Disconnect the gamepad: P2 should stop. Reconnect it or explicitly select the keyboard fallback.
7. Click **Export JSON log** to save the current round. Record 15–30 seconds showing simultaneous movement, interaction feedback, counters, and logs. Use the recording and JSON together as actual-device acceptance evidence.

If a shared keyboard loses key combinations due to keyboard rollover/ghosting, use keyboard + gamepad. A logical test cannot establish physical keyboard or controller compatibility.

## Evidence and honest limits

- `npm test` covers same-frame movement and two distinct station interactions; keyboard + simulated standard gamepad; independent edge triggers; held-button suppression; deadzone/D-pad/disconnect; range failure; movement normalization; and overlap interval logging.
- A simulated DOM test exercises the actual app event wiring, screen text, pause/focus, and exported JSON. This is **automated simulation**, not a rendered browser or physical gamepad result.
- Automated result on November 19: **8/8 tests passed** on Node.js 22.9.0. JavaScript syntax checks passed. After restarting the preview outside the network sandbox, HTTP checks returned 200 for the page and all three assets; `/.git/config` returned 404.
- Assistant browser verification was initially blocked by local connectivity and detected user input. The creator subsequently reported keyboard testing passed and supplied `P02_test.json`; review confirms simultaneous movement and two same-frame dual interactions. See the [evidence review](../../evidence/P02-keyboard-test.md).
- Physical gamepad testing remains pending. No recording or participant count was supplied. The keyboard result is accepted from the creator's report with log support; it does not establish gamepad compatibility.

| Item | Result / evidence |
| --- | --- |
| Actual browser/version and keyboard | Chrome 157 / Windows user-agent; creator-reported keyboard pass; keyboard model unspecified |
| Controller model / browser mapping | Pending |
| Both player streams move concurrently | Passed in keyboard capture: 0.6999 s cumulative across four intervals; participant count not recorded |
| Both interactions succeed concurrently | Passed in keyboard capture: frames 2837 and 4421; P1 10 / P2 14 total successes |
| Focus / pause / reconnect | Keyboard pause/resume events captured; full manual focus checks and physical controller reconnect remain unverified |
| Creator acceptance and next action | Keyboard test passed per creator; test physical gamepad next |

Logs are held in memory until export; reloading or starting a new round discards them. An export includes session/build IDs, UTC start/export times, browser user-agent, chosen input mode/device changes, player/station IDs, frame, active milliseconds, movement samples, and interaction counters. Console logs mirror key events. Nothing is uploaded or persisted automatically. A downloaded file is the session capture, not proof by itself that two humans operated it.

## Scope and handoff

This is a clean HTML Canvas / JavaScript input spike. Cocos Creator 3.8.8 remains a candidate, not an implemented engine decision. The pure `src/core.js` model separates input snapshots and deterministic ticks from browser rendering so the behavior can guide a later Cocos TypeScript implementation. There are no external assets or dependencies. Original vector-like shapes are drawn with Canvas primitives and system fonts.

The interaction stations acknowledge input independently and immediately. They do not consume stock, claim objects, prepare actual drinks, or pay orders. Ownership/conflict rules belong to P03. The next task should begin after reviewing this spike's real-device evidence and deciding whether to retain the browser scaffold or port it to Cocos.
