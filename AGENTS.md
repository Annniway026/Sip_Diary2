# SipDiary 2 development instructions

- Current game: native Godot/GDScript. Web code is reference unless assigned. Preserve unrelated uncommitted work.
- Read `agent-team/manifest.json`, selected role contract, task and relevant GDD/configuration rules before acting.
- State, deadlines, inventory and ledger belong to `godot/scripts/game.gd`. UI/customer models cannot invent outcomes or private history. Development agents and runtime agents have separate permissions.
- For rule changes, cite the rule source and add a distinguishing regression plus a rejected-action case. Verification tasks must not invent defects.
- Native validation: `pwsh -File tools/test-godot.ps1`. Report exact results and omitted checks. Offline tests do not establish live-model, hardware or human acceptance.
- Use fresh-context independent review; reviewer must not repair its own review target. Return blocking findings for correction and re-review.
- Do not read credentials, run live customer models, raise budgets, install dependencies, publish, push, merge or contact others in development tasks.
- Creator decides scope and accept/revise/reject. Never invent approvals, observations, runs or resolved model identifiers.
