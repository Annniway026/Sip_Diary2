# Full-page planning and Tutorial entry — November 28, 2026

Build `p07-0.15.1`; export schema remains 16. Existing P07 customer-agent integration is preserved.

## Change

Planning is a sibling of setup and gameplay, using the same setup panel styling and viewport-aware minimum height. While planning, gameplay/map/diagnostics are hidden. The page contains day number, menu, current stock, directly editable purchase amounts, menu arrows, quantity buttons, live budget totals and both confirmations. Independent keyboard/gamepad row cursors now highlight HTML rows; the old canvas planning overlay is removed. Screen changes focus the visible planning page or bar automatically. Pause/export/reset are reachable from planning. Tutorial is a disabled setup button with a short coming-soon note; no tutorial flow, lessons or control-scheme commitment was added.

## Automated verification

105/105 tests pass, including loopback resource loading. The adapter exercises the new page visibility, menu and quantity buttons, direct number entry, budget rejection, independent P1/P2 cursors, invalidated confirmation after an edit, keyboard confirmation, transition to gameplay, next-day planning and return to setup. Existing full-week player/customer-Agent fallback and service regressions still pass. Served HTML checks the separate planning container and disabled Tutorial entry.

## Actual browser verification

At http://127.0.0.1:4173/, the setup page showed the disabled Tutorial · Coming soon entry. Start displayed only Plan tonight’s bar, with the same gradient panel and a responsive two-column ingredient grid; no game map or service diagnostics were visible. A button added one gin; typing 3 into tonic committed immediately. Menu next/previous buttons changed and restored the menu. Native S/D selected the Gin row for P1 and raised it to two, with $7 purchases and $93 remaining.

P1 confirmation changed to Confirmed; another gin edit cleared that vote. After setting soda and garnish to three, P1 confirmed by button. P2 used six Arrow Down presses and Enter on the confirmation row. The planning page hid, gameplay appeared and the shared stock/cash showed gin/tonic/soda/garnish 3 and $85, matching the $15 purchase. Reset returned to setup with the Tutorial entry still disabled. Hardware gamepad and human usability acceptance were not part of this browser check.
