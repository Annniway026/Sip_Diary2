# Bar grid and POS terminal

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p06-0.14.0` · map `bar-grid-pos-v1` · export schema 15 · player policy `local-service-agent-v8`.

## Grid and interactions

BAR_SLOTS defines seven independent 104×104 cells with stable IDs, row/column coordinates, drawing rectangles and player approach positions. Four cells across the upper edge are customer seats BAR 1–4. The right column has BAR 5, BAR 6 and POS TERMINAL at its bottom. BAR_SEATS includes only the six customer nodes; POS never appears in seat assignment, customer routes or the seat state machine. Three dining tables remain available after the bar fills. Daily arrivals remain three.

The upper counter is widened to 104 units and the preparation bench moves down to preserve distinct service/preparation targets. Bar seat service remains inside Shared Work Area. The existing near/far rules, water tap, courtesy-water cups, recipes and washing still apply. Agent approach checks now require the correct workstation area as well as the correct work slot, preventing nearby materials/sink positions from being mistaken for workbench access.

Use E / Enter / gamepad A at the bottom right POS approach. One operator uses it at a time, including when carrying a cup. The in-game panel contains live stock/cash, the three supported menu configurations, End Shift and Close POS. P1 uses W/S and E; P2 arrows and Enter; gamepad D-pad/stick and A, with B to close. Esc closes; mouse buttons also work. Owner movement/service input is blocked while operating the panel, while the teammate and shift clock continue. Every write rechecks the operator, session day, active shift and physical proximity. Closing or shift settlement revokes the session.

## Menu and early closing

Menu changes are allowed at POS during service, retain existing menu validation and do not purchase or charge anything. They affect only later arrivals. Existing requests, confirmed ticket recipes/prices and already-consumed stock remain unchanged. The engine records menu_changed with the operator and old/new menus. Existing pre-shift planning remains available before opening.

End Shift immediately stops arrivals and resolves unpaid guests. Personal deadlines already reached still win; other guests leave with reason early_close. Confirmed unfinished tickets count as lost, unconfirmed guests as departed. Unfinished cups are discarded with stock/waste accounting retained. Served guests leave their used cups dirty. The day settles once, charging one rent; dirty cups/seats persist into the next day. A receipt records endShiftRequested, endedEarly and closedAtSeconds. The display shows the actual closing clock. No second settlement or additional customer admission is possible after closing. Starting the next day clears terminal/early-close state.

## Verification

**97 automated checks pass**, including HTTP delivery of the new POS module and all existing resources. Five POS tests cover exact grid shape, non-seat terminal, six-bar-seat overflow to dining, interaction/proximity/session restrictions, clock continuity, live stock changes by a teammate, atomic menu edits, preserved existing orders, changed later requests, immediate closing, unfinished cup waste, persistent dirty cups and rent/receipt uniqueness. The adapter test reaches POS via normal keyboard movement, opens the real panel, changes the menu, verifies teammate movement while the owner stays at POS, closes early and verifies panel dismissal. It also retains the seven-day 21-payment/21-wash Agent regression. Hardware gamepad and human workload acceptance remain separate.

Actual browser at http://127.0.0.1:4173/: v0.14 Human/Human one-day game bought three portions each of gin, tonic, soda and garnish ($15), then opened normally. Screenshot inspection confirmed four upper grid seats, two right grid seats and the bottom POS terminal. P1 moved to POS with native keyboard controls and E opened the panel. The panel displayed the actual stock (gin/tonic/soda/garnish 3, whiskey 0) and $85 cash. Selecting Highball + Water showed the update acknowledgement while the clock continued. End Shift at approximately 21:15 produced a one-day result with three unconfirmed departures, $15 purchases, $10 rent, $75 final cash, no sales or waste, and Closed early in the receipt; the panel disappeared. This is feature smoke evidence, not human playtest acceptance.

## Creator acceptance

Check all seven grid cells and service positions on the target display. Open POS with either human while the teammate makes a drink; observe stock decrease live. Change the menu while an older request is still active and deliver the original recipe. End a shift with a partly prepared order or dirty cups, review the receipt, then verify dirty cleanup on the following day. Evaluate the terminal's travel cost and layout readability with actual two-player play.
