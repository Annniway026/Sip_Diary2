# P06 dining-room development slice

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p06-0.11.0` · map `dining-room-v1` · player policy `local-service-agent-v5` · export schema 12 (dining state and multiple active orders).

## Rules

- Default game: three arrivals at 0, 18 and 36 service seconds every day, two tables, 110 seconds of individual patience. Existing 120-second shift and 30-second overtime remain. These are development tuning values, not final balance.
- Three counter interactions greet, hear the request and confirm. Confirmation reserves a randomly selected clean table; the customer walks for three seconds. No clean table means confirmation fails without changing the request or its deadline. Players can continue taking orders while another drink is prepared or delivered.
- Recipes and customer assignments disappear from seated-customer/ticket hints. Actual cups show their prepared drink. Human measurement uses the selected recipe (P1 C / P2 Numpad 0 or selectors), without Match ticket. Wrong recipes can be made and are rejected on delivery; SINK discards them without refund.
- The customer's table, order, cup, recipient and actual recipe must match before a single payment and relationship outcome are committed. Expiry still precedes same-frame delivery. Unserved departures release reservations and dispose of their cup.
- Ten seconds after payment the customer leaves a dirty cup. Table states are clean → occupied → drinking → dirty → clearing → clean. Collection alone keeps the table blocked. Washing at SINK releases only that cup's table, with no extra payment/familiarity credit. One carried cup per player; dirty cups must be washed before taking another glass.
- Cleanup can continue during overtime. At its cutoff any remaining drinking guest leaves a dirty cup; dirty state persists into the next day. A new game resets all table/cup state.
- Historical counter-service scenarios remain explicit `dining: false` regression fixtures. There is no UI switch to the old daily workload.

## Human acceptance

1. Start a two-day Human/Human or Human/Agent game. Hear two different requests, follow customers to their chosen tables and recall the correct drinks without persistent ticket labels.
2. Prepare two cups with different players/workbench slots. Attempt a wrong table and wrong recipe, then complete correct deliveries. Verify one payment per customer.
3. Leave both tables dirty, hear the third customer, and confirm that no seat is assigned. Collect a cup; the seat must remain blocked. Wash it; the third customer can then confirm and sit.
4. Compare both players' preparation, delivery and cleaning contribution. Inspect travel distances, text size and the three-customer workload. Export before resetting.
5. Neglect cleanup at closing, start the next day and verify the table still needs washing. Physical gamepad, human usability and final workload balance require separate acceptance.

## Automated evidence

New dining tests cover the three-arrival cap, self-selected seating, simultaneous orders, blocked seating, walking, wrong-table/wrong-recipe rejection, duplicate payment, familiarity, collection/wash lifecycle, expiry, persistent dirty seats, parallel cups and collection contention. The app adapter runs a full seven-day dining week: 21 orders, 21 payments, 21 washes and seven receipts without lost/unserved/unadmitted customers using deterministic arrivals. Historical stock/accounting/input/profile tests remain covered. Browser evidence is recorded separately after actual preview verification.


## Verification result — November 27, 2026

- **85/85 tests pass**, including actual HTTP delivery of the dining modules and all customer JSON assets. The HTTP check requires loopback access. `git diff --check` passes.
- Actual in-app browser at `http://127.0.0.1:4177/`: selected two player Agents, Scripted customers and one day using the unified setup. The expanded kitchen/dining floor and two tables rendered. Observed customers choosing seats, three successful payments, a dirty table/cup, and both tables returning to clean. At the last successful read the clock was 23:21, cash $130 before rent, payments 3, both tables clean. No error-level console messages were returned by the earlier console check.
- A later attempt to inspect final settlement and export the browser session failed because the browser tool connection expired. No raw browser export or final browser settlement is claimed. The seven-day, 21-payment/21-wash result is automated adapter evidence, separate from this browser observation.
- The browser run preceded the final export-schema metadata bump, ORDER COUNTER label and diagnostics-collapse styling; these final changes were covered by the final 85-test run. Human usability, gamepad hardware and workload tuning remain pending.
