# UI typography parent implementation/test handoff

Task: dev-agent-history/tasks/UI-typography.md. Parent owns ui_smoke.gd and godot/README.md only; delegated implementation owns main.gd. Existing dirty snapshots copied under dev-agent-history/runs/ui-type. No engine/gameplay changes by this task.

Parent test deltas: existing label lookup case-insensitive; font path/lowercase glyph and variable width, case/punctuation preservation, measured three-line pagination without dropping unbroken words, explicit line breaks, naturally cased start action, materially reduced card bounds and legal keyed controls enclosed, actual compact current-reply view and pending-choice refusal. Existing stale-click, timing, modal, dual-player and patience regressions retained.

Parent documentation deltas: active SipDiary1 Noto Sans SC and license, measured wrapping, natural case, compact current-dialogue/choice layout and diary access; old bitmap assets remain reference.

Sources: creator's three UI requests; matching SipDiary1 local LastCallApp.ts font loading; INITIAL-GDD202/212/236/321–335; INITIAL-CONFIGURATION current native/pilot. Native testing/captures/review pending until source frozen. Parent will record exact execution separately. No live provider calls, credentials, network, installs or creator acceptance.
