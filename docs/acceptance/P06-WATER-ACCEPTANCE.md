# Faucet and complimentary water

> **Historical plan / Web reference; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](../gdd/INITIAL-GDD.md), [configuration](../gdd/INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Build `p06-0.13.0` · map `island-dining-v3` · schema 14 · player policy `local-service-agent-v7`.

## Play and tuning

WATER TAP is a distinct interactable beside SINK. At GLASSES, use R / Right Shift / gamepad X to take a spare glass, then E / Enter / A at the tap to fill it. E at GLASSES retains normal ticket-glass retrieval; when there is no ticket awaiting a glass it supplies a spare. An untouched ticket glass can also become complimentary water: filling detaches it from the ticket and restores that ticket to glass retrieval. Iced, measured or prepared drinks cannot be silently converted.

Deliver using E / Enter / A beside an occupied guest, respecting the existing bar/table service-side rules. Patience must be at or below 50%, with a positive remaining time. One serving restores 20 actual waiting seconds; each visit allows one serving. `WATER_SERVICE` in src/economy.js centralizes threshold, bonus and limit. The original arrival timestamp remains unchanged, so wait/history evidence stays factual. Personal expiry includes the bonus, while midnight and the absolute overtime cutoff remain authoritative. Water cannot revive an expired guest.

Complimentary tap water is separate from the Sparkling Water menu recipe. It consumes no soda or money, creates no payment or relationship/familiarity outcome and never substitutes for the customer's ordered drink. Rejected water stays carried; it can be discarded at SINK or passed to an empty-handed teammate. Players still carry one cup each.

Delivered water stays at the customer's seat. At meal completion it joins the formal drink's dirty cup list. An unserved departure/decline also leaves its used water cup dirty. Collect one cup per interaction, bring it to SINK and wash. A seat stays Dirty until all its cups, including cups carried by the other player, have been washed. Agents can handle an inherited courtesy glass and multiple dirty cups; proactive optional water delivery is not implemented.

## Verification

- **92/92 tests pass**, including HTTP resource loading with loopback access and the existing seven-day 21-order/21-wash baseline.
- Five added tests cover early/eligible/repeated water delivery, unchanged stock/payment/history, the extended personal deadline, hard overtime limit, expired recipients, conversion/remake of a ticket glass, two-cup cleanup by different players, prepared-glass rejection, same-frame pass/pickup ownership and Agent handling of an inherited glass.
- Actual browser preview http://127.0.0.1:4173/ loaded v0.13. A Human/Human one-day test opened using normal controls. Native keyboard movement and R at GLASSES produced an empty spare glass; movement to WATER TAP and E filled it. Screenshot inspection confirmed the faucet beside the sink, highlighted interaction and P1 carrying TAP WATER. The browser test returned to setup. Actual low-patience delivery was verified by deterministic tests, not this browser smoke.

## Creator acceptance

Let a guest's meter fall below half, then carry a filled glass to their seat and check the +20-second feedback. Finish their real order and wash both used cups. Compare the time spent fetching water with the benefit to the team, then tune the threshold/bonus after human play. Daily arrivals remain three; customer-model integration is still future P07 work.
