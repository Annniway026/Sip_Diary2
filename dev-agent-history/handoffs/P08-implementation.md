# P08 implementation handoff

Task: [P08 native comparison timing and usage telemetry](../tasks/P08-comparison.md). Development-team manifest and implementation contract v1.0.0. Invocation: desktop delegation to `/root/implementation` from `/root`. The resolved development model and reasoning identifiers were unavailable. HEAD at assignment: `115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce`. The worktree was already dirty, including the game, provider, scene and test files below. Scoped changes were made on that worktree.

Rules: [Initial Project Plan](../../docs/history/INITIAL-PROJECT-PLAN.md) P08, [GDD](../../docs/gdd/INITIAL-GDD.md) §9.6 and §§15–16, and [Initial Configuration](../../docs/gdd/INITIAL-CONFIGURATION.md) §§8–10.

- The standard Setup starts in natural timing. The optional `--comparison=<path>` startup flag loads and validates fixed seeds and an operator-supplied 1–3000 ms schedule. Select Scripted or Agent through the existing Setup row. Both conditions draw the sample from the same day, arrival slot, reply kind and turn. The documentation example uses synthetic inputs.
- The domain owns the pending interval, the display threshold in active shift time, the guest-specific patience exemption, stale-state rejection and authored fallback. The adapter retains its wall-time cap. An observable result after a missed opportunity supplies telemetry only. The scene suppresses condition-specific in-service provider status during matched runs and uses the same pending UI.
- Native export schema 21 retains the existing session fields and includes comparison inputs, an identified build, configuration/template hashes, exact request prompt digests, pending/display/exempt times, and known model/usage data. Unknown cost and latency stay unknown. Token-derived costs are estimates. For aggregating usage, join by request ID and count it once across terminal, late and pending-export records.
- Requested review covers pilot/standard paths and P07 compatibility, precedence at closing or stale state, delay and patience parity, validation/caps, and accounting of observed versus unknown usage. Tests simulate equal deadlines, early buffering, declined duplicate choices, absence of provider, fallback, late/rejected replies and the real scene's comparison-file startup path.

## Scoped snapshot

| File | Before SHA-256 | Review-target SHA-256 |
| --- | --- | --- |
| godot/scripts/comparison.gd | new | 2c38b7d4572a59b3dc9e3df5fe52abba1633e71c7c78278b0f00cb167899409e |
| godot/scripts/comparison.gd.uid | new | 1b4388cb980b243195510f195c636ffec4377305622627e7d16ba8907c044ad4 |
| godot/scripts/game.gd | b9e076bf7da8dafa84ddb8065a4eba1c9c0319f193d0b6c263fb6499b6978c47 | c83f2018d834559b45adfba748314e2b546dbb954a6f79f7759c0eb995349350 |
| godot/scripts/main.gd | 62228dcc6efcec4ffa69978b53b4382a4a014138e2bc6bfd32b9e4d53152beff | b67afdfc2d86428260e665c8b3e53916009b68b852ab08c9c45cc33e0e4bdb52 |
| godot/scripts/customer_provider.gd | 54ccd9abe1752932e9bf466990dd95f9836253485a644a4c3be276890f050518 | d9d5b5fc091904381cbfa7eafa170f31c74cdc7d7214a2f2cd5cc539f2abd3c7 |
| godot/tests/run_tests.gd | 2118700453f50301c0b77cc0ccd18f855236a699ff7fdf3e9038f0fbc6814f8c | eaf7c7c7c59430ed6fd9f35b6fb66a6c37f526c18fca2af5b7a938cf36106a25 |
| godot/tests/ui_smoke.gd | pre-existing dirty file | 26313bd841c52ea9089155ea489affee8ba46a0976778e3855bb4b4d2c9cd3a1 |
| godot/README.md | 0ff2ffa64a0f70791f223834154ffd434f117d939fb9e886f14b241c30180edd | 079430f3f6972afe87c805ac8ebc6928ff81bf7d593fd0195a86080b2977dab7 |

## Verification

`pwsh -File tools/test-godot.ps1` exited 0 with Godot 4.5.2. Headless import passed. Native checks: 306 passed / 0 failures. Synthetic scene checks: 27 passed / 0 failures. Pressure review: 21 passed / 0 failures. The runner's ignored outputs are `.tools/import-output.txt`, `.tools/run_tests.gd.txt`, `.tools/ui_smoke.gd.txt` and `.tools/pressure_review.gd.txt`. Scoped `git diff --check` exited 0 with worktree line-ending notices.

No live customer requests, provider credential reads, remote CI, physical input checks, human evaluation, measured matched comparison, or creator acceptance were performed. This handoff is implementation evidence. Independent review and creator decision are pending.

## Corrected snapshot for independent re-review

The first snapshot and run above remain the record of the initial implementation. Independent review reported two blockers in that snapshot. The parent routed them to the same implementation role for correction and supplied the comparison-file launcher option.

- Timing now visits a scheduled reply inside a physics frame before later frame events. At an exact tie, shift closing or personal expiry still takes precedence. Regressions exercise before-close display and the closing tie through regular interactions, and check the sequence of reply versus another guest's equal or later expiry when those events are in the same frame.
- The export now includes `buildHash` and `buildHashBasis`. Both source and packed runs hash a sorted file-content manifest including the engine revision. Source builds use the native project, scenes, scripts, data and assets. Packed builds use the corresponding compiled files and imported/exported resources. Unreadable inputs leave the fingerprint and basis unknown. Configuration and prompt hashes remain separate.
- Agent sessions freeze the allowlisted model, normalized rates and reasoning effort used by the native provider and include them in the run configuration. The configured requested model is known in pending telemetry before a provider callback. The resolved model stays unknown until reported. No credential, endpoint or raw environment snapshot is exported.
- The existing scene smoke receives the actual `--comparison` argument from the native test runner and CI runner. Also covered are invalid file refusal and a matched reply held through pause and released at the active-time deadline on resume. The parent separately checked the Windows launcher with a stub engine and no-op environment loader. The existing arguments were preserved and a comparison path with spaces was forwarded as one argument.

| File | Corrected target SHA-256 |
| --- | --- |
| dev-agent-history/tasks/P08-comparison.md | adf699aa914c2dc4b657ccce439d21c8d3ddfdb9f4ce6e76253acaefdb2b0d05 |
| godot/scripts/build_identity.gd | 63a45c8b3f719e138f39c0b678baaeea53de6dadc5b87b3d0ef5b38b99e3da96 |
| godot/scripts/build_identity.gd.uid | 1e7bdaefdd9e241256f252cada9d8e9976c3c5390fb0659f85936c73984ee770 |
| godot/scripts/comparison.gd | 2c38b7d4572a59b3dc9e3df5fe52abba1633e71c7c78278b0f00cb167899409e |
| godot/scripts/comparison.gd.uid | 1b4388cb980b243195510f195c636ffec4377305622627e7d16ba8907c044ad4 |
| godot/scripts/game.gd | 16afa6871c28ba4f1e4a6189e5b116b246dd66f3b19373f4f0a3d79806527d6c |
| godot/scripts/main.gd | 8a13d0de8dcf50303d7f7d139f1e949d4722d41e40b8fbdca277ed5e9c3ae572 |
| godot/scripts/customer_provider.gd | f74ac11e552bd7edf970c34e250ee441411c48bf3f912b37bf61d2750ec42969 |
| godot/tests/fixtures/p08-comparison.json | f8654c1927392b3bdfe328c96235911f4e9e418baea2be7ef66c08c9a9fbef4c |
| godot/tests/run_tests.gd | fcfb88600a5b8f4b61e9e961a5163456cbdbc64bf2049b3ca12ac95c99d19e06 |
| godot/tests/ui_smoke.gd | 04c698dfe89481a7dc5a5e4d0aab305a7dcadfd500a88af5f4d7ec573b8e8bc7 |
| godot/README.md | deffbb44eccaaf1f100d77405cfb2ab145353b0ab57d33a1a3359960bcdd64c8 |
| tools/test-godot.ps1 | 66fcb07e2f41f2360660a9ec41a9e02e919763216d9516f5327861e5939ae82b |
| tools/run-godot.ps1 | 1cf65e0ba0c6811449b58a7c4847b53c72752faddab621c8836c3c9b2b6e6aee |
| .github/workflows/godot-tests.yml | 3cf30971eeff837cc7e61b6ccc07378b42271f90c52552bbd19b5b343e342d50 |

### Corrected verification

`pwsh -File tools/test-godot.ps1` exited 0 under Godot 4.5.2. Headless import passed. Native domain checks: 315 passed / 0 failures. Synthetic scene checks with the comparison CLI fixture: 30 passed / 0 failures. Pressure review: 21 passed / 0 failures. Scoped `git diff --check` exited 0 with line-ending notices.

A headless local `--export-pack 'Windows Desktop'` build was started twice via `--main-pack` with a temporary read-only export probe. Each run returned basis `native-packed-manifest-v1` and the same digest `7ae84bc171835b46871e9aabd9815c48d70e06899ec70470081bf7e852a352c9`. Local outputs are in ignored `.tools/p08-pack-export.log`, `.tools/p08-pack-check-first.log`, and `.tools/p08-pack-check-second.log`.

The checks used offline fixtures and native tooling. Live model, formal paired comparison, physical controls, remote CI, and creator acceptance remain unverified.

## Player-facing redraw correction

The independent re-review found that a legally committed reply could disappear with the guest before the scene's next redraw. The scene now watches the existing committed matched reply records and captures the already player-facing dialogue from the engine order. When the guest has left before the next drawable frame, the scene shows that line in a temporary read-only notice. It adds no actions and never changes guest status, clock, patience, stock, or receipts. Closing still cancels exact ties before they commit. The game engine and provider source hashes from the preceding snapshot are unchanged.

The real scene's headless smoke traverses Setup and the closing frame for both Scripted and mock Agent. It asserts that a prior commitment survives the redraw into settlement, that the known generated text survives when a mock reply was accepted, that the notice expires, and that exact ties show no notice.

The following files supersede their hashes in the preceding snapshot. The other target hashes are unchanged.

| File | Final target SHA-256 |
| --- | --- |
| godot/scripts/main.gd | 10cd1a26d6bbc35e144e0ffbf2fd53c57ce55bf2581880a68d2b22197119906b |
| godot/tests/ui_smoke.gd | 53e263a11946df71e0615f23e1603124fc2942888f9f6f3d2fc24da9357e03b1 |
| godot/README.md | d9a4bc4c4252ea9953bbc298ec01826f3d2dba45513b03c8dfaee5c428232ad2 |

`pwsh -File tools/test-godot.ps1` exited 0 under Godot 4.5.2. Headless import passed. Native domain checks: 315 passed / 0 failures. Synthetic scene checks: 36 passed / 0 failures. Pressure review: 21 passed / 0 failures. A newly exported local PCK reported the same packed build fingerprint in two headless launches, `ff286368168e3d66b94e155ad65a6ebbab5a93660193be7e9cc24d3644ebd517`. No live calls, physical hardware validation, remote CI execution, or formal paired player sessions were performed.
