# Island layout and seat interaction revision

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p06-0.12.0` · map `island-dining-v2` · export schema 13 · player policy `local-service-agent-v6`.

## Current layout and rules

The 1440×900 continuous map replaces the former side-by-side rooms. The upper half contains Dining Area and three perimeter tables. The lower half contains Shared Work Area, with an island counter across its upper and right edges. BAR 1 is at the upper edge; BAR 2 is at the right edge. Both can be ordered from, served and cleared while the player remains inside the work area. Tables require carrying the drink/dirty cup outside the work area and approaching the table's service position. Daily arrivals remain exactly three (0, 18, 36 seconds).

On entering, a guest reserves the first available bar seat. When both bar seats are unavailable, they choose the first available dining table. Empty and Clean are available; Occupied, Eating and Dirty are excluded. If all seats are blocked the guest waits by the entrance with patience continuing, and retries when a seat becomes available. Each reservation stores seat ID/kind, customer ID and order ID. Routes use waypoints in public aisles, avoid the work area and table rectangles, and finish at the chair. Walking takes three seconds; players cannot order from a guest while they are still walking.

Greet/listen/confirm at the chosen seat. This replaces the old central ordering counter. Players can conduct separate conversations and prepare several drinks concurrently. After confirmation, the request is not persistently repeated on the seat or cup. Cups show the actual prepared recipe. Delivery validates the nearby seat, the work-area side restriction, the order/seat/customer mapping and the actual cup/recipe before payment. Payments include seat IDs.

Every seat follows Empty → Occupied → Eating → Dirty → Clean. Occupied includes a reserved guest waiting to order or waiting for service. Successful delivery begins Eating. After ten seconds the guest leaves a dirty cup. Collection keeps the seat Dirty, with the cup now carried by its player. SINK washing changes that specific seat to Clean. Unserved departures release their reservations to Clean. Existing expiry priority, one cup per player, cleanup overtime, dirty persistence across days and new-game reset remain.

## Verification

87/87 automated tests pass, including actual HTTP loading. Coverage includes:

- Every bar service point is inside Shared Work Area; every table service point is outside it. Guests cannot be served across the wrong side of the counter or remotely from the work area.
- Customer routes terminate at the correct chairs and sampled route segments avoid the work area and dining furniture.
- Two occupied bars send the third guest to TABLE 1. Dirty bar seats remain excluded even while their cups are carried; a washed bar seat takes priority over empty tables.
- Simultaneous independent cups/deliveries, wrong drinks/tables, identity mappings, collection contention, payment/familiarity uniqueness, departure and persistent cleanup remain covered.
- The app adapter completes seven days with 21 orders, 21 payments and 21 washes; no lost/unserved/unadmitted customers. Historical counter-service rules remain explicit regression fixtures.

Actual in-app browser check at http://127.0.0.1:4173/: the v0.12 setup loaded; a Human/Human one-day game purchased stock and opened through normal controls. Screenshot inspection showed Dining Area above, Shared Work Area below, upper/right island seats and three upper-perimeter tables. Native keyboard movement placed P1 inside the work area at BAR 1; three E interactions greeted, heard the actual request and confirmed Customer #1. At 21:18 the seat summary showed BAR 1 → Customer #1, BAR 2 → Customer #2, TABLE 1 → Customer #3; other tables Empty. The test was paused after this observation. This browser check is not a completed dining day or a human usability acceptance.

## Creator acceptance

1. Refresh the preview, choose players and start. Confirm the labels and full map remain readable on the target display.
2. Take an order and deliver/collect at each bar seat while remaining inside Shared Work Area.
3. Keep both bars occupied until the third arrival, then visit TABLE 1 to take its order. Prepare and carry its drink out of the work area for delivery; carry the dirty cup back to SINK.
4. Confirm collection leaves Dirty and washing creates Clean; inspect the customer ID/seat mapping in the summary and exported payments.
5. Tune near/far travel burden and the three-customer schedule after actual two-player play. Physical gamepad and human usability remain separate checks.
