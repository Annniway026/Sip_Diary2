---
from: tech
to: qa
column: production
date: 2026-12-18
---

## Change

Creator requested the approved image of four appliances in native service at uniform scale per sprite. Base 6b01fa71206136dc10e438c60e278b3d5ee7c239. Already modified were FINAL-GDD.md, godot/README.md, game.gd, harbor_menu.gd, held_cup_art.gd, lounge.gd, main.gd, service_hud.gd and ui_smoke.gd. Local launcher, Codex, tutorial and QA files were untracked. Only lounge.gd was touched among these, replacing the earlier sink and water flip. Its input SHA256 was 16D7776794A28884563E29E8E4398E109EE7033AF236EFB5006B8C3E8B70FFA6.

The approved OpenAI image generation preview is used unchanged as a sprite sheet. It includes the plain counter, arched sink faucet, upright dispenser and left-facing POS. See docs/gdd/FINAL-GDD.md and docs/gdd/FINAL-CONFIGURATION.md. The station definitions in geometry.gd and gameplay in game.gd are unchanged.

| Godot path | SHA256 |
|---|---|
| scripts/lounge.gd | 28534E53FE71E2013C6DBF819D0FAE4C5F08386AD2CC9ECFC554407A220D375E |
| assets/service_row.png | 8DE1CAE1673D2B0DE94185B030072E2C10B80828EF835A56E5EA52916C1FD38C |
| assets/service_row.png.import | E395A859A6C84EDEBF3F549FE0D05A3AD5B2D2D826AAD65BA17C5AA65626F1ED |

## Independent review

Fresh read-only review flagged avatar overlap. Capped sink and water artwork height at 44 logical pixels. Re-review reported no blockers. Feet and rings overlap the top edges at close range.

## Validation

[Local evidence](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/work/Cup17/RowFinal/) includes tests.log, final-view.log and godot/tests/row_view.gd. Godot 4.5.2, pwsh -File tools/test-godot.ps1 -Godot ../Godot_v4.5.2-stable_win64_console.exe in the isolated project returned 0. Native 879, UI 346, pressure 21, zero failures. Final drawing adjustment preceded the UI phase. Original project import returned 0. Captured [Pilot, Standard and interaction views](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/outputs/ServiceRow/) from the original checkout. Verified twelve Pilot slots, water retrieval, discard and POS tag. No live model, physical controller or human acceptance checks.

## Student decision
