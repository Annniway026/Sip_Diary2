# P08 independent review

Reviewer contract v1.0.0. Desktop delegation from `/root` to fresh context `/root/independent_reviewer`. The reviewer did not edit the target. Resolved serving model and reasoning identifiers were unavailable. The parent persisted these findings. The creator decision remains pending.

## Initial review

Recommendation: revise and re-review. HEAD `115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce` and all eight initial handoff hashes matched.

- **[Blocking] `godot/scripts/game.gd:326`.** The engine advanced the full tick before checking scheduled replies. At 60 Hz a 5 ms reply scheduled at shift time 119.9833 seconds was due before closing, but departure at 120 discarded it. Personal expiry in that same tick has the same problem. Add due-before and tied regressions. Closing and expiry have precedence on ties.
- **[Blocking] `godot/scripts/game.gd:822`.** The session had a build ID and configuration and prompt hashes. P08 also requires a digest identifying the build.
- **[Should fix] `godot/scripts/customer_provider.gd:69` and `godot/scripts/game.gd:734`.** A dispatched request could have null requested model at its match deadline until the callback arrived. Effective token rates and reasoning settings were absent from the configuration digest. Preserve known values without inferring the serving model.
- **[Note] `godot/tests/ui_smoke.gd:100`.** Startup smoke called the loader directly. CLI flag wiring and matched pause/resume had source evidence, with no targeted runtime checks.

Natural timing, matched parity, normal early buffering and late rejection, guest-only patience exemptions, stale protection, and the tested usage fields passed offline. Timing at a same-frame boundary and build reproducibility failed the P08 acceptance check.

The reviewer separately ran `pwsh -File tools/test-godot.ps1` with Godot `4.5.2.stable.official.6ce3de25a`, exit 0. Import passed. Native 306/0, synthetic scene 27/0, pressure 21/0. Standard completed in 16,887 ticks with 21 payments and $140. Personality Pilot completed in 17,127 ticks with 21 payments and $166. `git diff --check` exited 0 with line-ending notices.

## First re-review

Fresh desktop reviewer: `/root/p08_rereviewer`. Recommendation: revise and re-review. All 15 corrected hashes and the base HEAD matched. No target edits or live calls.

- **[Blocking] `godot/scripts/main.gd:202`, `godot/scripts/main.gd:630`, and `godot/scripts/game.gd:823`.** The correction committed a reply due just before closing at the right simulation time. The same physics update still removed its guest before the next redraw. The queue-based view skipped the reply although the export recorded the display opportunity. Verified as a presentation gap after the domain-order fix.
- **[Should fix] `godot/tests/run_tests.gd:438`.** The deadline tests exercised Scripted only. Extend the key cases to buffered Agent responses and demonstrate in the native scene that just-before replies remain readable and tied replies are suppressed.

Build, configuration and prompt hashes, native CLI options, matched pause/resume, normal early buffering, late rejection, guest-only patience, and telemetry passed offline. Source build identity was reproduced and the existing packaged probe logs showed matching digests across two starts. The reviewer inspected the packaged evidence without rerunning packaging.

Independent `pwsh -File tools/test-godot.ps1` with Godot `4.5.2.stable.official.6ce3de25a` exited 0. Import passed. Native 315/0, synthetic scene 30/0, pressure 21/0. Both full fixture weeks reproduced the first review's results. `git diff --check` exited 0 with line-ending notices. Resolved serving model and reasoning identifiers were unavailable. Remote CI, physical controls, measured comparison, and creator acceptance remain pending.

## Final independent review

Fresh desktop reviewer: `/root/p08_final_reviewer`. All 15 final target hashes and base HEAD `115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce` matched. The reviewer made no target edits and did not use credentials or live models. Resolved serving model and reasoning identifiers were unavailable.

**No blocking findings.** The scene presents a public engine-owned reply that committed before a same-frame departure, using a temporary read-only notice if the guest has already gone at redraw. Exact closing ties and discarded or late provider results have no display marker and produce no notice. Scene regressions cover both Scripted and accepted mock Agent replies plus notice expiry.

| Acceptance | Result |
| --- | --- |
| Deterministic matched schedule, bounded samples, natural default and CLI setup | Pass offline |
| Early buffering, missed display fallback, and late or stale reply rejection | Pass offline |
| Guest-only patience exemption, pause, and authoritative closing or expiry | Pass offline |
| Before-closing reply remains visible and exact closing ties suppress it | Pass in the native synthetic scene for Scripted and mock Agent |
| Build, configuration, prompt, session and provider usage metadata | Pass offline for tested source and synthetic provider data |

The fresh reviewer ran `pwsh -File tools/test-godot.ps1` with Godot `4.5.2.stable.official.6ce3de25a`, exit 0. Import passed. Native 315/0, synthetic scene 36/0, pressure 21/0. Both full fixture weeks reproduced the initial review results. `git diff --check` exited 0 with line-ending notices. The reviewer inspected the final two package probe logs, both reporting the same packed manifest digest, without rerunning packaging.

Recommendation: accept the offline P08 implementation. Creator acceptance, live provider behavior and billing, physical controls, human readability, measured paired comparison, and remote CI remain pending.
