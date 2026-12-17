---
from: design
to: qa
column: release
date: 2026-12-16
---

## Use

Use the creator-approved [section 7](../../design/HELD-CUP-PANEL-SPEC.md#7-menu-style-revision-v23). The [mock](../../design/held-cup-panel-mock.svg) illustrates V2-A and V3-A.

## Produce

Author the deferred section 7.6 checks for geometry, exact naming, shaker overflow and pigment/ice rendering. Check the Standard and Pilot screenshots and paired Table 1 captures. A separate fresh-context reviewer inspects the production changes and tests, returns any findings to Tech, and does not repair the review target.

## Accepted when

Each changed rule has both an accepted regression and a distinguishing rejected case. Check the missing-garnish case even if the legacy engine field contains a recipe ID, the exact case where the order is for another recipe, simultaneous rim and body overflow, and both originally near pigment pairs. Check painted bounds and the actual opaque core pixels alongside the nominal token values. Record exact native suite counts, exit status and any omitted checks.

## Evidence

The proposed palette reaches ΔE 18.74 for vodka/ice and 20.16 for rum/whiskey. Section 7.6 lists the renderer, profile, legacy recipe and order-invariance fixtures to run after Tech implements the approved design. The mock is design evidence; native screenshot and test evidence is pending.

## Student decision

December 16, 2026, [C-MENU-DECISION], creator reply in this chat. Approved V2-A, V3-A, exact engine-owned naming and confirmed-recipe profiles. Retain v2 segmenting and CP-12 per-mode reads. Use an eight-portion fixture to distinguish catalog-derived capacity from a hardcoded six. Test grouped legend rows and a visible limit case. Live recipe ratios and gameplay are outside scope.
