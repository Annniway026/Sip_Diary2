# Godot migration — pre-migration baseline

Date: November 28, 2026 (America/New_York).

This is evidence for the existing Web implementation only. No Godot implementation, Godot screenshot, physical controller test or human playtest was performed by this check.

- Workspace: SipDiary_2; current package version 0.17.0; Node v26.13.0.
- The working tree already contained modified and untracked P07 work before this task. Tests ran against those files, not a clean committed release. Existing modifications were preserved.
- `npm test`: 122 tests, 120 passed, 2 failed. Both failures were loopback HTTP tests in `test/serve.test.js` with `connect EACCES 127.0.0.1`; the sandbox blocked client connections.
- `node --test test/serve.test.js`, rerun outside the sandbox: 2 tests, 2 passed. This isolates the two observed failures to the sandbox environment. The full suite was not rerun outside the sandbox; do not label that unperformed command as a 122/122 run.
- The first run passed the simulated browser seven-day flow, controller/agent seven-day flow, collision/navigation, dialogue pilot, planning, preparation, ownership, courtesy water, customer validation, relationships, economy and POS tests.
- `Get-Command godot*` found no Godot executable on PATH. A local Godot cache directory exists, which does not establish an executable version or working native project.
- No packages, fonts, Godot binaries or art assets were installed. No provider key was configured and no live model expense was incurred by these tests.

The [migration plan](../docs/gdd/GODOT-MIGRATION.md) defines new native acceptance. Previous Web results are reference evidence and must not be relabeled as Godot results.
