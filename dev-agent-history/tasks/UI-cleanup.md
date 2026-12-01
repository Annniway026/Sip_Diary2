# UI cleanup task · 2026-11-30

Creator request: remove the service right status sidebar; show player/customer conversations in floating dialogue boxes; reduce setup and settlement to core actions.

Scope: `godot/scripts/main.gd`, `godot/tests/ui_smoke.gd`, `godot/README.md`, task/handoff/run artifacts for this change. Preserve all existing dirty work. No gameplay rule changes; game.gd remains authoritative.

Acceptance:
1. Service has no right status sidebar. Required material/recipe feedback stays available contextually; map uses recovered space.
2. Two simultaneous conversations have readable, distinct floating cards, player-labelled choices, existing paging and verified-memory boundaries. Pending choices stay unavailable; stale or invalid choices cannot change orders. Diary/POS/pause modal layering remains usable.
3. Initial setup prioritizes controllers/start; secondary options remain accessible via settings. Day settlement has one next-day action, week result one return action. Export remains on F5. Keyboard and mouse agree.
4. Native offline suite passes; captures inspected if rendering available. No live models, hardware or human acceptance claimed.

Sources: creator request supersedes previous visible sidebar layout; INITIAL-GDD.md lines 202, 212, 236, 321–335 (simultaneous operation, continuous clock/patience, bounded readable dialogue, authoritative responses and essential feedback); INITIAL-CONFIGURATION.md native/pilot rules; godot/README.md controls. No economic/timing/agent rule changes authorized.

Base HEAD: 115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce. Tree was already dirty in many source/config/docs; exact pre-task main/ui smoke copies in dev-agent-history/runs/ui-cleanup/. Model identifiers unavailable. Implementation and test agents inherit host settings; independent reviewer uses fresh context and does not repair target.
