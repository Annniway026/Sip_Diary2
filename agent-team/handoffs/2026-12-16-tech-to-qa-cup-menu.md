---
from: tech
to: qa
column: release
date: 2026-12-16
---
## Use
Task T22 revision v2.3: the Menu-style held-cup panel.

Rules: [design/HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) **v2.3**, section 7 (CP-04a, CP-19, CP-20, 7.5a, 7.6), with the creator's decisions in 7.7 [C-MENU-DECISION]: V2-A, V3-A, exact full-recipe naming from a display-only engine fact, confirmed-recipe vessel shapes, v2 segmenting and CP-12 per-mode reads retained, catalog-derived capacity. The design handoff is [2026-12-16-design-to-tech-cup-menu.md](2026-12-16-design-to-tech-cup-menu.md).

**Base and working tree:**
- Base: `main` at `61786da4e3414d22bbed0af558cc7eef4555b26c`. Nothing is committed.
- The tree already holds earlier uncommitted work (T20–T22, RB, service labels, resin UI). This note covers only the v2.3 panel revision.
- The implementation was started by one development agent (Codex), which stopped before finishing, and completed by a second (Claude Code). The second agent fixed the two failing UI checks listed under "Completion fixes" and regenerated the captures. Both acted as Tech. **The v2.3 tests in `held_cup_ui.gd` were written by the implementing agent, not by QA**, so QA should review them as part of the target.

### Changes
Hashes are sha256 of the working copy.

**`godot/data/drinks/menu.json`** (`08b9004c…6075ad`)
- New `standardDrinks` block holding the three Standard recipes. The values are the ones previously hardcoded as `MENU` in `game.gd` line 18 at the base commit (Gin & Tonic, Whiskey Highball, Sparkling Water: same names, prices and portion counts). No live ratio changed.

**`godot/scripts/game.gd`** (`f6b9a06d…a20a22`)
- `MENU` loads from `catalog.drinks` (Pilot) or `catalog.standardDrinks` (Standard), line 95.
- New `held_cup_exact_recipe(c)` at line 1340 (CP-11 v2.3): returns a recipe id only when the glass's `consumed` matches a full recipe exactly (garnish included, no extras), `prepStep` has reached 3 (guess) or 6 (Standard/recommend), and the shake/pour state matches. It does not replace `identify()` or `item.recipe`.
- Pilot recommend's shaker pour sets `glass.heldCupShakePoured=true` (line 1188) as display evidence.

**`godot/scripts/main.gd`** (`15db5240…68cf17`)
- `held_cup_view()` reads `game.held_cup_exact_recipe(item)` for the footer and vessel profile (`CUP_RECIPE_PROFILES`, line 1620). Segmenting keeps the v2 switch (`public_cup_segments` / `guess_cup_segments`).
- `cup_grow_capacity()` (line 1637) derives the grow-mode slot count from the largest body count in the current mode's catalog.
- The Harbor-style frame, player plate, well, vessel, legend, rim lane, overflow chip and footer per CP-04a / CP-20.
- **Completion fix:** `cup_text_width()` (line 1654) now returns the wider of the advance width and the painted ink width.

**`godot/scripts/held_cup_art.gd`** (`c327f677…d55b`)
- CP-19 `PIGMENTS`, CP-04a `PROFILES`, `vessel_edges()` and `vessel_band()`.
- **Completion fix:** `_profile_left()` interpolates linearly between the CP-04a cross-sections (it used `smoothstep`).

**`godot/tests/held_cup_ui.gd`** (`7ce83d81…fa5f`): v2.3 checks added by the implementing agent; not edited by the completion fixes.

**`godot/test-output/t22/`** (git-ignored): all 12 captures regenerated after the completion fixes, including the new `cap-cup-overflow.png` and `cap-cup-standard-finished.png`.

### Completion fixes (why the first run failed)
| Failing check | Cause | Fix |
|---|---|---|
| CP-11 "all eleven actual bold captions fit the 86 px footer and stay within its painted lane" | "Whiskey Highball" at 10 px has an 85 px advance but 86.47 px of glyph ink, so it stayed at 10 px and its ink crossed the 86 px lane (x 9–95.47 against 9–95). CP-18 bounds painted ink. | Fit on max(advance, ink). The name now drops to 9 px. |
| CP-20 "V3-A paints two garnish marks clear of its 20 px cap and six tapered liquid bands" | The second shaker band started at panel x 8.08; the straight taper between the y 33 and y 66 cross-sections requires ≥ 8.34. `smoothstep` bulges past the straight line near the top of each span. | Linear interpolation between cross-sections, clamped to [0,1]. Cross-section values are unchanged. |

The second fix also changes the silhouettes of the other profiles slightly between cross-sections (the CP-04a values at y 28/33/66/75/85 are met exactly either way). Spec CP-04a asks for "short rounded transitions"; the linear taper has no rounding at the joints. Design or the creator may want to judge the look in the captures.

### Results
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1` (pwsh is not installed). Exit 0.

| Check | Before completion fixes | Now |
|---|---|---|
| Native | 879 / 0 | 879 / 0 |
| UI | 277 / 2 | 277 / 0 |
| Pressure | not run (the script stops at the first failing runner) | 21 / 0 |

WEEK lines: pilot=false cash 140; pilot=true guess=false cash 161; guess cash 177; fake-provider requests 39 accepted 39; scripted vs no-key equal=true; delayed 2.5 s accepted 39, interrupted 0. `T22 PIXEL CHECK y213 x80=8ee9c9 x200=8ee9c9` was printed in the first run.

### Not verified
- No independent review yet. All checks above were run by the implementing agents.
- No physical device, human player or live model. Everything is offline and synthetic; captures come from one Windows machine.
- The completion fixes were checked against the existing tests only; no new test was added for the ink-width fit or the linear taper beyond the two checks that now pass.

### Request
Please do a fresh-context independent QA review of the v2.3 revision against spec section 7 and 7.7, including whether the implementer-written tests cover 7.6 items 3–6 and their rejected cases. Return blocking findings for correction; QA should not patch the review target.

## Student decision
