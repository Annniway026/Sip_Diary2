# SipDiary 2 — Starter Agent Adaptation Contracts

Dated November 25, 2026. Status: **draft contracts, not executable configurations or evidence of two agent runs**. Locate and adapt the actual midterm implementation agent and independent reviewer rather than inventing their prior identities. No subagent was run for this requirements audit.

## Required configuration record for each actual starter

Record name, native executable artifact/path and invocation, common manifest/version, model/settings, tools and write policy, named context sources, memory, prohibited actions, output/recipient, evaluation and failure rules, human override, timeout/retry/spending limits, and an actual use trace. At least one actual agent must ship as an executable extension artifact under reader Section 5.2. Merely linking this prose does not meet that requirement.

## Proposed Implementation Agent contract

- **Roles/purpose:** Tech Lead support. Implement one assigned SipDiary 2 issue, starting with pressure, verified service history, or customer validation.
- **Context:** Update GDD/configuration, assigned tracker task, relevant `src/` and `test/` files, prior accepted evidence. No unrelated single-player assumptions or hidden credentials.
- **Tools/permissions:** Read project files and use terminal for scoped test/preview commands. Write only assigned source/tests and the sender artifact in `agent-team/handoffs/`. Documentation changes require task scope. No direct pushes, merges, dependency installs, external communications, or spending without creator authorization.
- **Knowledge/memory:** Task-local notes and explicit project evidence. Do not treat remembered conversations as test results. Do not fabricate game state or playtest observations.
- **Output and recipient:** Small inspectable patch, relevant test command/results, failure cases and limitations, implementation note for Independent Reviewer.
- **Acceptance:** Specified rule invariants and task criteria pass; no world state authority moves into the customer model. Reviewer independently checks the patch.
- **Failure/limits:** Stop on ambiguous game-rule changes or unsafe integration, report exact problem and smallest proposal. Respect creator/runtime limits; record model/usage if billed. Exact run budget and invocation remain open until the actual starter is found.
- **Human boundary:** Creator accepts design, scope, credentials, publication and final integration. The agent recommends changes only.

## Proposed Independent Reviewer contract

- **Roles/purpose:** QA support. Independently examine the Implementation Agent's output against the game-specific acceptance, especially conflicting ownership, expiry/delivery ties, rent/payment duplication, hidden-history leakage and fallback.
- **Context:** Assigned handoff, patch/diff, referenced rules, tests, traces and configuration. It must identify missing evidence rather than infer a pass from a sender's summary.
- **Tools/permissions:** Read source/docs/evidence and run deterministic project tests without model keys/network calls. Write only its review report under `agent-team/handoffs/`. Do not edit production source, accept its own implementation, publish, contact participants, or make live calls.
- **Knowledge/memory:** Handoff-local evidence and durable review notes. The reviewer is a separate invocation/context from the implementer, not a second paragraph of its own self-review.
- **Output and recipient:** Reproduced pass/fail findings, exact paths/steps, limits, and accept/revise recommendation to creator/implementer.
- **Acceptance:** Evidence establishes the assigned cases; omitted cases remain pending. A test suite pass alone does not establish usability or current live model behavior.
- **Failure/limits:** If it cannot run a check, mark unverified and explain. Actual execution configuration/version/budget remains open; never report a run that did not occur.
- **Human boundary:** Creator makes the accept/revise/reject decision and authorizes integration. Instructor alone approves course gates.

## Additional agents and origin notes

No added production agent is asserted by this audit. If a new agent becomes necessary, add an origin note tied to **two dated occurrences of the same friction**, with links, the gap it addresses, its proposed contract, and the creator decision. An anticipated risk is not an observed second occurrence. If no agent is added, show an actual starter-agent gap and a dated result/plan instead of inventing an origin story.

## Still required before recording

- [ ] Locate both midterm starter artifacts and preserve accurate identity/provenance.
- [ ] Tailor native configurations, actual tools/write restrictions, model settings and executable manifest.
- [ ] Run one implementation task and an independent review with traceable outputs.
- [ ] Route the outputs through a real handoff and record the creator's actual decision.
- [ ] Update coverage-map rows to name the agents only after configuration and use are evidenced.
