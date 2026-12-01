# P05 timed service

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

**Latest — November 27, `p05-0.8.0`:** [Five-slot workbench and planning acceptance](../../evidence/P05-workbench-planning-2026-11-27.md). HANDOFF removed; separate take/place controls; cup-owned progress; any-stage sink disposal; unlimited in-game daily planning; both current-version confirmations required, invalidated by edits. Schema 9 and Agent v4. 57 local checks passed; browser access unavailable, so visual/creator acceptance remains pending. Earlier timed-planning and tray descriptions are historical.

**Latest map revision — November 26:** `p05-0.7.0`, map `perimeter-blockout-v1`. [Layout, verification and creator retest](../../evidence/P05-map-blockout-2026-11-26.md). Seven walkable rectangular areas, nearest-edge interaction/highlight, ingredients collected/measured at INGREDIENTS, updated Agent handoff approaches. Fifty-five local checks pass. Actual browser reception → material collection → handoff → payment was observed; revised human difficulty and route acceptance remain pending. Earlier build notes below are historical.

Current build `p05-0.6.0`, export schema 8; player policy `local-service-agent-v3`. P04 passed per creator report. Two-player initiative and revised difficulty acceptance is pending. The historical run below uses v0.5.0 and does not validate the new policy.

**Mixed-play revision:** [Source log analysis and verification](../../evidence/P05-human-agent-week-2026-11-25.md). Fifty-one local checks pass. Setup offers 1–7 days; short sessions end at normal settlement, and do not use the full-week success label. Agents receive/fetch glasses by proximity, give a closer human a bounded two-second window, yield to fresh human interaction, and do not repeatedly interact without stock. Recipe selection at measurement makes wrong drinks possible. Wrong drinks cannot pay; the holder must discard at SINK and fetch a fresh glass. Waste is not refunded; customer patience and confirmation survive the reset. Replacement cup IDs and manual discards are exported. No player task/plan/target display is added.

**Supplied Agent/Agent run reviewed:** [Complete seeded week analysis](../../evidence/P05-agent-week-2026-11-25.md) supports 42 paid orders, consistent 120-second shifts, seven successful overtime completions, $268 final cash/$168 profit, and correct inventory/ledger. No expiry, saturated queue, planning timeout or failed overtime occurs; the minimum remaining patience is about 34 seconds. The captured happy path is supported, while failure-branch and human difficulty acceptance remain separate. The operation split is still P1 336/P2 84.

| Rule | Current behavior |
| --- | --- |
| Planning | 45 active seconds. Both Ready votes open early. Timeout commits the last valid affordable draft and carries forward existing stock. |
| Shift | 20:00 to 00:00 over 120 active seconds. Pausing or moving the browser to the background freezes planning, service, arrivals, patience, and overtime. |
| Queue | Eight scheduled visits per day. Days 1–2 have two slots for admitted customers, including the active ticket. Days 3–7 have three. A scheduled visit that finds a full line waits for the next opening before midnight. |
| Patience | 60/50/45 active seconds on days 1–2/3–4/5–7, measured from admission. Each customer has a meter and countdown. Warnings appear at 50% and 20% on the quadratic meter. |
| Confirmation | The first interaction at the front counter confirms the front ticket. The bar handles one drink at a time. Confirmation, preparation and transfers do not refill or stop patience. |
| Closing | Midnight stops admissions and clears unconfirmed tickets. Finish the confirmed ticket within the remaining personal patience and the 30-second overtime limit. Deadline events resolve before input on the same frame. |
| Settlement | One rent charge. Receipts report confirmed losses, unserved and unadmitted visits, overtime, and consumed portions discarded. Sales, purchases and rent still use whole game dollars. P05 keeps tips at $0. |

The eight actions are receive at **Front Counter**, retrieve at **Glass Rack**, ice at **Ice Freezer**, measure, shake, pour, and garnish at **Workstation**, then serve at **Front Counter**. Direct passing and the shared tray work during preparation and overtime. The queue uses authored arrival times and draws recipe requests from the active menu with a session seed recorded in the JSON export.

## Verification

- The browser smoke check opened P05, displayed the planning countdown, and started the shift with both Ready votes. Pause held the clock at 20:09 and the customer's countdown at 56 seconds across two observations.
- Automated cases cover a full seven-day Agent/Agent run through normal controls, queue deferral, planning timeout, exact deadlines, an uninterrupted overtime delivery, and expiry without duplicate sales, rent or stock charges.
- The HTTP integration test encounters Windows sandbox loopback `EACCES`. The browser smoke check loaded the same local preview.

## Two-player playtest

1. Run `npm start` and open [the local preview](http://127.0.0.1:4173/). Select both controllers, start, and stock the active menu before pressing Ready.
2. Split the route with a pass before garnish or a tray handoff after garnish. Compare the queue's patience labels while the drink moves through the bar.
3. Let a customer leave and compare the queue feedback with the receipt. On another shift, confirm the late arrival before midnight and serve during overtime.
4. Export the session JSON before resetting. Record whether both players noticed the warnings and had time to redistribute work.
