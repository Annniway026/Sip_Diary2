---
from: tech
to: qa
column: production
date: 2026-12-19
---

## Creator-directed repository cleanup

Scope: remove confirmed unused old art and code, consolidate duplicate native CI, preserve the current game logic and rerun the offline checks. No rule change. Base `3eaab0f1d201189bc3a352ea1b9e7c31d0d1b456`; initial worktree was dirty in the GDD, Godot README, game, harbor menu, held-cup art, lounge, main, service HUD, service motion, UI smoke and untracked tutorial, new service textures and earlier handoffs. The cleanup only edits the two specified unused functions/state in the existing modified scripts. Recent untracked service art and tutorial remain outside this scope.

- Removed unreferenced `godot/scripts/bar_art.gd` and its UID; removed `poll_pad_aux()` and `pad_aux` from `main.gd` (controller events already handled in `_input()`), and uncalled `text_tint()` from `held_cup_art.gd`.
- Retired `godot/assets/sipdiary/art/` and `characters/`. Sixteen identical PNG copies and 33 obsolete Godot import files were removed (19,783,696 bytes); 23 unique images and metadata files were moved byte-for-byte into `design/sipdiary-art-source/retired-godot/` (10,715,697 bytes). The design README records the mapping to original copies; former manifests remain as historical records. Runtime source tree reduced by 30,499,393 bytes; package savings are unmeasured.
- Removed `.github/workflows/godot-tests.yml`. The existing `Final` native job retains all three runners through `tools/test-godot.ps1`, pinned engine 4.5.2 and artifact upload; the team and Web workflows remain. Current README, launcher manifest and documentation links point to `final.yml`; recorded historical CI runs remain attributed to their original revisions.

Rule/architecture references: `AGENTS.md`, `docs/gdd/FINAL-GDD.md` §§4–10 and `docs/gdd/FINAL-CONFIGURATION.md` §1; no gameplay behavior is intentionally changed.

### Review inputs

| File | SHA-256 |
| --- | --- |
| `godot/scripts/main.gd` | `991FE373685FAA807087C316D87A159B3F26990D56037062E58FEEFFEDD07A40` |
| `godot/scripts/held_cup_art.gd` | `DC2D5D38D279BE1609F0FEDAB3B1BCAB0ADFD9EF4A6DB18657D70EE0170A2CC7` |
| `.github/workflows/final.yml` | `FF6F6463312842F70DC806AD9D360D71B1EF41A72DA61CB3B2ECE1F3A7D54749` |
| `tools/test-godot.ps1` | `66FCB07E2F41F2360660A9EC41A9E02E919763216D9516F5327861E5939AE82B` |
| `design/sipdiary-art-source/README.md` | `92DD5F04E53E2C1F8DE4720D80AF36EEAFE56904E3E9CDDEB49C97AADDE58B52` |
| `dev-agent-history/manifest.json` | `2FA82B5EAD97957F050A1472B4C9BED63748449FF59105CB47553DA14A82ADE3` |
| `godot/README.md` after QA link correction | `0AD9594A0350B276792322DC8E10144A5D51E60912AC747DFC07C71DA713B5C5` |

### Validation

Pre-cleanup baseline (December 19, same dirty worktree): `pwsh -File tools/test-godot.ps1` exit 0, native 879/0, UI 346/0, pressure 21/0.

Post-cleanup parent runs (December 19):

- `pwsh -File tools/test-godot.ps1`, Godot 4.5.2, exit 0: native **879/0**, UI **346/0** (synthetic input), pressure **21/0**. The three seven-day automated modes each completed with 21 payments, cash 140/161/177 and Successful week. Local ignored logs: `.tools/import-output.txt`, `.tools/run_tests.gd.txt`, `.tools/ui_smoke.gd.txt`, `.tools/pressure_review.gd.txt`.
- `npm test`, exit 0: 127 passed, 0 failed, 0 skipped.
- `python -m team validate`, exit 0: `agents=3 origin_notes=1`.
- `git diff --check`, exit 0; Git reported working-copy line-ending notices.

Independent QA found one stale provenance link in `godot/README.md`. Tech corrected it and QA rechecked it. [QA review](2026-12-19-qa-to-student-redundancy-cleanup.md). No live calls, physical input, human playtest, package export, Python team unit-suite rerun or remote CI run.

Student decision: pending.
