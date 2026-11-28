# P04 Keyboard Human / Local Agent — Full-Week Review

Reviewed November 25, 2026. Result: **The captured mixed-controller week completes with consistent accounting, inventory and service ownership. It also records unsuccessful human attempts and unresolved usability questions.** These are separate findings; completion does not imply friction-free cooperation.

## Source and configuration

- Supplied source: `C:/Users/anniw/Downloads/p04-human_vs_agent.json`; original remains there, not copied into the repository.
- SHA-256: `ed0f91bb02ab16d7b3d536f9982a9451eb7a2803819dbf4cd8e6ff0ebbcf2958`.
- Build `p04-0.4.3`, schema 6, session `24ef3279-47a1-43ad-9122-26587c7d17c0`.
- Capture: November 25, 2026, 15:26:40.638–15:36:52.146 America/New_York (20:26:40.638–20:36:52.146 UTC).
- P1: `keyboard`. P2: `agent`, `local-service-agent-v2`, deterministic local policy, `modelCalls: false`.
- 1,421 records, final frame 26,730, active simulation timestamp 445,486 ms. Capture spans 611.508 wall seconds; the two durations differ because simulation only advances during service. No blur/resume or Pause-button events appear in this file.
- Participant identity, outside-course eligibility, coaching, consent and subjective experience are not established by this JSON. Do not count it as the required external playtest or live language-model evaluation.

## Recorded service behavior

| Observation | Verified count |
| --- | ---: |
| Orders created | 60 |
| Paid orders / unique payments | 49 |
| Orders left unprepared at closing (`lost`) | 5 |
| Declined orders | 6 |
| P1 preparation actions | 49 |
| P1 placements on TRAY | 47 |
| P2 pickups from TRAY | 47 |
| P2 deliveries | 47 |
| P1 direct deliveries | 2 |

Forty-seven paid orders follow `P1 prepared → P1 placed → P2 picked_up → P2 delivered`, with matching order/item identities and consistent holder/owner transitions. The other two, order-6 and order-58, follow `P1 prepared → P1 delivered`. P2 does not take an already held drink or duplicate preparation. P1's 98 and P2's 94 successful interactions agree with the summary. Summary handoffs is 47.

Every paid order has exactly one payment, matching its recipe price and delivering player. Unpaid orders have no preparation, consumed drink or payment. There are no duplicate order/payment item identifiers, no negative recorded stock and no rejected shared week actions. Guarded unsuccessful interactions are described below rather than erased from the result.

## Accounting and inventory

Paid recipes: 25 Gin & Tonic, 17 Whiskey Highball and seven Sparkling Water. Sales are `25×15 + 17×15 + 7×5 = 665` game dollars. Purchases total 189 and seven rent charges total 70.

**Final cash = 100 + 665 − 189 − 70 = 506. Net profit = 406.** Day 7 reports `Successful week`. All 63 ledger rows have unique references and correct running balances. Receipts reconcile to ledger and order status. Purchases and preparation deductions were reconstructed from the event stream; final stock matches, with seven whiskey portions remaining and all other ingredients at zero. Ending stock is not resold or counted as revenue.

| Day | Sales | Purchases | Rent | Net profit | Ending cash |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 90 | 24 | 10 | 56 | 156 |
| 2 | 90 | 30 | 10 | 50 | 206 |
| 3 | 35 | 30 | 10 | -5 | 201 |
| 4 | 0 | 21 | 10 | -31 | 170 |
| 5 | 150 | 12 | 10 | 128 | 298 |
| 6 | 180 | 40 | 10 | 130 | 428 |
| 7 | 120 | 32 | 10 | 78 | 506 |

There is no recorded ingredient waste. The five `lost` orders are order-7, order-14, order-25, order-36 and order-51, all without prepared items. They close unserved; **they are not patience timeouts**. P04 has no implemented patience/shift deadline system.

## Unsuccessful attempts: observation first

All 43 `interaction_missed` records belong to P1 keyboard input. No failed P2 service interaction is recorded.

| Reason | Count | What is established |
| --- | ---: | --- |
| `order_unavailable` | 23 | Human tried interacting while no preparable order was available |
| `insufficient_stock` | 15 | Human attempted preparation without a complete recipe |
| `tray_empty` | 2 | Human tried a tray interaction without an available drink |
| `out_of_range` | 2 | Human attempted an interaction outside station reach |
| `not_holder` | 1 | Human attempted to pass while not holding a drink |

Examples worth reviewing:

- The first five failed attempts occur before any prepared drink, at frames 192, 627, 658, 805 and 952; four are `order_unavailable`, one `tray_empty`. The first preparation is frame 2439 / 40,648 active ms. This shows attempts before a usable order, not the player's reason for trying.
- Order-14 starts on day 2 with gin 2, tonic 2 and garnish 0. A preparation attempt is rejected for stock. Having spirit/mixer alone is insufficient.
- Day 3 begins with whiskey 10 and soda 10 but garnish 0. Three cocktail orders are declined; seven water orders are completed. The trace demonstrates an available alternative, but does not establish the player's reasoning or who suggested it.
- Day 4 order-25 starts with gin 2, whiskey 17, tonic 2, soda 10 and garnish 0. Four preparation attempts at frames 12,894, 12,945, 12,957 and 12,972 are rejected; the shift ends with no sales and an unserved order.

### Interpretation and open question

The engine correctly blocks invalid actions without inventing ingredients or money. Repeated attempts may indicate that order readiness, recipe completeness or station reach is hard to understand. They may also be intentional boundary tests; no interview or screen recording is supplied, so confusion cannot be inferred as fact.

A focused candidate improvement is a readable per-recipe craftable count or explicit missing-ingredient feedback during planning/order selection, rather than reintroducing the task/intent overlays the creator removed. This is a **recommendation, not an implemented change or accepted human decision**. Ask whether the repeated attempts were intentional before changing the design. Preserve manual orders versus future customer demand as a separate scope decision.

## Movement and previous following issue

The minimum distance across recorded two-player snapshots is approximately **50.90 pixels**, at frame 6105 / 101,747 active ms. This exceeds the combined 36-pixel avatar diameter; no overlap appears in these samples, but no continuous collision guarantee follows.

There are 115 nonzero P2 movement samples while P2 holds a prepared drink. All point toward the fixed SERVE destination, with no contrary sampled movement. P2 collects 47 tray drinks within 16–17 active ms of placement, then delivers. The policy records fixed tray waiting rather than following a moving human. This supports the anti-following path in the captured mixed run; it does not measure perceived teamwork, fairness or readable intent.

## Acceptance update and remaining evidence

The **P1-keyboard/P2-local-Agent seven-day functional route** is supported by the supplied complete log, including meaningful actions by both controllers, mixed cooperation, human direct delivery, invalid-action guard behavior, inventory and accounting consistency. Keep successful function separate from 43 rejected attempts and unanswered usability questions.

Still unverified here: P1-Agent/P2-human full-week route, two-human experience, physical gamepad, real-world participant/consent eligibility, visual state at the time of failure, time-pressure gameplay, customer preference memory and live-model contribution. The [external Playtest Log](INITIAL-PLAYTEST-LOG.md) remains incomplete until those participant/session requirements are actually recorded. No source code was changed as a result of this review.
