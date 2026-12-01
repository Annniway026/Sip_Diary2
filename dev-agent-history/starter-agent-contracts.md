# SipDiary 2 — Starter Agent Adaptation Record

**Current status — November 30:** Team v1.0.0 has actual desktop implementation/fresh-review evidence and a recorded H001 creator accept. Personal CI links are recorded in H001; root course CI repair is local/reviewed, remote course run pending. P08 creator acceptance and gate decisions remain separate. No additional role added. [Submission status](../docs/status/SUBMISSION-STATUS.md).

Version 1.0.0, November 29, 2026. Supersedes the November 25 draft contracts.

The actual starter sources have now been located:

- Implementation: `../Midterm/course-submission/midterms/annniway026/AGENTS.md` (project-specific Midterm instructions).
- Independent review: `../Midterm/course-submission/.claude/agents/rules-reviewer.md` (course starter).
- Source role descriptions: `../Midterm/course-submission/agent-config.json` `agent_team` entries. The reusable rule-change skill is a procedure, not a third independent agent.

## Adaptation

The implementation role now targets native Godot/GDScript and its authoritative game state, scoped tests and offline native checks. The reviewer retains fresh-context independent evidence/rule/test/boundary checks. Its CLI mode uses read-only sandbox; the desktop adaptation permits only the documented offline test command writing ignored cache/log files. It cannot edit the reviewed implementation. Cocos paths and Python Garden Door paths are replaced with current native paths.

[Manifest](manifest.json) records configuration version, entrypoint, host/model policy, permissions, context, limits, logging, human override and evaluation. [Implementation contract](implementation.md) and [reviewer contract](reviewer.md) define prompts, task memory, recipients and failures. [Run guide](README.md) documents invocation and its limitations. The executable artifact is `tools/run-development-agent.ps1`; configuration alone is not counted as execution.

## Actual first use

[H001 sender output](handoffs/H001-implementation.md) records the desktop implementation pass and exact native verification. [H001 route](handoffs/H001-pressure-review.md) records the completed independent review and November 30 creator acceptance. Both CLI entrypoints passed prepared-only checks; a real CLI review attempt failed at user-level Codex state initialization with access denied. That failure is retained in `runs/20261129-235207-546-reviewer-fc4fc144/` and is not called a completed review. The completed independent review used a fresh desktop delegated context, with its report persisted separately.

The creator retains accept/revise/reject and final integration. Agent configuration alone implies no merge, publication, human playtest, live trial, remote CI success, recording or course approval. Separately recorded H001 personal-CI links and the November 28 live smoke remain valid historical evidence; course CI/capture/gate status is tracked in the current index. Original reader Section 5.2 extension-format acceptance remains unverified in this run; the local executable artifact and real desktop delegation are inspectable.

## Adding agents

No additional production role is introduced. Before adding a role, document two dated occurrences of the same observed friction, the gap, proposed permissions and creator decision. The independent reviewer is the adapted starter role, not an invented new role.
