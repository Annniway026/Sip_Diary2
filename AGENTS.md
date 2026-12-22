# AGENTS.md

Guidance for any coding agent working in this repository. `CLAUDE.md`
imports this file, so Claude Code reads the same text.

The creator decides scope and accepts, revises or rejects work. You recommend.

- Current game: native Godot/GDScript in `godot/`. Web code (`src/`, `test/`) is reference unless assigned. Preserve unrelated uncommitted work.
- Read the relevant spec in `design/` before changing a rule.
- State, deadlines, inventory and ledger belong to `godot/scripts/game.gd`. UI/customer models cannot invent outcomes or private history.
- For rule changes, cite the rule source and add a distinguishing regression plus a rejected-action case. Verification tasks must not invent defects.
- Native validation: `pwsh -File tools/test-godot.ps1`. Report exact results and omitted checks. Offline tests do not establish live-model, hardware or human acceptance.
- Use fresh-context independent review; reviewer must not repair its own review target. Return blocking findings for correction and re-review.
- Do not read credentials, run live customer models, raise budgets, install dependencies, publish, push, merge or contact others in development tasks.
- Never invent approvals, observations, runs or resolved model identifiers.
