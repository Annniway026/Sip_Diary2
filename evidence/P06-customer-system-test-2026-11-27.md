# Customer system test — November 27, 2026

Result: **passed on the tested paths; no blocking defect found**. Tested current build `p06-0.10.0`, profile catalog `customer-profiles-v2`, relationships `customer-familiarity-v2`, export schema 11. No gameplay behavior was changed during this test. One automated coverage case was added.

## Automated checks

`npm run validate:customers` passed for **21 JSON profiles**: 20 named customer identities and one walk-in archetype. Filenames, IDs, schema, runtime registry and cross-field constraints reconcile.

`npm test` passed **77/77 checks**. Coverage includes profile validation and malformed data, deeply frozen catalog, hard restrictions, legal trust-dependent recommendations, own-history agent context, copied/stale order rejection, forged-service rejection, independent familiarity, name reveal after two correct deliveries, remembered event identity, weekly reset, deadline ties, stock/payment accounting and local HTTP loading of every profile/module.

Added `every customer requests an available unrestricted drink across all menus, sampled choices and trust levels` in [customer-profiles.test.js](../test/customer-profiles.test.js). It checks all 21 profiles over three supported menus, every menu sampling choice and trust 0–3: **588 request-selection cases**. Preferred-choice policies also require the selected request to be accepted by the actual engine rule table. Random-choice policies may request a nonpreferred drink, but cannot select an unavailable or restricted one.

## Actual browser session

URL: `http://127.0.0.1:4175/` using an isolated preview of the current source. Chrome 158 through the in-app browser. Both players used `local-service-agent-v4`; selected **two test days**. No engine state was injected or simulation speed changed. Setup, planning, preparation, transfers, delivery, settlement and next-day progression used the normal game controls and Agent policies.

Session: `135243cb-8332-4d5e-86a0-bb4653e89ff4`; arrival seed **1825334820**.

| Observation | Result |
| --- | --- |
| First encounter | Numbered customer, no real name; listening reveals a clue, not familiarity credit |
| Correct first delivery | Familiarity 0 → 1; diary records actual drink, day and wait; name remains hidden |
| Pause | Clock remained at 21:22 while the diary was toggled |
| Diary during service | Populated overlay rendered while clock continued; full diary below the bar retained all eight identities |
| Return visit | Eight `return_request` replies reference each customer's own earlier outcome ID and name the actual prior drink |
| Correct second delivery | Eight distinct familiarity transitions 1 → 2; names reveal independently |
| Alcohol-free customers | Jules and Iris each received Water on both days |
| Day 1 | 8 payments, $80 sales, $40 purchases, $10 rent, $30 profit; ending cash $130 |
| Day 2 | 8 payments, $70 sales, $20 purchases, $10 rent, $40 profit; ending cash $170 |
| Final result | `Test completed (2 days)`; **16 payments**, **$70 net profit**, no losses, unserved/unadmitted customers or waste |
| Console | No captured error-level messages |

Names learned: Nico, Ava, Theo, Rowan, Mina, Jules, Iris and Leo. Other identities remained at familiarity zero in this two-day cohort.

## Export audit

Preserved the actual browser download as [raw session JSON](P06-customer-system-browser-2026-11-27.json). [Audit summary](P06-customer-system-audit-2026-11-27.json) records the outcome and checks. Assertions against the exported trace passed:

- All 16 paid tickets have unique payment/order/cup IDs, matching recipe, price and customer recipient.
- Every ledger balance reconciles from the $100 opening balance; one rent charge per day.
- Confirmed procurement drafts match purchase charges; purchased portions minus actual consumed ingredients equal ending inventory.
- Exactly 16 verified relationship outcomes, eight memory replies and eight name reveals; no duplicate outcome IDs.
- Every return-memory reference points to an earlier day-one served event belonging to that customer. The dialogue names the actual drink from that event.
- Familiarity equals verified correct deliveries for each of the 20 identities; trust remains clamped and each service delta matches that profile's affinity.

## Limits

This is automated and Agent/Agent browser evidence, not human usability acceptance or a live customer-model trial. The browser run exercised eight of the 20 identities and the Gin/Water menu; all profile/menu combinations and the full seven-day loop are covered by automated checks. Intentional rejection, loss and deadline branches passed automated checks but did not occur in this browser session. The canvas diary presents a three-entry subset; the full diary below the bar is needed to inspect all discovered customers. Human readability, recommendation strategy and physical gamepad acceptance remain pending.
