---
from: tech
to: qa
column: production
date: 2026-12-18
---

## Change

Follow-up to the service-row handoff on base 6b01fa71206136dc10e438c60e278b3d5ee7c239. The creator requested proportional sink, water and register artwork with sage cabinetry matching the bar. The existing dirty tree included the service row, tutorial, GDD, native scripts, smoke tests and local launcher files. Changed only two already modified files. The sink and register use the original cabinet art. The player sprite eases up by at most 16 logical pixels near the sink and dispenser. As in FINAL-GDD and FINAL-CONFIGURATION, gameplay and interaction coordinates remain engine-owned.

| Godot script | Before SHA256 | After SHA256 |
|---|---|---|
| lounge.gd | 28534E53FE71E2013C6DBF819D0FAE4C5F08386AD2CC9ECFC554407A220D375E | 2CEBA359B596A739A554103780CF2A18E9979AA6C0E1ED9ED36C42FE9B49AC0E |
| main.gd | 84D357418C756D445965C00E00381F7B3FB81E25F4C5C7C1AA05B005A3FC4C31 | 309CB039D2EFA4104FD8F29173309903B3236D14181190BF3E228917122CBFC4 |

## Independent review

Fresh read-only review checked both diffs and staged views. No blocking findings. The avatar ring can still cross the top edge of fixtures at interaction distance.

## Validation

[Local evidence](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/work/Cup17/RowScale/) includes tests.log, motion.log and final-view.log. Godot 4.5.2. In the isolated copy, pwsh -File tools/test-godot.ps1 -Godot ../Godot_v4.5.2-stable_win64_console.exe exited 0 with native 879, UI 346 and pressure 21 checks, all passing. Both script hashes matched the original deployment. Original project --headless --path godot --script res://tests/service_motion_check.gd passed 29 checks. [Original project captures](file:///C:/Users/anniw/Documents/Codex/2026-12-15/sipdiary2-ui/outputs/ServiceScale/) cover Pilot, Standard and two-player use. No live provider, physical controller or human acceptance testing.

## Student decision
