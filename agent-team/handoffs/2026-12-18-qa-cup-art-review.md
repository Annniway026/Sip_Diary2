---
from: qa
to: student
column: production
date: 2026-12-18
---
# Held-cup panel art: independent QA review (corrective-release candidate on top of gold f08266f)

From: QA (fresh context). To: student. Date: 2026-12-18.
Saved by the coordinator from the QA reviewer's report, because the reviewer has no write permission. Content is the reviewer's; nothing was added.

The reviewer did not edit game code, tests or design files. It wrote only scratch files outside the repository. Running the UI suite from the repository may have refreshed ignored Godot caches.

Scope: `held_cup_art.gd` (`inlay`, `frame_inlay`, `glass_inlay`) and the held-cup drawing hunks in `main.gd` (1968-2042), compared with `git diff f08266f`. The tutorial was reviewed separately ([2026-12-17-qa-tutorial-review.md](2026-12-17-qa-tutorial-review.md)).

## Summary verdict
**No blocking findings in the held-cup art.** Every state I rendered still shows its contents, counts, ice, rim marks, overflow, player tag, header and drink name. The panel does not reveal the target drink. The art draws in real Windows and Web release exports.

**One condition on the release commit (R1).** `godot/scripts/lounge.gd` changed in the working tree at 19:02:50 today, during this review. That change is not part of the cup art or the tutorial, and no test result in this note covers it. Leave it out of the release commit, or test and review it first.

Two **should fix** items, neither of which has to hold the release:
- The player tag and the "back" flag have lower contrast than in gold (C1).
- The UI suite passes even when the new art is broken (C2).

## Test results

| Run | By | Result |
|---|---|---|
| UI suite on the repository working tree, started before the `lounge.gd` change | QA | `GODOT UI: 346 checks / 0 failures (synthetic input; physical devices pending)`, exit 0 |
| UI suite on a scratch copy, with 9 cup captures freshly rendered from the new art at 960x540 | QA | 346 / 0, exit 0; no pixel check skipped |
| Same suite, mutant A: frame and glass layers never rasterize | QA | 346 / 0, exit 0: **mutant not caught** |
| Same suite, mutant B: glass layer is an opaque grey slab over the drink | QA | 346 / 0, exit 0: **mutant not caught** |
| Full native suite, 879 / 0 | **Parent session, not rerun by QA** | Reported before this review, so it does not cover the `lounge.gd` change |

Commands (`<godot>` is `Godot_v4.5.2-stable_win64_console.exe`, with APPDATA redirected to scratch):
- UI suite: `<godot> --headless --path godot --script res://tests/ui_smoke.gd -- --comparison=res://tests/fixtures/p08-comparison.json`
- Fresh captures: `<godot> --path <copy> --resolution 960x540 -- --capture=<png> --screen=<cup-...>`
- State screenshots: `<godot> --path <copy> --resolution 1920x1080 --script shots.gd -- --out=<dir>` (QA scratch script)
- Exports: `<godot> --headless --path <copy> --export-release "Windows Desktop" <exe>`, and the same with `"Web"`; both exit 0
- Windows export run: `SipDiary2.exe --resolution 1920x1080 -- --capture=<png> --screen=cup-guess-formed`, exit 0

sha256 of the reviewed files (unchanged at the end of the review):
- `godot/scripts/held_cup_art.gd` `8503df308c2cb59014602071de33cabb47531e0a65089256380400b708437dcf`
- `godot/scripts/main.gd` `84d357418c756d445965c00e00381f7b3fb81e25f4c5c7c1aa05b005a3fc4c31`
- `godot/tests/ui_smoke.gd` `7edf12f1f485d38c286f270167381ee5101c632244df3c064a3326b827572960`
- `godot/tests/held_cup_ui.gd` `8e087a27e536aee3f30f3690aad374740298a9448906cc68e57a688eec63014d`

## Questions answered

1. **Information: pass.**
   - Rendered in real windows for both players: empty, ice only, partly filled, finished, overfilled (8 portions plus 5 garnishes), five and six ingredients, rejected finished, rejected partial, shaker 3/8, and a full shaken shaker. Gold was rendered in the same states for comparison.
   - Also rendered from the new art: P2 filled water, P1 spare glass, Daiquiri, Margarita and Espresso Martini.
   - Nothing is hidden, clipped or contradicted. "Shaker sha…" is cut short, but gold does the same.
   - Target drink: the new code receives only the view's tag, whether the header is empty, the profile and the bottom row. It reads no order data. The existing CP-12 check, that two different targets give an identical view, passes.
2. **Contrast:** header and name are good. The tag and the "back" flag are weaker than in gold (C1).
3. **Robustness: pass, with one note (N1).**
   - The cache key covers everything that changes the picture: plain or normal frame, P1 or P2, profile and bottom row.
   - At most 13 keys are possible: 4 frames, rectangle at 85 and 75, 5 recipe shapes, the shaker and its lid. My run produced 11. Each texture is 288x309 (about 356 KB), so the cache tops out near 4.6 MB.
   - First use took 1.4 to 2.6 ms per texture on this PC (12 measured, 24.7 ms in total), spread across states. After that, each panel draws two cached textures per frame, or three for the shaker.
4. **Export: pass in the tested states.** I used the 4.5.2 templates already in `.tools`; nothing was downloaded.
   - The Windows release export ran and drew the P1 Gin & Tonic panel correctly.
   - The Web release export ran in headless Chrome with software WebGL and drew the P1 shaker and P2 water panels correctly.
   - So `load_svg_from_string` works in both templates.
5. **Tests: the new layers are not really tested (C2).** Expectations were not loosened for the art: `held_cup_ui.gd` is identical to gold, and the `ui_smoke.gd` changes are for the tutorial.

## Findings

### R1. Blocking only if it is included in the release commit (outside the cup art): `lounge.gd` changed during the review
- Evidence: `git status` had no `lounge.gd` entry when the review started. It now shows ` M godot/scripts/lounge.gd`, modified 2026-12-18 19:02:50, sha256 `16d7776794a28884563e29e8e4398e109ee7033af236efb5006b8c3e8b70ffa6`.
- Content: `prop()` gains a `flip_y` option, and the sink and tap artwork is flipped on both axes (`lounge.gd:42-48`, `:69-73`).
- Why it matters: all of QA's runs used the earlier version, and the parent's 879 / 0 was reported before the change. Committing the whole tree would ship code that this evidence does not cover.
- Expected: commit only the reviewed files, or rerun the suite and review this change first. QA did not judge whether the flip itself is correct.

### C1. Should fix: the player tag and "back" flag have lower contrast than in gold
- Location: `main.gd:2013` (tag), `main.gd:2018` (flag), gradients in `held_cup_art.gd` `frame_inlay`.
- Measured WCAG ratios, text colour against the rasterized background, panel rows 5 to 13:

| Text | Gold | New art |
|---|---|---|
| P1 tag | 6.67 | 2.49 (top) to 4.68 (bottom) |
| P2 tag | 4.46 | 2.46 to 4.75 |
| "back" flag | 4.46 | 2.93 to 4.41 |
| Header ("Shaker 3/8", "Water") | 8.80 | 5.78 to 8.70 |
| Drink name | 11.27 | 7.08 |

- Cause: cream text now sits on a badge that is light at the top, and the flag sits on the lighter top of the header gradient. Most of each glyph is below 4.5.
- Why it does not block: both were readable in the 1920x1080 screenshots. The panel's side and badge colour also identify the player. A rejected glass also has its coral outline, and the bottom bar says "Handed back".
- Suggestion: darken the top colour of the badge and header gradients.

### C2. Should fix (test gap): the UI suite passes with the new art broken
- Evidence: mutants A and B above both pass 346 / 0. No test mentions `inlay`. The shaker lid is covered only through its recorded "cap" mark (`held_cup_ui.gd` `check_rim_marks`).
- Cause: the suite runs headless and checks recorded drawing marks. Its pixel checks read saved screenshots in `godot/test-output/t22/`, which is ignored by git. Those files date from December 16, 23:05, before the new art (December 17, 15:01), so in the repository they test the **old** panel. If they are missing, the checks print "SKIPPED" and the suite still passes.
- Current state of the art: with fresh captures the same pixel checks pass, so this is a gap in evidence, not a failure of the art.
- Suggestion: regenerate the captures before quoting the pixel checks, and add a check that the frame and glass layers were drawn. Do not cite "UI 346 / 0" as proof that the art looks right.

### Notes
- **N1. If an SVG fails to load, the panel loses labels but keeps its contents.** `inlay` returns early (`held_cup_art.gd:142`). With failure forced, the drink, legend, coral outline and name stay visible. The P1 tag and the cream header text become cream on cream and effectively disappear, and the shaker lid is missing. The failure is not cached, so it would retry on every redraw. I saw no such failure in the editor build or in either export.
- **N2. Deviations from HELD-CUP-PANEL-SPEC introduced by this change (gold did not have them):**
  - CP-19 asks for the base colour on at least 60% of each band. In a six-ingredient glass, sampled mid-band, the exact colour covers 32 to 44% of the row, and 5% in the top band, where the rim highlight crosses it. Gold measured 95 to 100%. The bands and their legend chips stay distinguishable in the screenshots.
  - CP-04a asks for a `#f5e5c1` well, a warm name footer with teal text, and a mint or peach player mark. The new art uses a green gradient well, a teal footer with cream text, and cream text on a coloured badge.
  - The well-distance check in `held_cup_ui.gd:439` still compares colours with `#f5e5c1`, which is no longer the well colour.
  - The spec's "deferred" items (CP-04a, CP-19, CP-20, V2, V3) were approved later in section 7.7. I found no design record for this newer look, so the spec needs a short revision note or a recorded student decision.
- **N3. The glass outline stands out less from the new well.** Normal outline: 1.44 to 2.54 (gold 3.13). Rejected coral outline: 2.11 to 3.73 (gold 4.59). Both remain visible in the screenshots, because the inside of the glass is lighter.

## Not verified
- The full native suite, which is the parent's result.
- The `lounge.gd` change, and any combined build that contains it.
- The final release commit and its packages. The exports tested here were scratch builds of the reviewed tree.
- The browser build on a real GPU, in Firefox or Safari, or on a phone; first-use cost in the browser or on a slower PC.
- New-art screenshots of an exact Negroni, Old Fashioned, Mojito, Sparkling Water or Whiskey Highball. My staging left them short of "exact", so the rocks and highball shapes were rasterized without error but not viewed in a panel.
- Standard mode's finished drink with the leaf garnish, viewed in the new art.
- Some gold and 960x540 screenshots: two capture runs stalled partway and QA stopped them. All gold states listed under question 1 were captured.
- Physical keyboard or gamepad, remote CI, live models, and whether real players find the panel readable.

## Student decision

Accept, revise or reject:

Reason:

Recorded as:
