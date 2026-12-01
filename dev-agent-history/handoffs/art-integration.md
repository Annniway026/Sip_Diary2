# Hand-drawn art integration handoff · 2026-11-30

User authorized replacing in-game assets from current-layout previews. Team manifest 1.0.0.
Base HEAD 115e958a2a8bf5bfdc4e31c5553ce7f2865a1cce; pre-existing dirty work preserved.
Main baseline: dev-agent-history/runs/art-integration/main-before.gd.txt. UI smoke baseline copied but tests unchanged.
Changed: main.gd, new bar_art.gd (+ generated uid), four new handdrawn PNGs/import metadata and provenance, godot/README.md, task/handoff evidence. No game.gd or geometry changes in this task.

Art source screenshots removed static people and transient dialogue/HUD using built-in image_gen, added a transparent 3-character sheet. Runtime slices source regions and fits furniture to existing collision rectangles. Setup decorative bottles and receipt frame use approved art; button rectangles/text and all authoritative outcomes stay runtime-owned. Global rounded UI/linear filtering coordinates the same theme. Source prompts and SHA256 are in handdrawn/provenance.json. Review-target hashes in runs/art-integration/review-target-hashes.json.

Sources: creator replacement request; tasks/art-integration.md; UI-cleanup.md acceptance 1–4; INITIAL-GDD.md §13.

Validation by parent: `pwsh -File tools/test-godot.ps1` exit0 after final code corrections. GODOT NATIVE 377 checks/0 failures; GODOT UI 85/0; PRESSURE REVIEW21/0. Logs .tools/{run_tests.gd,ui_smoke.gd,pressure_review.gd}.txt. First import attempt failed due reversed texture/rect arguments in new helper; fixed before successful full suite. No new rules introduced, existing legal/refused/stale-action tests retained.

Godot4.5.2 OpenGL actual captures at design/art-preview-current-2026-11-30/integrated: setup/settings/service/settlement/dual-dialogue/result/planning/pos/diary; all save code0. Parent visually inspected all nine. Setup/settlement/result capture exits include the same ObjectDB-leak warning seen before integration; suite exits clean. Ghost receipt button fragment corrected and final settlement/result captures show one action. Sprite source margins removed by runtime alpha bounds. Captures use authored guests and Dummy audio, no live model.

Omitted: live models, physical input devices, human acceptance, publication. Human visual acceptance remains creator's decision. No push/merge/publish/install/provider configuration.

Independent fresh-context read-only review completed: no findings. Reviewer inspected final baseline diff, helper/geometry, nine captures and provenance, independently verified target/asset hashes; no repairs. Test results are parent-provided evidence, not independently rerun. Reviewer recommends accept; creator decision remains unrecorded.
