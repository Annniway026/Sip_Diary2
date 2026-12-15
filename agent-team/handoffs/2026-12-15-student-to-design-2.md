---
from: student
to: design
column: production
date: 2026-12-15
---
## Use
Task [T21 ingredients on tables](../tasks/T21-ingredients-on-tables.md). Sources: the current 24 ingredient spots in `godot/scripts/geometry.gd` (`use_shelves()`, `shelf_at()`), their drawing in `godot/scripts/main.gd` (`draw_shelves()`), and the T18 shelf rules in `godot/README.md` (read only). Creator decision Dec 15: ingredients read as sitting on the floor and should be organised onto tables.

## Produce
A layout spec: which table or counter each ingredient group sits on, where players stand to reach each spot, fixed positions across days, priority of Ice and Glasses, and walking routes for both players and the Agent teammate. Each rule with an ID, an accepted case and a refused case; a sketch or mock screenshot is enough for the look.

## Accepted when
The student accepts the layout before Tech starts; Tech can implement and QA can check every rule from the spec alone.

## Evidence
Commit SHA of the spec, the sketch or mock, and the next handoff note design -> tech.

## Student decision
Pending: the student accepts or revises the layout before it goes to Tech.
