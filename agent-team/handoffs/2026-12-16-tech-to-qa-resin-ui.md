---
from: tech
to: qa
column: production
date: 2026-12-16
---

## Change

The creator requested that the reviewed Resin-Bridge presentation be integrated into the original Godot project. The Godot source at `61786da4e3414d22bbed0af558cc7eef4555b26c` matches `ff05cbc` before integration. The initial working status exposed an unrelated untracked `.codex/` directory. The earlier Resin-Bridge baseline matched the original project after normalizing line endings.

The main scene now uses the soft-vinyl menu, service room, controls, ingredient textures and character animations. The existing project settings gained a 60 FPS cap and disabled VSync. Short UI sound cues cover shaking and emptying a shaker. Screenshot mode suspends audio before staging a scene. Standard shows the selected recipe while holding a glass and labels the workbench button Bench. Settlement identifies the receipt counts as Today or Final day.

The GDD's interface requirements and the final configuration's authoritative state boundary still apply. T22 cup boundaries, the guess-mode knowledge boundary and rule 6a remain covered by the existing tests. This integration changes presentation and does not change gameplay rules. All game, provider, agent, geometry, input, data, scenes and pre-existing test sources match the pre-integration snapshot byte for byte.

The scope is 4 modified Godot files and 54 additions. The pre-integration zip and file manifest with SHA-256 values are in `.tools/resin-integration-20261216-135351/` on this checkout.

## Independent review

The read-only reviewer compared the original project, Resin-Bridge and the integrated tree. The review identified three issues with Standard selection, workbench labels and final-day settlement labels. The implementer corrected them. The reviewer confirmed those changes on re-review and reported no remaining findings in that scope.

## Validation

The repository uses Godot 4.5.2 Standard. Tests emulate keyboard and other inputs. Online customer calls, physical-device acceptance, human play and release approval remain unverified.

- Local asset import, main-menu capture, Standard held-cup capture and returned-glass capture succeeded. The pack startup probe found 21 profiles, 7 cocktails and the bundled font.
- Godot 4.5.2 UI smoke passed 243 checks, including the Table 1 pixel probe. The separate pressure runner passed 21 checks.
- The additional title input suite passed 20 checks. The title idle and live lounge suites passed. The action preview verified moving, shaking, pouring and emptying a glass. The motion suite passed 17 checks, and the returned-glass preview passed 6 checks.
- Gold-level acceptance remains a creator decision. This working-tree integration has no commit or push.
- The full native gameplay and offline dialogue suite passed 877 checks. The gameplay runner used `pwsh -NoProfile -File tools/test-godot.ps1` from the repository root.
- The final integrated UI also passed 243 checks including the pixel probe under Godot 4.7.2.
- The full Godot 4.5.2 repository test command exited 0. Native 877, UI 243 and pressure 21, with zero failures in each suite.
