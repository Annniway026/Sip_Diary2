---
from: student
to: design
column: production
date: 2026-12-15
---
## Use
Task [T20 live LLM dialogue](../tasks/T20-live-llm-dialogue.md). Rule sources: `design/DRINK-DISCOVERY-SPEC.md` section 8 (LLM customer expression), the existing adapter `godot/scripts/customer_provider.gd` and `validate_reply()` in `godot/scripts/game.gd` (read only). Creator decision Dec 15: connect a live LLM to the guess-the-drink dialogue; a simple, inexpensive model is enough.

## Produce
A rule spec for the model's part of each guess turn: the request fields (never the hidden target), the reply shape `{clueId, line}`, validation, fallback to the template line, display (chips carry facts, the line carries tone), the model and per-session budget, and the Scripted-vs-Agent evidence plan. Each rule with an ID, its source, an accepted case and a refused case.

## Accepted when
The student accepts the spec, including the model and budget, before Tech starts; Tech can implement and QA can check every rule from the spec alone.

## Evidence
Commit SHA of the spec, and the next handoff note design -> tech.

## Student decision
Pending: the student accepts or revises the spec before it goes to Tech.
