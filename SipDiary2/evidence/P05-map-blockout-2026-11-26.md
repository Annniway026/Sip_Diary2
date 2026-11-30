# Functional map blockout — November 26, 2026

Build `p05-0.7.0`; map `perimeter-blockout-v1`; schema 8 now includes `runConfiguration.map`. Based on the creator's perimeter layout. Rectangles are walkable test areas; final art and furniture collisions are deferred.

## Implemented layout

Left: glasses above ice. Top: workstation. Bottom: ingredients and sink. Right: order/serve above a separate handoff area. Center: shared floor. No player role assignment, task/plan overlays, or Agent destination markers.

`src/map.js` defines visible rectangles and approach points. Humans and Agents use the nearest area within 42 world pixels of its edge. Corner distance is Euclidean. One nearest area wins overlapping reach zones; the same selection drives highlighting and action validation.

The loop remains eight actions: receive → glass → ice → collect/measure at INGREDIENTS → shake → pour → garnish at WORKSTATION → serve. Ingredient measurement and deduction move to INGREDIENTS; no extra step or duplicate charge is added. Wrong recipe selection applies there. Sink/remake, short sessions, patience, arrivals, stock, and ledger rules are retained. Agent handoff approaches move to separate positions beside the new right-hand area. Arrival tolerance was corrected after a test found Agents could stop just outside interaction range.

## Verification

`npm test`: **55 passed / 0 failed** locally, including actual HTTP loading. Checks cover seven approach points, edge distance, exact range boundary, nearest-area selection, ingredient collection rejected at WORKSTATION, manual keyboard service, both mixed controller directions, sink/remake accounting, and a seven-day deterministic Agent/Agent fixture with 56 payments. This does not establish published CI or external-player acceptance.

Browser smoke check on port 4186: visually inspected seven rectangles and proximity highlighting. One-day Agent/Agent session `12b50dad-4a98-4112-b710-7f12f92917af`, seed `191699578`: P2 received order-1 Sparkling Water, P1 measured at frame 286, and P2 delivered at frame 514 after handoff. One $5 payment raised cash from $60 to $65, with one handoff. This short observation is not a saved full-session trace. The preview was reset to P1 Human, P2 Agent, one-day setup afterward.

## Creator retest

1. Start a one-day Human/Agent session, stock the menu, and select the human Ready button.
2. Check that the intended rectangle highlights near each area, especially between order/serve and handoff, and between ingredients and sink.
3. Split preparation using direct passing or HANDOFF. Observe the Agent using the new glass/ingredient route.
4. Choose a wrong recipe at INGREDIENTS, discard at SINK, return to Match ticket, fetch a new glass, and serve. Patience must keep running; waste is counted once.
5. Export before reset and confirm the build/map version. Tune from observed route confusion and accidental interactions before adding artwork or collision.
