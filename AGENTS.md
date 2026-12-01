# AGENTS.md

Guidance for any coding agent working in this repository. `CLAUDE.md`
imports this file, so Claude Code reads the same text.

This is a student's own repository for their final game in AI in Practice:
Game Design and Development (Columbia, Fall 2026).

You recommend; the student decides; the instructor approves gates. You never approve a gate, merge a pull request, or change a deadline.

- `agent-team/` holds the student's role files, handoffs, and origin notes.
  The generated files (`agent-team/team.json`, `agent-team/coverage-map.md`,
  `agent-team/board.html`, `.claude/agents/team-<id>.md`, and
  `.agents/skills/team-<id>/SKILL.md`) are written by `python -m team render`,
  never by hand. Change a role file, then run `render`.
- QA writes tests, never game code.
- The student keeps every decision: they act as Executive Producer and
  Creative Director, and the instructor approves gates.
- The project's original development-agent contracts, launcher manifest and
  run evidence live in `dev-agent-history/` (historical archive; launcher
  configuration still works from the repository root).

## SipDiary 2 development instructions

- Current game: native Godot/GDScript. Web code is reference unless assigned. Preserve unrelated uncommitted work.
- Read `dev-agent-history/manifest.json`, selected role contract, task and relevant GDD/configuration rules before acting.
- State, deadlines, inventory and ledger belong to `godot/scripts/game.gd`. UI/customer models cannot invent outcomes or private history. Development agents and runtime agents have separate permissions.
- For rule changes, cite the rule source and add a distinguishing regression plus a rejected-action case. Verification tasks must not invent defects.
- Native validation: `pwsh -File tools/test-godot.ps1`. Report exact results and omitted checks. Offline tests do not establish live-model, hardware or human acceptance.
- Use fresh-context independent review; reviewer must not repair its own review target. Return blocking findings for correction and re-review.
- Do not read credentials, run live customer models, raise budgets, install dependencies, publish, push, merge or contact others in development tasks.
- Creator decides scope and accept/revise/reject. Never invent approvals, observations, runs or resolved model identifiers.
