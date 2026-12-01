# UI typography final validation · 2026-11-30

Parent executed `pwsh -File tools/test-godot.ps1`, exec session14579. Godot4.5.2.stable.official.6ce3de25a. Completed exit0:
GODOT NATIVE: 377 checks / 0 failures
GODOT UI: 85 checks / 0 failures (synthetic input; physical devices pending)
PRESSURE REVIEW: 21 checks / 0 failures
483 total. No SCRIPT ERROR in successful native run. Earlier scoped UI84/0; final85 adds actual regular-weight regression. No live customer providers used.

Final source/tests/docs hashes in final-hashes.json and task-only diffs compared to copied dirty baselines under this directory. Changed product files main.gd/ui_smoke.gd/godot README only; authoritative game/provider unchanged. Implementation agent typography_implementation; parent tests/docs; fresh typography_review edited nothing. Resolved model unavailable, creator acceptance pending.

Reference evidence: SipDiary1 ../Midterm/cocos-last-call-week/assets/scripts/LastCallApp.ts loads Noto Sans SC for both font slots. Same bundled font/license reused. Font sfnt metadata variable wght100–900/default100; native supported axes2003265652. Numeric tag0x77676874 applied weight400. Parent native measurement at size20 Hello World: widths104/110/119 for weights100/400/900; string axis key was ignored and corrected before final validation. Temp probe removed.

Rendered with direct console engine, workspace APPDATA, OpenGL Intel, viewport960x540/window1920x1080. Final .tools/ui-type-{setup,settings,planning,tutorial,dual-dialogue,long-dialogue,settlement,day7-ingredients,pos,diary,standard-dialogue}.png. Parent and independent reviewer inspected all11 static captures; smaller dialogue300x132 vs340x206 (43.46% area reduction), mixed case readable at normal weight; long dialogue paged, card/choice geometry retained. Some capture-only autoquit runs emit ObjectDB warning. Initial Standard capture error due capture-only pilot conversation access fixed; final refreshed Standard capture successful.

Offline synthetic captures/tests do not establish physical controllers, keyboard rollover, live customer-model behavior, human playtest acceptance, export pack or remote CI. No credentials/install/network/publish/push/merge.
