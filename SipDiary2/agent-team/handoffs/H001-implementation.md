# H001 sender output — native pressure verification

Date: 2026-11-29 America/New_York. Sender: actual Codex desktop parent `/root` in this chat, implementation contract 1.0.0. Host identifies assistant as GPT-6; exact serving model/reasoning/usage is not exposed, so not inferred. No customer-model call was made.

Base HEAD: `115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce`, with pre-existing uncommitted game/evidence changes. This is a working-tree verification, not a clean HEAD result. Inputs are hashed in `../runs/H001-desktop-inputs.json`.

Task: `../tasks/H001-pressure.md`. Rule: INITIAL-GDD.md Section 9, deadline `w >= T` expires before delivery. Native `game.gd` already advances/expirs before resolving player intents. No production defect found and no production code changed in this task.

Patch scope:
- Add `godot/tests/pressure_review.gd`: before/equal/after deadline, valid and rejected deliveries, duplicate ledger/outcome/stock checks, repeated settlement and rent.
- Add focused runner to `tools/test-godot.ps1` and `.github/workflows/godot-tests.yml`.
- Add development team instructions, contracts, manifest, launcher, task and evidence/documentation.

Actual validation: `pwsh -NoProfile -File tools/test-godot.ps1`, exit 0: native 288/0, UI 24/0, pressure 21/0. Full stdout is persisted as `../runs/H001-native-tests.txt`. Launcher prepared-only checks completed for both roles, not counted as model execution. Real CLI reviewer launch is recorded separately if attempted.

Pre-existing edits preserved: LIVE-EVALUATION, godot README/menu/agent/conversation/customer_provider/game/input_router/main/run_tests/ui_smoke and run-godot helper, plus existing untracked design/sites/live-agent/provider-setup artifacts. Do not attribute those changes to this patch or audit the entire dirty diff as our implementation.

Recipient: fresh independent reviewer; inspect focused test, runtime deadline ordering/accounting, launcher/contracts and this evidence. Report acceptance items pass/fail/unverified; never fix reviewed files. Baseline pause/contention tests remain in the full suite. Physical play, human urgency cues, live customer evaluation, remote CI and course-gate approval remain outside this local run. Creator decision pending.
