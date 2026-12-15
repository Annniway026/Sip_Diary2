# T20 — Live LLM customer dialogue — December 15, 2026

Creator request (Dec 15): connect a live LLM to the in-game guess-the-drink dialogue; a simple, inexpensive model is enough. This implements `design/DRINK-DISCOVERY-SPEC.md` section 8, which was deferred from Beta. Work continues after the G4 date by creator decision.

Chain: **Design → Tech → QA**, with a student decision on each handoff.

## Current state (read before acting)

- Pilot ordering (`ordering="guess"`) uses engine template lines only; no model call is made for clues.
- The HTTP adapter `godot/scripts/customer_provider.gd` already exists for the older recommendation flow: environment configuration (`SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, optional endpoint and token rates), JSON-only replies, 3-second deadline, per-visit and per-process call caps, token and spend reservation, and `validate_reply()` in `game.gd`.
- The matched Scripted/Agent comparison and the HPAIR harnesses run the recommendation flow behind `--ordering=recommend`; they must keep passing.

## Steps and owners

1. **Design** writes rule spec `design/LLM-DIALOGUE-SPEC.md` (or a new section 8 in the T19 spec) with a rule ID, source, accepted case and refused case for each rule:
   - What the model receives: persona fields, the 1–3 legal clues for this turn (id + template text), the player action (greet / ask / delivery reaction), and nothing else. Never `targetDrink`, the full menu ranking, other guests or private history.
   - What the model returns: `{clueId, line}` for clue turns; `{line}` for delivery reactions.
   - Validation: legal `clueId`; no drink name, number, price, promise; no spirit or flavor word outside the chosen clue; length limit.
   - Fallback: timeout, cap, invalid output or missing configuration → the template line, and the game never waits beyond the existing deadline.
   - Display: engine keyword chips carry the fact; the model line is shown as tone.
   - Model and budget: a small inexpensive model, per-session spend cap, and the values to put in configuration.
   - Evidence plan: Scripted vs. Agent comparison on asks per order and exact / close / wrong rates.
2. **Student** accepts or revises the spec (and the model/budget choice).
3. **Tech** implements the accepted spec in `customer_provider.gd`, `game.gd` (guess talk) and `main.gd` (pending/tone display), with offline tests using recorded or fake replies; keeps every existing cap and the recommendation flow.
4. **QA** independently reviews: no target leak in the request, validation and fallback cases, cost caps, determinism of the Scripted condition, and the full native suite.
5. **Student** runs the live smoke (agents do not read credentials or make live calls) and records the decision.

## Write scope

- Design: `design/` and `docs/gdd/` only.
- Tech: `godot/scripts/customer_provider.gd`, `godot/scripts/game.gd`, `godot/scripts/conversation.gd`, `godot/scripts/main.gd`, `godot/tests/`, `godot/README.md`.
- QA: no writes during review; report captured by the parent.

## Acceptance

- Spec accepted by the student before any code.
- `pwsh -File tools/test-godot.ps1` passes, including new offline tests: legal and illegal `clueId`, every banned-word class, timeout, call cap, spend cap, missing key → template line, no `targetDrink` in any request body.
- The recommendation flow, matched comparison and HPAIR dry runs still pass.
- A student-run live smoke shows accepted model lines and recorded cost within the cap.
- QA report has no blocking finding.

## Out of scope

Rich customer roster (spec section 9), small talk, new interaction options (separate task).
