# UI cleanup test handoff · 2026-11-30

Role: implementation/test support via desktop agent team; inherited model identifiers unavailable. Task: dev-agent-history/tasks/UI-cleanup.md. Base HEAD: 115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce. The workspace was already dirty; this agent edits only godot/tests/ui_smoke.gd and this handoff. Original task-input snapshot: dev-agent-history/runs/ui-cleanup/ui_smoke.before.gd (SHA256 164CF7EB80B6490BCD44254ED96C51836A56704C72F1F7603E41F9A047E3C55A).

Added regression checks exercise compact setup/settings using synthetic keys, reversible week-length selection and the core keyboard start; one actionable button on daily and weekly settlements; two independent floating conversations with nonoverlapping viewport-bounded rectangles; independent dialogue paging; actual keyboard choice activation; stale queued-choice refusal; pending reply choice suppression/refusal; diary/POS/pause suppression of underlying choice buttons; and retained engine-authored player/customer exchange lines. Existing scene, timing, input, audio and reply-closing checks are preserved.

Sources: creator UI request; INITIAL-GDD.md continuous simultaneous service (202), patience (212), readable dialogue (236), authoritative replies and boundaries (321–335); INITIAL-CONFIGURATION.md current native/pilot rules; godot/README.md controls. No game rules changed. Test fixtures use authored customers with the existing synthetic comparison delays; no live customer models are invoked.

Validation: parent to run pwsh -File tools/test-godot.ps1 once main.gd is stable. This test agent has not run tests yet. Runtime visual captures, physical hardware, live model behavior and human acceptance are not established by these synthetic checks. Fresh independent reviewer must not repair its target.

## Scoped validation follow-up

The parent first ran the direct headless UI test and reported failures. Investigation found test-fixture problems: jumping directly to second 21 admits the second customer at 21 and seats them at 24; the fixture now advances 0, 18, then 3 seconds before greeting. The preexisting diary-open check also left the diary covering the settlement, so the fixture now closes it before counting settlement actions. A queued stale choice needs a neutral tick before an equal physical choice can make a new input edge; that release is now explicit. These are fixture corrections, with no source/game behavior changed by this test agent.

Executed by ui_tests agent with workspace APPDATA=.tools/user-data:
`& .\.tools\godot\Godot_v4.5.2-stable_win64_console.exe --headless --path godot --log-file ..\.tools\ui-cleanup-test-agent.log --script res://tests/ui_smoke.gd -- --comparison=res://tests/fixtures/p08-comparison.json`

Final exact result: exit 0; `GODOT UI: 69 checks / 0 failures (synthetic input; physical devices pending)`. One intermediate corrected-fixture run had 69 checks / 2 failures before adding the neutral edge release. Parent owns full-suite validation and independent review. No physical-device, live-model or human acceptance claimed.

## Patience visibility regression after independent review

Independent reviewer identified opaque dialogue cards hiding guest patience. Implementation now renders all queued guests through `guest_feedback()` in a top strip separate from dialogue cards. Test fixture admits/seats three actual guests, greets two through authoritative interactions, and checks all three feedback records (including the ungreeted guest) against `game.patience()` fraction and remaining seconds. It checks unique IDs, nonempty identifying labels, viewport bounds and no overlap with any dialogue card, clickable control, or other guest feedback. It repeats at second 100 with the first guest in urgent <=20% patience, ensuring feedback stays current as time advances.

Re-executed the same direct headless scoped command above after implementation changed. Exact result: exit 0; `GODOT UI: 74 checks / 0 failures (synthetic input; physical devices pending)`. Parent full suite/re-review remains separate evidence. The UI agent did not modify this test file; this test agent did not modify the reviewed main.gd target.
