# Godot six-cocktail menu — 2026-11-28

Build `godot-0.2.0`, session schema 20. Default Dialogue Pilot uses Daiquiri, Margarita, Mojito, Negroni, Old Fashioned and Espresso Martini, plus Sparkling Water. Standard retains the original catalog for Web parity.

Source: local BarKnowledge `data/iba_cocktails.json`, snapshot retrieved 2026-11-13. All six source records were compared to the original database and match exactly. Flavor tags, prices and integer stock portions are authored game parameters. Source database was read only; gameplay uses the checked-in subset without an external path dependency.

Validation: Godot 4.5.2 import passed; 245 domain checks and 20 synthetic scene/input checks passed. Includes per-cocktail actual preparation, stock deductions, payment and verified memory, hard restrictions, and two seven-day movement/action simulations (Standard and Pilot), each with 21 deliveries and complete cleanup. Pilot finished with $200; ledger reconciled. No live-model, physical controller or human playtest claimed.

Actual 960×540 render: [planning](godot/six-cocktail-planning.png). Visually inspected: two-column ingredient purchase controls, both confirmations, budget and all seven flavor entries fit inside their panels.

All six are available now. Progressive unlocks and acquired-clue-only recommendation selection remain future work; existing dialogue behavior is retained for this increment.

## G2/G3 progress-audit rerun — November 28

Command: `tools/test-godot.ps1`, source checkpoint `9472241` (documentation edits in working tree). Exit 0. Native suite: **245 checks, 0 failures**; scene suite: **20 checks, 0 failures**. Standard week: 16,887 ticks, 21 payments, $140 final cash. Pilot week: 17,052 ticks, 21 payments, $200 final cash. Both report Successful week. Logs: ignored `.tools/run_tests.gd.txt` and `.tools/ui_smoke.gd.txt` (local, not published CI artifacts).

This rerun verifies current deterministic behavior only; it adds no human, physical-device, real-model or remote CI evidence.
