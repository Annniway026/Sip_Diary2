---
from: design
to: tech
column: release
date: 2026-12-16
---

## Use

Use [HELD-CUP-PANEL-SPEC.md v2.4](../../design/HELD-CUP-PANEL-SPEC.md#78-rectangle-and-bare-name-revision-v24), section 7.8:
- CP-04b, the rectangle vessel;
- CP-11b, the bare-name footer;
- CP-21, which vessel each held item uses.

The matching regressions are 7.6 items 7–9. The creator approved v2.4 with R1-B, R2-A and R3-A [C-1216-CUPd, C-1216-CUPe]; see 7.7. The [mock](../../design/held-cup-panel-mock.svg) shows the footer "Negroni" with no "=". Its exact Negroni in a coral rocks glass and its unchanged shaker are both correct under R1-B and R3-A.

## Produce

- **Order glasses without the exact fact.** Draw every order glass whose `held_cup_exact_recipe` is "" as one rectangle:
  - outer x 10–52, y 28–85, panel-local;
  - straight vertical sides and square corners;
  - interior x 11–51;
  - body y 28–75 and ice y 75–85, as now;
  - cream glint at y 29, vertical side glints at x 12 and 50, and a warm base line at y 83.5;
  - nothing painted at y 86–88.

  This covers empty, iced, partial, overflowing and incomplete handed-back glasses. A handed-back glass keeps its coral outline. The rectangle replaces the neutral rocks tumbler.
- **Exact glasses (R1-B).** Once the exact fact names a recipe, use that recipe's CP-04a confirmed profile (`CUP_RECIPE_PROFILES`). This applies to handed-back glasses too, with the coral outline.
- **Courtesy glass (R2-A).** Draw the same rectangle, at y 28–75, with no ice band. A filled glass fills the body with plain water. No footer.
- **Shaker (R3-A).** The shaker profile and the V3-A cap stay unchanged.
- **Footer.** The text is exactly `MENU[id].name`, with no "=" prefix. Fit it in the 86 px lane, measuring max(advance, ink): 10 px first, then 9 px, then an ellipsis at 9 px. When a name appears is unchanged.
- **Unchanged:** no change to the `game.gd` naming logic, segmenting, CP-12 reads, delivery, the ledger or any customer-model input.
- **README:** update `godot/README.md` line 105, which still describes the "= Drink" footer.
- **Captures:** regenerate the 7.6 captures. Include `cup-profiles-sheet.png` with an incomplete rectangle glass and a courtesy glass beside the confirmed shapes, and add an incomplete handed-back glass.

## Accepted when

- 7.6 items 7, 8 and 9 hold in their accepted and rejected forms, alongside the retained items 3–6. In particular:
  - an iced glass with gin only (one portion short of a Gin & Tonic) draws the rectangle, not the balloon, and has no footer;
  - adding tonic gives the balloon and "Gin & Tonic";
  - no footer starts with "=";
  - changing only the guest's order changes neither the shape nor the name in any mode;
  - the courtesy glass is the rectangle with no ice band;
  - the shaker is unchanged.
- The affected assertions in `held_cup_ui.gd` are updated to v2.4:
  - the "= Name" labels at lines 126, 171, 355, 367, 374, 381 and 384;
  - the rocks profile at line 362 for an incomplete Negroni.

  The coupe (356) and balloon (384) profile checks stay valid. QA authors or reviews these changes, following the v2.3 process.
- A full `tools/test-godot.ps1` run reports its exact counts, and the WEEK lines are unchanged.
- A fresh-context independent review reports no blocking findings.

## Evidence

- **Creator's words:** quoted verbatim with translations in Sources [C-1216-CUPd] and [C-1216-CUPe].
- **Code facts** (working tree, December 16, 2026):
  - `main.gd`: `CUP_RECIPE_PROFILES` line 1620, `fit_cup_label()` 1668, `held_cup_view()` 1673–1724, `cup_vessel_edge()` 1851–1864;
  - `held_cup_art.gd`: `PROFILES` and the mirror about x 31.
- **Corner clearance:** from the well geometry, the well's inner edges are at x ≈ 8.06 and ≈ 53.94 at y 85.
- **Font width:** "Whiskey Highball" has 86.47 px of ink at 10 px, per the [Tech note](2026-12-16-tech-to-qa-cup-menu.md).
- **Look-alike shapes:** from `godot/test-output/t22/cup-profiles-sheet.png`, which is a capture, not a playtest observation. Their redesign is open (spec section 6).
- No test was run for this note, and no player has seen the panel.

## Student decision

December 16, 2026, creator, in the development chat, relayed by the coordinator. Spec references: [C-1216-CUPd] and [C-1216-CUPe].

- Decisions [C-1216-CUPd] (translated from Chinese): (1) Until it is done, there is no need to tell glass types apart; use one rectangle, the same width at the top and the bottom, to represent the glass. (2) Once the glass perfectly matches one drink's recipe, show the name directly, without the prefix "=".
- The coordinator restated the reading of item 1 to the creator: a rectangle until the exact fact names the recipe, then the v2.3 confirmed shapes, with the shapes left open. The creator replied (translated from Chinese): "The reading is right; show me when Design is done". This selects **R1-B**.
- Asked "Follow Design's recommendation for both R2, the water glass, and R3, the shaker?", the creator replied: "Follow the recommendations for both" (both translated from Chinese). This selects **R2-A** (rectangle courtesy glass, no ice band) and **R3-A** (shaker unchanged).

The creator approved v2.4 with R1-B, R2-A and R3-A. Visual acceptance of the implemented build remains a separate creator decision after the captures.
