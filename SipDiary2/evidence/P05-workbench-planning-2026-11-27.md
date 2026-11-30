# Workbench and shared daily planning — November 27, 2026

Build `p05-0.8.0`; map `five-slot-workbench-v1`; player Agent `local-service-agent-v4`; export schema **9**. This supersedes the v0.7 layout and v0.6 planning/transfer rules. Final artwork and furniture collisions remain deferred.

## Five-slot workbench

The independent HANDOFF region is removed. WORKSTATION is five individually selectable rectangles. One slot holds one item ID; occupied slots reject placement. Current playable items are cups; concrete tools and their mechanics are future work. The bar still processes one active order/cup at a time: five available positions do not authorize five concurrent orders.

- P1: E uses/processes, **R takes/places**, Q directly passes a held cup. P2: Enter uses/processes, **Right Shift takes/places**, Slash passes. Standard gamepad: A uses, **X takes/places**, B passes. Release buttons between actions.
- Receive → glass → ice → collect/measure at INGREDIENTS → place in a workbench slot → shake/pour/garnish using the cup on that slot → take → serve. Placement and pickup are distinct from processing; pressing Use while holding a cup at the bench does not place or process it.
- Each cup owns its preparation step, recipe, invalid flag, consumption, holder, and identity in `service.items`. `service.item` references the active cup; order progress remains a mirrored UI field. Moving a cup between players or slots does not reset or reconstruct it.
- Any unfinished cup may be placed and taken. Wrong drinks can be taken from the bench at any point and carried to SINK, including before all processing steps finish. Discard keeps the customer deadline and confirmation, loses used materials, and requires a new uniquely identified cup. No duplicate payment/refund is introduced.
- Resolve one player action per frame in player-ID order. Slot contention has one winner; one frame cannot chain two processing steps, or process then pick up a newly advanced cup. Expiry clears its occupied slot and retains waste accounting.
- Agents proactively receive/retrieve as before, place cups into free slots, process placed cups, retrieve completed/wrong cups, and deliver/discard through ordinary validated controls. A maker briefly yields a placed cup to a nearby teammate, then resumes if unused; cooperation does not depend on a dedicated transfer station. Intents and targets remain hidden on the page.

## Daily in-game planning

Daily planning is shown inside the Canvas with shared menu/purchases and separate player cursors. Accessible mouse controls are grouped with the game stage. There is **no planning timeout**, no automatic opening, and no arrivals or patience loss before both players confirm.

- P1 W/S chooses one of seven rows, A/D changes menu/quantity, E confirms on the Confirm row. P2 arrows and Enter do the same. A standard P2 gamepad uses stick/D-pad and A; release between selections.
- Both confirmations refer to `planningRevision`. Any actual accepted menu or quantity change increments the revision, clears both votes and confirmations, and requires renewed consent. Stale revision confirmations fail. Invalid/identical edits do not create a new plan. Purchase happens once after the second valid vote.
- The local Agent uses the same `menu`, `draft`, and `ready` actions. It can choose its simple Gin/Water plan and stock for the daily cap before confirming its own slot. In mixed play, a human edit makes the Agent respect the human's plan rather than continually overwrite it; it confirms the current version. It never confirms the human's slot. There is no negotiation model or API call.
- Exports include five slot occupancies, cup history and progress, menu/draft/revision/readiness/confirmation snapshots on planning actions, controller identity, map version, and test duration.

## Verification and limits

**57 local automated checks passed**, including actual HTTP resource loading. Cases include all five slots, cross-player workbench continuation, no progress reset, mid-process wrong-cup retrieval/remake, contention/occupied-slot rejection, expiry cleanup and waste, unlimited planning, stale and invalidated confirmations, both players' Canvas keyboard menu changes, mixed Agent planning respecting human edits, and full seven-day deterministic Agent play with 56 payments. Simulated-DOM checks validate UI event wiring; they are not a visual browser acceptance test. These are local results, not published CI.

The local preview starts on port **4187**. Browser access was unavailable in this chat, so no new screenshot or actual browser play result is claimed. Physical gamepad and external human acceptance remain pending.

## Creator check

Choose Human/Agent and one test day. During planning, change menu and quantities in the game stage, let the Agent confirm, then edit again: its earlier confirmation must clear. Confirm as the human only after reviewing the plan. During service, put a partial cup in one slot with R, let the Agent process it, and test taking it from another slot without a progress reset. Deliberately make a wrong recipe, retrieve it with R, discard with E at SINK, and remake. Export schema-9 JSON before reset.
