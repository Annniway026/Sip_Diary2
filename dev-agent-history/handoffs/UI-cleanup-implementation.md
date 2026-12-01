# UI cleanup implementation handoff · 2026-11-30

Task: `dev-agent-history/tasks/UI-cleanup.md`, manifest/contracts v1.0.0. Desktop delegated implementation agent `/root/ui_implementation`; resolved model identifier unavailable. Base HEAD `115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce`; broad pre-existing dirty tree preserved. Exact input snapshot `dev-agent-history/runs/ui-cleanup/main.before.gd` SHA256 `2A42A967E4C65BDA9651B308ACF805BE9384353BC72FB644144FB0CBA7D43218`.

Changed source: `godot/scripts/main.gd` only. Final implementation SHA256 `4C3965AA931F76372B4DE9090B8A903220B65A59C7F1CBD2DC4641F7CDD41862` (before parent/review corrections).

- Removed right status sidebar; centered native bar using a rendering transform, preserving authoritative map/collision coordinates.
- Contextual preparation/selected ingredient/stock and required material hints use two compact footer lanes. Control reminders moved above the bar to keep station labels clear.
- Floating exchanges follow guest anchors with separate nonoverlapping P1/P2 horizontal lanes. Guest reply and verified memory retain pagination. The shaded player bubble reads committed `conversation.transcript.playerText`; no private history or invented player speech. Choices retain engine ownership, request revision and pending suppression.
- Diary and POS clear underlying clickable controls; pause retains existing modal clearing.
- Initial setup has P1/P2 controller choices, Settings and Start. Settings exposes existing guest mode, pilot, days, reduced motion and independent audio toggles. Keyboard navigation follows visible rows.
- Daily/week settlement each has one core continue/return button. Header save/pause buttons omitted there; F5 export remains.
- Added offline native capture fixtures `settings`, `dialogue`, `dual-dialogue`. Existing fixtures unchanged.
- Added button label metadata and inspection helpers `setup_rows`, `conversation_for_player`, `dialogue_rect`, `floating_dialogues` for UI checks.

Rule sources: creator UI request and UI cleanup task; INITIAL-GDD sections on simultaneous control/continuous clock, bounded readable dialogue and authoritative responses (202,212,236,321–335); native/pilot configurations and godot/README controls. No gameplay/economy/timing changes; game.gd untouched by this agent.

Verification: source inspection, exact file hashing. Parent/test agent owns `pwsh -File tools/test-godot.ps1`, meaningful regression/refused-action cases and captures; this agent has not run tests or claimed their results. Parent should append actual command evidence and independent fresh-context review. No live customer calls, credentials, installs, publication, hardware or human acceptance.

Creator decision remains pending. Reviewer must not repair this target.

## Offline capture fixture correction

Parent observed dual-dialogue capture with P2 not yet seated. Capture fixture now advances three additional service seconds after the second guest is admitted, then greets P2. Dialogue fixtures perform legal authored choice 1 and wait only the engine-provided matched display time if pending, showing actual committed player/customer speech. Added `day7-ingredients`: explicitly synthetic day-7/high-cash screenshot setup with Mojito at ingredient step, allowing inspection of all five required portions. No gameplay implementation changed. Parent reproduced UI suite: 69 checks / 0 failures before these fixture-only changes; rerun/capture evidence belongs to parent. Updated main SHA256 `56E09B8359998326E495CEAA1556AA3BDC180D0D65DDA8BDA55E66DBFEF72371`.

## Blocking review correction · patience visibility

Independent reviewer and parent observed floating cards obscuring original guest markers/patience. Added `guest_feedback()` and `draw_guest_feedback()` to main.gd. All current queue orders receive a top horizontal strip entry at y80–106 with customer number, seat label, remaining seconds and fraction bar read directly from `game.patience(order)`. The strip renders after floating cards/POS; every dialogue card starts at y110 or lower. Original world indicators remain, and no authoritative timing/state changes were made. Tests agent owns three-guest visibility regression; parent reruns final suite and captures. Updated main SHA256 `F6BEC89CDBD3BA6996A576638C07DCF8210D1D1E02E9A989A358FD20FAFCB394`.

Parent reported pre-correction full native result: command `pwsh -File tools/test-godot.ps1`, exit 0, native 377/UI 69/pressure 21, all zero failures. These precede patience-strip correction and cannot establish final revision validity.
