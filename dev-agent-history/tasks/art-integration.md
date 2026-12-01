# Hand-drawn art integration · 2026-11-30

Creator authorized replacing in-game art after reviewing current-layout previews.
Scope: main.gd presentation only, new bar_art.gd, handdrawn raster assets/provenance,
ui_smoke.gd presentation checks, README and task/handoff artifacts. Preserve other dirty work.
No game.gd, geometry, economy, deadlines, inventory or model changes.

Acceptance: use reviewed map/setup/settlement art; remove baked characters/dialogue
from environment; keep actors/state/text dynamic; align fixtures and hitboxes to the
existing authoritative rectangles. Default setup keeps three rows, expanded settings
remain accessible, settlement/result have one action, existing modal layers work.
Sources: user request; UI-cleanup.md acceptance 1–4; INITIAL-GDD.md §13 readability.
Run tools/test-godot.ps1, inspect current captures and obtain independent read-only review.
Offline checks do not establish live-model, hardware or human acceptance.

Pre-change dirty main/ui smoke copies: dev-agent-history/runs/art-integration/*-before.gd.txt.
