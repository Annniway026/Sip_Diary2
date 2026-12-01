# UI cleanup final validation · 2026-11-30

Parent command: `pwsh -File tools/test-godot.ps1`
Engine: Godot 4.5.2.stable.official.6ce3de25a
Final run exec session14357: exit0.
GODOT NATIVE: 377 checks / 0 failures
GODOT UI: 74 checks / 0 failures (synthetic input; physical devices pending)
PRESSURE REVIEW: 21 checks / 0 failures
Total472 checks, zero failures. Import completed as required by script. No live customer providers called.

Before final correction an initial full pass had377/69/21. Earlier new UI fixture run failed (two assertions and missing conversation dictionary); the test agent fixed admission/seating timing, diary closure and edge release. These are preserved in test handoff. Additional redundant final attempts with -NoProfile and direct script invocation were interrupted; they do not replace successful exact-command result. Terminal output surfaced at session collection; final successful process returned exit0.

Rendered via console Godot directly (without run-godot.ps1/provider environment loading), workspace APPDATA, native OpenGL Intel renderer, viewport960x540/window1920x1080. PNGs under .tools/ui-cleanup-{setup,settings,dialogue,dual-dialogue,ingredients,day7-ingredients,settlement,result}.png. Parent inspected setup, two-dialogue and day7 ingredient screenshots; reviewer inspected remaining relevant captures. Final dual screenshot has two owned exchanges, actual committed player speech and two visible top patience strips. Captures are synthetic offline fixtures; no actual playtest claimed.

Capture-only autoquit runs for result/dialogue/day7 sometimes emitted ObjectDB leaks; day7 emitted one resource still in use at shutdown despite PNG success/exit0. This is a remaining capture shutdown limitation, not evidence of runtime acceptance; full native suite had zero failures. Physical controller/keyboard rollover, human acceptance, live model behavior, exported build and remote CI omitted.

Final frozen hashes: see final-hashes.json. Before task copies and task-only diffs retained. Workspace had extensive preexisting dirty edits; no game.gd or provider changes made for this task. No push/merge/publication/install/credentials. Creator accept/revise/reject not recorded.
