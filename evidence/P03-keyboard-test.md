# P03 acceptance — November 19, 2026

Result: **P03 passed per creator report, supported by reviewed keyboard-session evidence and the existing 16 passing automated checks.**

Source: creator-supplied `p03.json`, retained in Downloads, not copied into the repository. SHA-256: `8012FF391794E1FD9383164963DEB1B51BC93F4FC08C0A9ACEE109F931C5BA3E`.

Build: `p03-0.3.0`; schema: 2; session: `9affbe50-7b65-40a5-8e6c-85f44ba84b41`. Capture: November 19, 2026, 15:36:01–15:36:51 America/New_York (20:36:01–20:36:51 UTC). P2 mode: keyboard. User-agent reports Chrome 157 on Windows NT 10.0. Keyboard model and participant count were not recorded.

## Verified sequence

All five successful actions reference the same `order-1` and `drink-1`.

| Frame | Active time | Action | Result |
| --- | --- | --- | --- |
| 404 | 6733 ms | P1 prepares | Gin 0, Tonic 0; holder and order owner P1; cash $0 |
| 731 | 12183 ms | P1 passes | Holder and order owner P2; cash $0 |
| 1278 | 21299 ms | P2 places on tray | Holder `tray`; owner null; cash $0 |
| 1450 | 24166 ms | P2 picks up | Holder and order owner P2; cash $0 |
| 2137 | 35616 ms | P2 delivers | Holder `customer`; owner null; order paid; cash $12 |

The final summary has exactly one $12 payment, attributed to P2, matching the single delivery. Stock remains zero for both ingredients throughout the successful action records. P1's two and P2's three successful interactions match the summary counters. Order ownership matches the player holder, or is null while on the tray/with the customer. Summary handoffs is 2: direct pass plus a pickup by a player other than the maker; it does not imply two direct passes.

The capture contains 66 records: 56 movement samples, five successful interactions, one session start, one simultaneous-movement interval (0.0999 active seconds), one pause, and one export. Export occurs paused at frame 2687 / 44782 active ms.

## Acceptance and coverage

The creator reported P03 passed. The capture directly supports a completed cooperative service path with passing, tray placement/pickup, consistent ownership, and one payment. Its final state and event counters pass consistency checks.

This particular capture contains no rejected interactions, same-frame conflicting actions, reverse-role order, gamepad-device events, or resume after pause. Conflict handling, atomic missing-stock rejection, reverse roles, and duplicate-payment protection are supported by the existing automated tests rather than this single capture. Physical gamepad compatibility remains unverified. No recording was supplied. These evidence limits do not change the creator's reported P03 acceptance.
