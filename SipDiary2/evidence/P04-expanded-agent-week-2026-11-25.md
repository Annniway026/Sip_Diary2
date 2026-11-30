# Expanded Preparation Loop — Agent/Agent Review

Reviewed November 25, 2026. **Result: the captured expanded service route completes consistently, while the profit objective is missed and the operation distribution is strongly asymmetric.** This is analysis of a supplied run, not a new implementation, external playtest, or gate approval.

## Source and configuration

- File: `C:/Users/anniw/Downloads/P04_agent2_expanded.json`; original retained there, not copied into this repository.
- SHA-256: `bf0ca6fcce78a09b1f705e377f1c1ab56efe712eb81f5266b062304a312fdb68`.
- Build `p04-0.5.0-prep`, schema 6, session `bc92a745-edbd-4e2c-80f3-aa15a071ee99`.
- November 25, 2026, 16:04:51.872–16:12:25.216 America/New_York (21:04:51.872–21:12:25.216 UTC).
- Both players: local deterministic `local-service-agent-v2`, `modelCalls: false`. New behavior is distinguished by build label; the policy ID was reused from the earlier shorter loop. A future policy version/hash would make comparisons easier.
- 947 records, final frame 8865, active timestamp 147,864 ms. Wall capture spans 453.344 seconds, with focus/visibility events and planning outside service time. Do not equate the durations or interpret them as a real-time pressure test.

## 1. What the trace establishes

Fourteen customers arrive automatically, two per day; all 14 orders reach paid status and preparation step 8. Every order follows the complete expanded sequence:

| Action | Actor | Preparation step after action |
| --- | --- | ---: |
| Receive at counter | P1 | 1 |
| Retrieve glass | P1 | 2 |
| Add ice | P1 | 3 |
| Measure ingredients | P1 | 4 |
| Shake | P1 | 5 |
| Pour | P1 | 6 |
| Garnish | P1 | 7 |
| Place at TRAY | P1 | 7 |
| Pick up from TRAY | P2 | 7 |
| Deliver at counter | P2 | 8 |

There are 14 instances of each action, or 140 successful interactions. Each order has matching order/drink IDs, strictly increasing action frames, one payment of the correct price, and consistent holder/owner transitions. No `interaction_missed` or `week_rejected` event is present. No lost, declined or waste-producing order appears.

Ingredient deltas occur only at measurement for spirits/mixers and at garnish for garnish portions. Shaking, pouring, glass/ice and transfer do not charge extra ingredients. Water consumes soda at measurement and zero garnish. Both drinks currently use all eight abstract steps by design. Reconstructing purchases and stock consumption reproduces final inventory; every recorded balance and daily receipt reconciles.

Example order-1 (water): arrival frame 1; receive 152; glass 328; ice 379; measure 438; garnish 444; tray 502; pickup 503; paid 569. Order-14 completes the same route through frames 8284–8852. These establish integrated movement and preparation, not merely a successful function call.

## 2. Completed week, missed profit objective

The result is **`Week completed below target`**, not a technical abort or a successful-profit week. Fourteen sales comprise **12 Sparkling Water and two Gin & Tonic**. No Highball request is present because the agents use the Gin + Water menu.

| Item | Amount |
| --- | ---: |
| Opening cash | 100 |
| Sales: 12×5 + 2×15 | 90 |
| Purchases | 25 |
| Rent: seven days × 10 | 70 |
| Net profit | **-5** |
| Final cash | **95** |
| Gap to +30 profit target | **35** |

There are 28 unique ledger references: seven purchases, 14 sales, seven rents. All running balances match. Final stock is gin 1, tonic 1, soda 1, garnish 1, whiskey 0. Its purchase cost is 5; consumed ingredient cost is 20, so purchases 25 = consumed 20 + remaining 5. No resale value is credited, consistent with the existing accounting rules.

### Economic interpretation

The current automatic policy closes after two customer visits per day. All seven close events identify Agent P1, consistent with that policy. This is a test-policy cutoff, not an observed time/patience constraint.

A water sale contributes 4 before rent (price 5 minus soda 1). Two water sales contribute 8, less than the daily rent of 10. Thus an all-water day loses at least 2 before any additional inventory purchases. Days 1 and 3–6 are all-water days in this capture. Day 1 additionally buys cocktail stock that remains on hand, producing -10 daily profit.

The low-price demand mix and fixed two-customer cutoff explain the observed loss without a ledger bug. The source samples menu entries using `Math.random`; this file has no recorded scenario/random seed. A single 12/14-water sample does not establish biased randomness or a general agent win rate. Do not compare its -5 directly with the earlier fixed-14-cocktail run as a causal measure of preparation expansion.

**Recommendation, not implemented:** separate the deterministic route test from the business-policy evaluation. Freeze a balanced or otherwise specified demand scenario for route regression; then test whether a policy adjusts purchases, active menu or closing decisions using observed demand and margin. Do not silently force favorable orders or add revenue to turn this recorded failure into a win.

## 3. Collaboration is now asymmetric

| Metric | P1 | P2 |
| --- | ---: | ---: |
| Successful interactions | 112 | 28 |
| Share | 80% | 20% |
| Recorded responsibility | Receive, all preparation steps, stage | Collect finished drink, deliver |

The agents cooperate mechanically on every order, but all expanded preparation stages are performed by P1. No unfinished drink is handed over: every placement and pickup occurs after garnish at step 7. Therefore this run does not validate the new ability to transfer half-prepared drinks or resume work under a different holder.

Across orders, arrival-to-payment averages **9.473 active seconds** (range 9.459–9.483). Arrival-to-tray averages **8.351 seconds**; pickup-to-delivery averages **1.106 seconds**. P2 may therefore have substantial waiting while P1 traverses the preparation route. These are different task-stage intervals, not measured human idle time, fairness or enjoyment. A real player observation is needed before declaring the split unacceptable.

**Recommendation, not implemented:** test a half-prepared handoff after the glass/ice stages, with the recipient completing workstation steps and serving. It could distribute actions more evenly without a new visible task-selection UI. Since only one order is active, simply moving the handoff earlier redistributes serial work; it does not create true parallel production. Evaluate that experiment before adding multi-order scope or reinstating UI the creator removed.

## 4. Movement and previous regression

There are 603 recorded two-player position snapshots; minimum center separation is approximately **125.24 pixels**. No overlap appears in those samples. The holder continues along preparation stations and delivery, while the other follows fixed waiting/return points rather than a moving teammate. No failure or stuck preparation step appears; every order finishes.

This supports the captured happy-path movement, not continuous collision safety or every human/Agent interaction. Only 17.6991 active seconds are classified as simultaneous movement; this metric does not establish productive parallel work. Zero same-frame dual interactions is compatible with the serial station/ownership rules.

## 5. Evidence limits and next priorities

This expansion strengthens the **act/respond** portion of the loop: players traverse a longer preparation process and state responds at each station. The fixed policy still repeats menu/restock/two-customer closing decisions. This run does not establish demand interpretation, adaptive joint recommendations, a regular's memory, or the intended experience of fellowship under pressure.

Priority order suggested by this evidence:

1. Add a targeted unfinished-drink transfer test/run, checking next step, ownership, exactly-once deductions and payment after a different player finishes it.
2. Test a more balanced internal handoff and observe one human paired with an Agent. Do not infer player preference from the 80/20 count alone.
3. Evaluate demand/cost policy independently using recorded seeds or fixed scenario definitions; include losing runs and check the two-customer closing rule against the business objective.
4. Cover Highball, insufficient-stock recovery, wrong-station rejection, and closing with a partly consumed drink. These failure/variant paths are not exercised here.
5. Preserve build/policy/configuration identifiers and full traces. Add prep-step/target to diagnostic change keys if stage-by-stage intent traces are needed: the current `orderId:task` key can keep the same `preparing` label while the next preparation station changes.

These are recommendations and evidence gaps, not completed tasks or approved scope additions. No gameplay code or test policy was changed during this analysis. The course's external participant, live customer-model contribution and pressure evidence remain separate requirements.
