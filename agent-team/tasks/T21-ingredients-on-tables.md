# T21 — Ingredients on tables — December 15, 2026

Creator request (Dec 15): check where every ingredient sits; they currently read as being on the floor and should be organised onto tables. Work continues after the G4 date by creator decision.

Chain: **Design → Tech → QA**, with a student decision on each handoff.

## Current state (read before acting)

- Pilot has 24 ingredient spots defined in `godot/scripts/geometry.gd` (`use_shelves()`):
  - Back bar (12 bottles: `BACK_BAR`) — rects at y 544–574 along the lower edge of the left bar counter (`return` collider), stand points at y 596.
  - Front shelf (12 fruit/pantry items: `FRONT_SHELF`) — rects at y 804–860 along the bottom wall where the Ingredients station used to be, stand points at y 782; drawn by `main.gd` `draw_shelves()` as dark planks on the floor.
- R adds the ingredient at the nearest spot unless a station (Ice, Glasses) is closer (`shelf_at()`). Only unlocked ingredients are drawn; spots never move between days.
- Icons: `godot/scripts/ingredient_art.gd`. Standard mode keeps its single Ingredients station and must not change.

## Steps and owners

1. **Design** writes a layout spec `design/INGREDIENT-LAYOUT-SPEC.md` with rule IDs:
   - Which table or counter each ingredient group sits on (e.g. spirits on a back-bar counter, citrus and garnish on a prep table), with sketch coordinates in the 1240×900 rule space.
   - Reach: where a player stands for each spot; no two spots so close that the wrong one is picked; Ice and Glasses still win when closer.
   - Fixed positions across days; locked items keep an empty place.
   - Traffic: both players and the Agent teammate can reach glass → ice → ingredients → workbench → seats without blocking each other.
   - What counts as "on a table" visually (table art, item drawn on the top surface, not on the floor).
2. **Student** accepts or revises the layout (screenshot mock or sketch is enough).
3. **Tech** implements the accepted layout in `geometry.gd` (spots, colliders, stand points, path graph) and `main.gd` / `bar_art.gd` (table drawing), and adds a capture screen for the new layout.
4. **QA** independently reviews: every spot reachable and selectable, no wrong-spot picks at boundaries, no blocked paths, Standard unchanged, captures readable, full suite.

## Write scope

- Design: `design/` only.
- Tech: `godot/scripts/geometry.gd`, `godot/scripts/main.gd`, `godot/scripts/bar_art.gd`, `godot/scripts/ingredient_art.gd`, `godot/tests/`, `godot/README.md`.
- QA: no writes during review.

## Acceptance

- Layout accepted by the student before code.
- `pwsh -File tools/test-godot.ps1` passes, with new checks: every spot's stand point can stand and is reachable, `shelf_at()` at each stand point returns that spot, Ice and Glasses keep priority at their own stand points, all 24 spots on tables (none on the floor band), Standard has no shelves.
- Agent seven-day guess week still serves 21/21.
- Day 1 and Day 7 captures reviewed by the student.
- QA report has no blocking finding.

## Out of scope

New ingredients, recipe changes, UI overhaul (separate task).
