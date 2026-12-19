---
from: qa
to: student
column: production
date: 2026-12-19
---

# Final working tree: independent QA review (uncommitted, on top of `3eaab0f`)

The reviewer had fresh context and changed no repository files by hand. The suite's import and test runs may have refreshed ignored Godot caches. Copies, probes, logs and screenshots are in `C:/Users/anniw/AppData/Local/Temp/claude/s/635181033136/scratchpad/qa-final/`.

## Verdict

**Blocking findings: no.** The three fixes work, the new art is presentation only, the cleanup left no broken references, and the refused actions still hold.

**Do one thing before pushing (S1):** regenerate the team files, or the `Final` CI workflow should fail. One other item should be left out of the commit (S2).

## What I ran

Godot 4.5.2, offline, Windows.

| Run | Result |
|---|---|
| Import of the real tree | exit 0, no errors |
| `run_tests.gd` | 879 checks / 0 failures, exit 0 |
| `ui_smoke.gd` with the comparison fixture | 350 / 0, exit 0 (synthetic input) |
| `pressure_review.gd` | 21 / 0, exit 0 |
| `service_motion_check.gd` | 29 / 0, exit 0 |
| `python -B -m team validate` | `agents=3 origin_notes=1` |
| `git diff --check` | no whitespace errors, only line-ending notices |
| Real-window captures at 960x540, Pilot and Standard, two players, compared with the same scenes from `gold` | viewed, see below |
| Scratch Windows release export | exit 0. The exported game drew the new counters, sink, water and register |

The first export attempt failed because Godot could not find its export templates. I pointed the scratch copy at the templates already in `.tools`, and the second attempt worked. The project itself was not changed.

### Do the new checks catch a reverted fix?

I ran the tutorial, contrast and guess-ordering sections of `ui_smoke.gd` on a copy (38 checks).

| Change made in the copy | Result |
|---|---|
| None | 38 / 0 |
| Wait markers drawn after the POS again | 1 failure: **caught** |
| Practice hint back to "Water for a waiting guest" | 1 failure: **caught** |
| Old badge colours | 2 failures, tags 2.61 and 2.59: **caught** |
| Old header top colour | 2 failures, "back" flag 3.02 for both players: **caught** |
| Practice hint shown in normal service too | 38 / 0: **not caught** (N1) |

## Results by scope

1. **Hashes: pass.** All nine files in the final-touches handoff match. They were unchanged during the suite.
2. **Three fixes: pass.**
   - **POS:** the open panel covers the wait markers in Pilot and Standard. In `gold`, the same Standard scene has markers over a stock count and the "Whiskey + water" button.
   - **Tap water:** practice says "Pour this out at the Sink", matching the tutorial panel. Normal service still says "Water for a waiting guest".
   - **Contrast:** lowest ratios behind the text, measured on the textures the game rendered:

     | Text | P1 | P2 |
     |---|---|---|
     | Player tag | 5.88 | 6.02 |
     | Header text | 9.65 | 9.65 |
     | "back" flag | 4.90 | 4.90 |

     I also viewed a drawn P1 "back" panel and a P2 "Shaker 3/8" panel. Both are easy to read.
3. **Service art: pass.**
   - **Presentation only:** the art code in `lounge.gd`, `service_motion.gd` and `main.gd` reads positions and seat states but writes none. Players' positions, stock, cash, time, payments, items and stations were identical before and after drawing.
   - **Interaction points:** `geometry.gd` has the same content as in `gold`. The `game.gd` changes are all for the practice shift.
   - **Player offset:** players are drawn up to 16 pixels higher near the sink and water (`main.gd:1084`). This is visual only.
   - **Readability:** Bar 5, Bar 6, POS, sink, water, cards and tags are readable with two players in both modes. This improves on `gold`, where P2's card covered P1, Bar 5 and much of Bar 6. See N2 and N3 for small trade-offs.
4. **Cleanup: pass.**
   - **References:** I found no runtime reference to the removed files or functions.
   - **Old art:** the content of every removed image and data file is still in the design archive. Two JSON files differ from git only in line endings.
   - **Gamepad:** with synthetic events, Y changes the recipe, Start pauses and resumes, and Back opens and closes the diary.
   - **CI:** `final.yml` is unchanged and still runs `run_tests.gd`, `ui_smoke.gd` and `pressure_review.gd` through `tools/test-godot.ps1`. `service_motion_check.gd` was not in the removed workflow and is not in CI now.
5. **Refused actions: pass.**
   - Practice POS is refused with `pos_unavailable_in_practice`, and nobody becomes its owner.
   - Serving tap water in practice is refused with `patience_not_low`, with 0 payments.

### Earlier findings

- **N7** (tap-water hint): resolved.
- **C1** (tag and flag contrast): resolved.
- **R1** (unreviewed `lounge.gd` change): resolved. That version was replaced, and this review covers the current one.
- **C2** (suite cannot prove the art looks right): still open, not blocking. The contrast check helps, but the saved captures in `godot/test-output/t22/` are still from December 16. Do not cite 350 / 0 as proof of the new look.

## Findings

### Blocking

None.

### Should fix

- **S1. Regenerate the team files before pushing.** `agent-team/board.html` contains no December 19 entries, and `team/render.py:127` builds its notes from every handoff file. `final.yml` regenerates these files and fails if they differ from the commit. Once all handoffs are saved, including this one, run `python -m team render` and commit the result. I did not run it, as instructed, so the failure is predicted from the code.
- **S2. Leave `.claude/launch.json` out of the commit.** It is untracked and points to a temporary folder on this PC (`.../969050209899/scratchpad/web-fix/...`), so it will not work elsewhere. `.codex/` is also untracked, and the current `team` code does not mention it. Commit it only if you mean to keep it. Avoid a blanket `git add -A`.

### Notes

- **N1. Small test gap.** No test protects the normal-service text "Water for a waiting guest" (`main.gd:1340`). The text is correct now.
- **N2. Cards for Bar 5 and 6 now cover the table area** (`main.gd:1205-1208`). While P2 talks there, P2's card hides a guest near Table 3 who was visible in the same `gold` scene. The guest's wait marker stays visible above the card. This is the trade-off for keeping the right counter clear.
- **N3. P2's leader line is hard to see.** The one-pixel pink line has little contrast with the orange floor and touches the edge of the "Bar 5" tag (`main.gd:1232-1238`). The card's P2 label and the player's position still show who is talking.
- **N4. The contrast test's comment is slightly wrong.** It says panel rows 5 to 13, but the code samples from row 6. Row 5 holds a decorative highlight, where the tag ratio is 2.90 to 3.02. In the screenshots it sits above the letters, so it does not affect reading.
- **N5. Art credits are incomplete.** `ART-CREDITS.md` says the model, dates and prompts for `service_row.png` and `right_counters.png` are not recorded. Only you can supply them.

## Not checked

- Physical keyboard or gamepad, human players, and live customer models
- Web export, and a full playthrough of the Windows export (one captured screen only)
- New captures at 1920x1080
- Remote CI, the Python team tests and `npm test`
- The final commit and its release packages, which do not exist yet
- Agent-controlled players beside the new art, beyond what the automated suites cover
- The tutorial in full. It was reviewed on December 17, and `beginner_tutorial.gd` has the same hash as then.

## Hashes reviewed (SHA256)

- `godot/scripts/main.gd` `a5721cbb01ae0a58bdec35ebe08612bd74ae66791366be8da79be630586f616a`
- `godot/scripts/held_cup_art.gd` `dcbce7c0d5657613606ca10119908e02eee3966e2e597b38bbba729aa1127c29`
- `godot/scripts/lounge.gd` `7cd190df02068da24f0839200dbdef5d4699edfb90d637beb809dd0469a0f023`
- `godot/scripts/service_motion.gd` `708686bf9133286903b8023d2cfc8ee62d385558e40e1eaab3cb72bd17ae9df7`
- `godot/scripts/game.gd` `1f727898bc639673a6c5ffdcc6c5100b1a9b84ae14a24aba9fdc1bf1c6fefeb9`
- `godot/scripts/geometry.gd` `1d95fb6e845e2b8ef2bd7abe95acb1b5c0cc9f253eec173633a851711b6ba439`
- `godot/scripts/beginner_tutorial.gd` `a5276a3236765f65b2aa9323e43ed75c227061a8bbcc9cc7d9d5406100b34e57`
- `godot/scripts/service_hud.gd` `af027d92d258b94f78431bf204618327766891c571c43ba9baede02e611638e0`
- `godot/scripts/harbor_menu.gd` `6b3396f2ba1b99045541fd9e0e967919a6cbd6b14f29a45742aadc261ade6d96`
- `godot/tests/ui_smoke.gd` `4de55652e5ee09f249adfbe9c65e9341e364e0cfb75fad5f2146ec5e796bfb92`
- `godot/assets/service_row.png` `8de1cae1673d2b0de94185b030072e2c10b80828ef835a56e5ea52916c1fd38c`
- `godot/assets/right_counters.png` `1fb606c3ea5374d3ef6c78b727b21346cc8272e90d261adf73e3309eb5267c35`
- `.github/workflows/final.yml` `ff6f6463312842f70dc806ad9d360d71b1ef41a72da61cb3b2ece1f3a7d54749`
- `tools/test-godot.ps1` `66fcb07e2f41f2360660a9ec41a9e02e919763216d9516f5327861e5939ae82b`

## Student decision

December 19, 2026, stated in the development chat and written down by the coordinating agent:

- The small issues QA raised (N2, P2's card over the table area, and N3, the faint leader line) stay as they are for now.
- N5: the student supplied where the two new images came from; it is now in `ART-CREDITS.md`.
- Commit this version locally. Pushing, tagging and release are not decided.
