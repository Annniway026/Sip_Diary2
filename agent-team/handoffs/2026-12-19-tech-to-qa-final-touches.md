---
from: tech
to: qa
column: production
date: 2026-12-19
---

## Change

The student locked the art on December 19 and asked for the remaining small fixes before an independent review of the final tree. Base `3eaab0f`, with the uncommitted tutorial, cup art, service art and cleanup already in the working tree.

1. **Open POS hid stock counts.** Guests' wait markers were drawn after the POS panel. `draw_service()` in `main.gd` now draws them first. The order was the same in `gold`.
2. **N7, tutorial tap water.** In practice, the status bar said "Water for a waiting guest" while the tutorial said to pour it out. It now says "Pour this out at the Sink". Normal service keeps its text.
3. **C1, cup tag contrast.** Darker top colours for the P1/P2 badge and the header in `frame_inlay()` (`held_cup_art.gd`).
4. **Unused image.** Removed `godot/assets/pos_terminal.png` and its `.import`; no code referenced them.
5. **`ART-CREDITS.md`** now lists `service_row.png` and `right_counters.png`. Model, dates and prompts are marked as not recorded.

No rule, deadline, stock or ledger change (`game.gd` is untouched here). Tech added four checks to `godot/tests/ui_smoke.gd`: one for POS draw order, one for the practice hint, and one per player for tag and "back" flag contrast of at least 4.5:1. QA should judge whether they are sufficient.

## SHA256

- `godot/scripts/main.gd` `a5721cbb01ae0a58bdec35ebe08612bd74ae66791366be8da79be630586f616a`
- `godot/scripts/held_cup_art.gd` `dcbce7c0d5657613606ca10119908e02eee3966e2e597b38bbba729aa1127c29`
- `godot/scripts/lounge.gd` `7cd190df02068da24f0839200dbdef5d4699edfb90d637beb809dd0469a0f023`
- `godot/scripts/service_motion.gd` `708686bf9133286903b8023d2cfc8ee62d385558e40e1eaab3cb72bd17ae9df7`
- `godot/scripts/game.gd` `1f727898bc639673a6c5ffdcc6c5100b1a9b84ae14a24aba9fdc1bf1c6fefeb9`
- `godot/scripts/beginner_tutorial.gd` `a5276a3236765f65b2aa9323e43ed75c227061a8bbcc9cc7d9d5406100b34e57`
- `godot/tests/ui_smoke.gd` `4de55652e5ee09f249adfbe9c65e9341e364e0cfb75fad5f2146ec5e796bfb92`
- `godot/assets/service_row.png` `8de1cae1673d2b0de94185b030072e2c10b80828ef835a56e5ea52916c1fd38c`
- `godot/assets/right_counters.png` `1fb606c3ea5374d3ef6c78b727b21346cc8272e90d261adf73e3309eb5267c35`

## Validation

December 19, Godot 4.5.2, offline, the four runners started in parallel on the hashes above, each with its own user-data folder:

- `run_tests.gd`: 879 checks, 0 failures
- `ui_smoke.gd` with the comparison fixture: 350 checks, 0 failures (346 before, 4 added)
- `pressure_review.gd`: 21 checks, 0 failures
- `service_motion_check.gd`: 29 checks, 0 failures

Real-window captures of the open POS and the practice shift show the first two fixes. The suite's saved pixel captures in the ignored `godot/test-output/t22/` still date from December 16, so its pixel checks do not cover the new art (QA note C2).

Not checked: physical keyboard or gamepad, human players, live model, Windows or Web export of this tree, remote CI.

## Student decision
