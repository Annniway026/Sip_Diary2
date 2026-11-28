# Godot six-cocktail menu — 2026-11-28

Build `godot-0.2.0`, session schema 20. Default Dialogue Pilot uses Daiquiri, Margarita, Mojito, Negroni, Old Fashioned and Espresso Martini, plus Sparkling Water. Standard retains the original catalog for Web parity.

Source: local BarKnowledge `data/iba_cocktails.json`, snapshot retrieved 2026-11-13. All six source records were compared to the original database and match exactly. Flavor tags, prices and integer stock portions are authored game parameters. Source database was read only; gameplay uses the checked-in subset without an external path dependency.

Validation: Godot 4.5.2 import passed; 245 domain checks and 20 synthetic scene/input checks passed. Includes per-cocktail actual preparation, stock deductions, payment and verified memory, hard restrictions, and two seven-day movement/action simulations (Standard and Pilot), each with 21 deliveries and complete cleanup. Pilot finished with $200; ledger reconciled. No live-model, physical controller or human playtest claimed.

Actual 960×540 render: [planning](godot/six-cocktail-planning.png). Visually inspected: two-column ingredient purchase controls, both confirmations, budget and all seven flavor entries fit inside their panels.

All six are available now. Progressive unlocks and acquired-clue-only recommendation selection remain future work; existing dialogue behavior is retained for this increment.
