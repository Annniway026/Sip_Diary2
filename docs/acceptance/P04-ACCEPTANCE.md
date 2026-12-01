# P04 - Purchases, menu, ledger, and seven-day flow

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p04-0.4.0`, November 21, 2026. Implemented; human acceptance pending.

## Preparation expansion before P05 — p04-0.5.0-prep

**Expanded Agent/Agent run reviewed:** [Full trace analysis](../../evidence/P04-expanded-agent-week-2026-11-25.md) confirms all eight stages, 14 paid orders, 14 finished-drink tray handoffs and consistent ingredient/ledger updates, with no recorded failed interaction. The week ends below target at $95 cash / -$5 profit (12 water orders, two cocktails). P1 performs 112 actions and P2 28; no unfinished drink is transferred. This supports the captured route but leaves business-policy, work distribution, variant/failure and human-acceptance questions open.

The creator requested an eight-step preparation loop and expanded map after accepting P04. This expansion is implemented; human acceptance of the new loop remains pending. It does not mark P05 complete.

| Step | Action | Station |
| --- | --- | --- |
| 1 | Receive the arriving customer's order | Front counter |
| 2 | Retrieve a glass | Glass rack |
| 3 | Add ice | Ice freezer |
| 4 | Measure recipe ingredients | Workstation |
| 5 | Shake with shaker | Workstation |
| 6 | Pour into glass | Workstation |
| 7 | Add garnish | Workstation |
| 8 | Serve and receive payment | Front counter |

Each step requires a fresh interaction press. The ticket shows completed/current steps and the next station. The map places glass rack upper left, freezer lower left, workstation upper center, front counter upper right, and shared tray lower center. All drinks currently follow all eight steps, including water, using abstract preparation actions; measurement is the recipe's exact portion count rather than a timed minigame. Glasses/ice are unlimited and free. Water's garnish action consumes zero garnish. Cocktail spirits/mixers are consumed atomically at measurement; garnish is consumed at step seven. Closing records only ingredients actually consumed in unfinished drinks as waste.

Either player may receive the shared ticket. Retrieving a glass creates one identified held drink; only its current holder can advance preparation. Pass and tray transfer unfinished as well as finished drinks. Same-frame actions cannot chain ownership or steps. Agents use the same eight steps and station interactions. Original P03 tests retain their historical fixture; weekly economy tests now use the new preparation resolver.

Manual check: buy cocktail ingredients, open service, receive at the ! counter, follow the ticket through rack/freezer/four workstation presses, and serve at the counter. Try the counter too early and expect wrong_station. Pass an iced glass to your teammate; they should measure and finish it. Close after measurement and verify waste includes spirit/mixer but no unused garnish. Run Agent/Agent and verify the expanded route through all stations.

## November 25 creator acceptance and arrival changes — p04-0.4.4

**P04 passed per creator report.** The creator requested two follow-up changes: customers randomly order from the player-defined active menu and an exclamation mark appears at the front counter on arrival. These changes are implemented; follow-up human verification remains pending. Earlier evidence below describes its original build.

Customers arrive automatically on the first service tick, and two active seconds after delivery or decline. One customer waits at a time. Requests sample uniformly from all active menu entries, regardless of available stock. Pause and loss of focus freeze arrivals. The yellow **!** above SERVE and the accessible customer status remain while an order is open/prepared and clear on payment, decline or closing. Customer-arrival events record the chosen recipe in session exports. Manual order buttons have been removed; closing remains manual in human sessions.

Agent-only runs use these same random arrivals. Agents buy supplies for both drinks on their menu and close after two customers per day; final profit varies with the requested drinks. Historical $184 automatic-run results are not expected values for this build. The fixed-recipe accounting fixture remains useful for ledger regression coverage.

Follow-up check: choose Highball + Water, buy supplies, Ready both players, and wait for a request without placing one. Confirm only Highball/Water requests appear and ! marks SERVE. Deliver or decline; confirm the marker clears and another random customer arrives after two active seconds. Pause during that gap and confirm no arrival until resumed. Close and confirm the counter stays closed.

## Current acceptance override — p04-0.4.3

**Mixed-control run reviewed:** A supplied complete P1-keyboard/P2-Agent log supports seven days, 49 paid orders, 47 cooperative tray deliveries and two human direct deliveries, consistent stock/ledger and $506 cash/$406 profit. It also records 43 rejected human attempts; functional completion is not a friction-free usability result. [Detailed review and observations](../../evidence/P04-human-agent-week-2026-11-25.md). Reverse-control/hardware/external-participant and subjective acceptance remain open.

**Complete Agent/Agent run reviewed:** The creator-supplied schema-6 browser log supports seven days, 14 tray handoffs/deliveries, unique payments/rent, $184 final cash/$84 profit and correct sampled return/delivery directions. See [full-week review and source hash](../../evidence/P04-agent-week-2026-11-25.md). This accepts the captured automatic route; it does not close human/keyboard/gamepad or outside-course experience acceptance.

Initial browser style/Canvas smoke passed: [observed setup, Start, bar/avatars and reset](../../evidence/P04-browser-smoke-2026-11-25.md). Remaining manual cases below concern actual gameplay and physical input, not an uninspected screenshot claim.

This section supersedes the historical v0.4.2 task/intent UI instructions below. The creator requested removal of pre-session task definitions and all task/next-plan/destination displays, and reported a plain-text page. Controller choices remain; fixed-tray anti-following behavior is preserved internally.

- Start with only P1/P2 controller choices. No preparation selector, swap button, task labels, plans, or destination markers should appear in HTML or Canvas.
- Check `npm start` at `http://127.0.0.1:4173/` and `/index.html`: styled panels, a drawn bar and two avatars should appear. Direct file opening should show a local-preview instruction rather than a silently inactive game. If it remains plain, record the actual URL and resource message.
- In Human P1/Agent P2, prepare/stage at TRAY and let P2 pick up/deliver. In Agent P1/Human P2, collect the Agent's staged drink and deliver; the Agent returns to MIX without following. A direct human pass is still valid.
- Pause/reset, both-human play and full Agent/Agent week remain supported. Export schema 6 records controller/policy identity with no user-selected `team`. Diagnostic `agent_intent` records are export-only and absent from the visible log.
- `npm test`: **31 passing checks**, including actual HTTP resource/MIME checks, removed UI absence, hidden intention text, prior anti-following and service/accounting cases. Loopback access is required for the HTTP test. Manual visual acceptance remains pending.

## Historical v0.4.2 acceptance — retained for change history

## Controller setup update — November 25, 2026

Current build: **`p04-0.4.2`**, export schema **5**. Start by selecting P1 and P2 independently as Human/Keyboard or Agent, then choose who prepares and who delivers; P2 also has optional human gamepad. Start locks controllers until New week. Tasks may swap between orders. No purchases, simulation frames, or session export occur before starting.

The local policy `local-service-agent-v2` is deterministic and makes no model calls. It uses fixed MIX/TRAY/SERVE tasks, visible intentions, and separate tray approaches instead of following the holder. The maker returns to MIX after handoff. With one Agent, the operator controls shared planning/orders/closing and the Agent readies after the human. With two Agents, both readies and daily management are automatic: two orders/day, normal tray handoff/delivery, seven receipts, $184 final cash / $84 profit. This does not establish fellowship or live model behavior. See [reported coordination problem and fix](../../evidence/P04-agent-coordination-2026-11-25.md).

Run `npm test`: **30 passing deterministic checks**, including four controller combinations, task reversal/swap guards, fixed tray targets, post-pass return to MIX, yielding to human preparation, input isolation, mixed handoffs, setup/reset/export/intent metadata, pause, and a complete automatic week. This is local automated evidence; manual/browser and physical controller acceptance are separate.

### Additional manual acceptance for control selection

1. On initial load, both choices default to Human/Keyboard. Try movement before Start: frame stays zero, planning is hidden, export/pause disabled. Start and perform the two-human test below.
2. Export and verify schema 5, build ID, `controllers`, `team`, and `session_start`. Controller choices cannot change mid-week. Change tasks between orders and verify `team_roles`; the swap must be blocked during an open/prepared order. New week resets the session.
3. Choose Human P1 / Agent P2, with P1 preparing. Buy one recipe, click P1 Ready, then order. Prepare at MIX and place at TRAY; Agent P2 picks up and delivers. Verify its plan/target are understandable before it acts. P2 keyboard must not steer it. A direct pass near TRAY remains valid.
4. Choose Agent P1 / Human P2, with P1 preparing. Let P1 prepare/stage at TRAY, collect as P2 and deliver. P1 must return to MIX instead of following P2. Reverse the task agreement and repeat; verify the Agent waits at TRAY while the human prepares. P1 keyboard must not steer it.
5. Choose Agent/Agent and Start. Observe automatic purchases/readies and two real shared service orders per day. Pause during planning and service: neither automatic management nor movement may continue. Finish seven days and verify 14 unique payments, seven rents/receipts and $184 cash.
6. In any mode, blur/background the page and return; no hidden action/time jump. Export before resetting. Confirm gamepad disconnect does not silently change controller or call an Agent.

The creator supplied a partial v1 trace and reported confusing intent/following; this motivated v2. Human acceptance of the changed cases remains pending. Check whether an uncoached player can state the Agent's next task and destination; record incorrect predictions and remaining confusion instead of assuming visible text solves it.

## Rules

- Start with $100 and zero stock. Gin/whiskey cost $2 per portion; tonic/soda/garnish cost $1.
- Cocktails use spirit + mixer + garnish and sell for $15. Water uses soda and sells for $5. Select two or three recipes, always including water.
- Either player may edit the shared draft through the planning UI. Every edit clears Ready votes. Both Ready buttons commit the affordable purchase exactly once and open service. Invalid quantities and unaffordable changes leave the previous valid draft intact.
- Stock carries over. Purchases are expensed immediately; consumed or discarded stock is never charged twice. Ledger entries have unique transaction references and running balances.
- One order is active at a time. Choose the next order after delivery or declining an unprepared order. Original pass/tray ownership and atomic recipe rules remain in effect.
- Close shift charges $10 rent once, marks unfinished orders lost, and records any prepared drink as waste. Receipts include sales, tips, purchases, rent, profit, stock, waste and cash.
- Negative cash after rent ends in bankruptcy. Zero cash can continue. Day seven ends successfully at $30 profit or above; lower profit is a completed unsuccessful week. Remaining stock has no resale value.
- P04 is an untimed learning slice with manual arrivals/closing and zero tips. Shift clock, planning timeout, queue, patience, overtime and tip timing rules are deferred. Reload/New week resets state; export preserves the full session, ledger and receipts.

## Automated evidence

`npm test`: 21 checks. A scripted seven-day run buys two Gin & Tonic recipes daily and serves them through the real service resolver. It asserts 14 unique paid drinks, seven receipts, rejection of repeated closing, and every running ledger balance:

$100 opening + $210 sales - $56 purchases - $70 rent = **$184 cash / $84 net profit**.

Additional checks cover all recipes, menu constraints, stock carryover, invalid/unaffordable quantities, Ready invalidation, repeated purchase attempts, waste without double expense, phase locks, a below-target week, zero cash and bankruptcy. The simulated-DOM app test covers planning controls, cooperative delivery, pause/focus and exported economy state. This is not a real-browser or hardware acceptance claim.

## Manual acceptance

1. Run `npm start`; open the local URL. Select P2 keyboard if needed.
2. Buy Gin 2, Tonic 2, Garnish 2; leave other purchases zero. Confirm draft cost $8. Select P1 Ready; edit a quantity and verify Ready clears. Restore quantities and select both Ready buttons. Cash should be $92.
3. Choose Gin & Tonic. P1 prepares with E at MIX. Move close to P2, pass with Q, and let P2 deliver with Enter at SERVE. Confirm $107 cash and one payment. Try delivery again: no additional payment.
4. Choose and serve another Gin & Tonic. Close shift. Expect sales $30, purchases $8, rent $10, profit $12, cash $112. Closing cannot charge rent again.
5. Repeat for all seven days. Expect $184 cash and Successful week. Export JSON; inspect seven receipts, 14 payments and seven rent entries.
6. In a fresh week, try an unaffordable or fractional purchase. Confirm no stock/cash mutation. Test Highball + Water menu, remaining stock carryover, declining an order, and closing with a prepared drink (waste).

Physical gamepad and human P04 acceptance remain pending.
