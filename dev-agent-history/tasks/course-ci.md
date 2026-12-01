# Course repository CI repair — November 30, 2026

Request: connect the native game's deterministic checks to the course repository CI. No game rule or runtime change.

Authority: creator's G2/G3 assignment requires deterministic tests in CI on every PR. Course `team/README.md`, CI section, directs replacement of the placeholder game test command. Preserve the root course team checks, read-only token, credential-free checkout and existing game runner.

Base: course import branch `codex/course-submission`, HEAD `f88795f`; clean working tree at task start. Native source imported from `d0cf4f7`. Preserve unrelated root `sites/` work.

Write scope: root `.github/workflows/final.yml`, root `README.md`, this task and `SipDiary2/dev-agent-history/handoffs/course-ci.md`. No edits to game, game tests, team tooling or generated team files. No credentials, live models, dependency installation, push, merge or publication.

Acceptance:
- Root workflow triggers for every PR and push to main; manual dispatch is allowed.
- Existing course checks retained; native checks run as an independent job on Ubuntu with pinned Godot 4.5.2.
- Invoke existing `tools/test-godot.ps1` from the correct imported project directory, with explicit engine path. All three native suites run, including the P08 fixture; failed import, engine errors or failed tests fail the job.
- No secrets/live provider calls; token is read-only, checkout does not persist credentials. Retain failure logs.
- Run `pwsh -File tools/test-godot.ps1` against the course copy with the existing local engine; report exact output and limits. Review workflow and run course tooling checks offline where supported.
- Fresh reviewer inspects the exact changed files without repairing them; return blocking findings for correction and re-review. Remote CI stays unverified until an actual GitHub run exists.
