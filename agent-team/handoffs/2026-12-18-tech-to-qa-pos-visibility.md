---
from: tech
to: qa
column: production
date: 2026-12-18
---

## Change

On base 6b01fa71206136dc10e438c60e278b3d5ee7c239 the creator requested a regenerated POS clear of Bar 6. Existing dirty work included the service row and scale update, tutorial, game, menu, UI scripts and tests, GDD, local configuration and handoffs. Only lounge.gd was already modified among the four files below. The new OpenAI image generation sprite uses the approved service row as reference. The drawer and rounded top are retained by removing six logical pixels of blank countertop in the renderer. Upright bartenders carry items on the aisle side near the POS. The engine interaction coordinates and FINAL-GDD and FINAL-CONFIGURATION gameplay rules are unchanged.

| Godot file | SHA256 |
|---|---|
| scripts/lounge.gd | 1ECA727CE75A22A8BAA4C7F89501639CB1088ABEFFE5D270F09A6747F7FADFED |
| scripts/service_motion.gd | 5733945E5E875BDBCBF99B0AA94DAFAF19E90617471C00DF38845725859FF836 |
| assets/pos_terminal.png | 779770E97BEABF4E6DFD355C1BFB5C488A0BB482720C4CF099AFD855A4475686 |
| assets/pos_terminal.png.import | BF76C4D83B12C2039CB18B3D6034BD55CF1733CB0BAAA6F8BCF108B0F311801F |

## Independent review

Fresh read-only review of the two script changes, captures and pixel results found no blockers.

## Validation

[Local evidence](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/work/Cup17/POSFix/) includes original scripts, verify.gd, final-view.log, motion.log and tests.log. Original project snapshots with two players and tags or with Bar 6 hidden in the temporary scene had identical terminal pixels to the clear view across Pilot and Standard at 960x540 and 1920x1080. [Screenshots](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/outputs/POSFix/). Godot 4.5.2 --headless --path godot --script res://tests/service_motion_check.gd passed 29 checks. Isolated copy pwsh -File tools/test-godot.ps1 -Godot ../Godot_v4.5.2-stable_win64_console.exe exited 0 with native 879, UI 346 and pressure 21, zero failures. All four deployed files match the tested hashes. No physical controller, live provider or human acceptance testing.

## Student decision
