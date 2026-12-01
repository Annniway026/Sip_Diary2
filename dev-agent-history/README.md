# SipDiary 2 development pair

**Current status — November 30:** Team v1.0.0 has actual desktop implementation/fresh-review evidence and a recorded H001 creator accept. Personal CI links are recorded in H001; root course CI repair is local/reviewed, remote course run pending. P08 creator acceptance and gate decisions remain separate. No additional role added. [Submission status](../docs/status/SUBMISSION-STATUS.md).

Team version 1.0.0: Implementation Agent (Tech Lead support) -> fresh Independent Reviewer (QA support) -> creator decision. See [manifest](manifest.json), [implementation](implementation.md), [reviewer](reviewer.md) and [H001](handoffs/H001-pressure-review.md). Runtime customers and teammate policies are separate systems.

## Run from repository root

Requires PowerShell 7 and an installed/authenticated Codex CLI. The current machine exposes `codex exec` version 0.171.0-alpha.13.2. Each launch is ephemeral/fresh and inherits the configured development model; no customer credentials are loaded.

```powershell
# Validate and capture inputs without making a model call:
pwsh -File tools/run-development-agent.ps1 -Role implementation -TaskFile dev-agent-history/tasks/H001-pressure.md -PrepareOnly
# Execute implementation; review its output before handing it off:
pwsh -File tools/run-development-agent.ps1 -Role implementation -TaskFile dev-agent-history/tasks/H001-pressure.md
# Review the sender artifact in a separate fresh invocation:
pwsh -File tools/run-development-agent.ps1 -Role reviewer -TaskFile dev-agent-history/handoffs/H001-implementation.md
# Reproduce native checks through the parent environment:
pwsh -File tools/test-godot.ps1
```

Each launcher run writes input hashes, prompt, completion/timeout status, CLI events/stderr and final answer under `runs/<timestamp-role-id>/`. Prepared-only runs do not establish model execution. A successful exit means the invocation completed, not that the creator accepted it. Review logs before sharing. Desktop delegation is also supported: parent records its implementation trace, gives a fresh reviewer only the handoff/role/task, and persists the returned review with actual identity and command evidence.

Workspace sandbox enforces the project boundary, not a per-file allowlist. Reviewer CLI is read-only and cannot run cache-writing imports/tests; parent runs those and attributes the result, or a desktop reviewer uses the narrowly documented offline-test exception. No model-level token or monetary cap is enforced: host billing/settings apply. Timeout kills the launched process tree after 600 seconds by default, at most 1800; no automatic retry. Human cancellation/scope changes take precedence.

## Submission checks

- Keep original starter provenance, game-specific tools/context/prompts/model/settings, failure/override policy and versions in the manifest/contracts.
- Preserve actual sender patch/hash, recipient invocation/report and command results. Record missing checks explicitly.
- Creator records date, accept/revise/reject and reason after reviewing the result; never prefill acceptance.
- Link the exact remote CI run/recording when actually produced. Local results do not establish either.
- Current project notes summarize reader Section 5.2, but its original text has not been rechecked in this run. The executable entrypoint is supplied; instructor acceptance of its extension format remains unverified.
