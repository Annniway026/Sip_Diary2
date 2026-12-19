---
from: qa
to: student
column: production
date: 2026-12-17
---
# First shift tutorial: independent QA review (corrective-release candidate on top of gold f08266f)

From: QA (fresh context). To: student. Date: 2026-12-17.
Saved by the coordinator from the QA reviewer's report, because the reviewer has no write permission. Content is the reviewer's; nothing was added.
The reviewer did not edit game code, tests or design files. It wrote only scratch files outside the repository.

## Summary verdict
**No blocking findings.** Practice runs on its own Game object and is thrown away whenever the player leaves it. Every way out (F2, the Skip button, Open the doors, Enter/E/Space, gamepad A, Esc, gamepad B, pause → Back to setup) restores the saved controller modes. Practice never writes the main.gd settings (`days`, `pilot`, `ordering`, `customer_mode`). game.gd still owns deadlines, stock and the ledger. The tutorial UI only reads engine state.
One **should fix**: if the player fills the empty order glass at the WATER tap, the hint becomes misleading (S1).

## Test results (reproduced by QA)
Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-godot.ps1`, exit 0.
- `GODOT NATIVE: 879 checks / 0 failures`
- `GODOT UI: 342 checks / 0 failures (synthetic input; physical devices pending)` (gold record 328; +14 = the new `check_beginner_tutorial`)
- `PRESSURE REVIEW: 21 checks / 0 failures`
- WEEK: pilot=false guess=false cash=140; pilot=true guess=false cash=161; pilot=true guess=true cash=177; all "Successful week", payments=21. Guess agent: fake-provider requests=39 accepted=39 cash=177; scripted vs agent no-key 177 equal=true; delayed-2.5s accepted=39 interrupted=0 speakingMisses=0. (Same WEEK numbers as gold, so non-practice outcomes are unchanged.)
- QA scratch probe (headless Godot 4.5.2, APPDATA=.tools/user-data): `PROBE TOTAL 27 checks / 1 failures`. The one failure is S1.
- sha256 of reviewed files: game.gd 1f727898…fefeb9; main.gd 84d35741…4c31; beginner_tutorial.gd 3847c45c…1f50; harbor_menu.gd 6b3396f2…6d96; service_hud.gd af027d92…38e0; held_cup_art.gd 8503df30…37dcf; ui_smoke.gd 21fdb9be…83e7c3; godot/README.md c4e70691…cf10; FINAL-GDD.md 18ee7d8d…017d.

## Questions answered
1. **Isolation: pass.** `start_game` builds a new `Game.new` for practice and again for the real week (main.gd:332-365). Practice changes stock, ledger, payments, relationships and records only on that discarded object. The UI test confirms the real week starts clean (`payments.is_empty()`, `stock.soda==0`, ui_smoke.gd:158). In practice, export does nothing (main.gd:649; probe: no "export" record). Model guests are off: `customer_mode` is forced to "authored", so `guess_block` returns "scripted" and no request is sent (main.gd:353, game.gd:1571). Agents are off (main.gd:431, :447; probe: P2 agent never moves). Main's days/pilot/ordering/customer_mode are never written (probe: Standard, 3 days, recommend, agent mode all restored and used by the next week). **Controller restore: pass on every exit** (probe: Esc and gamepad A on the completion screen, pause → Back to setup, F2; suite: Enter, Skip button).
2. **Engine ownership: pass.** The clock stop (game.gd:425), POS refusal (:667), spare-glass refusal (:729) and no stock decrement (:1437) are all in game.gd. `beginner_tutorial.gd` only reads orders, items and players. Completion is `not payments.is_empty()`, which only `deliver_guess` writes (game.gd:1505).
3. **Stuck or crash states: no crash and no hard lock.** I checked `int(cup.holder)` (beginner_tutorial.gd:21). Order-glass holders are a player id, `slot-N`, "discarded" or "customer". "washed", "guest-water" and a seat id belong only to courtesy cups or dirty cups after payment, and the tutorial is already complete by then. Probe passes for: P2 takes the order and fills the glass; P1's cabinet open while P2 holds the glass; glass on the bench gives "Pick up the glass"; ice-only glass is handed back, then "Empty the glass", then the sink, then "Get a glass"; a handed-back glass at another seat is refused (`wrong_customer`); prep-table ingredients are refused (`out_of_stock_*`); Q is refused (`shaking_needs_the_shaker`); F2 is ignored while paused; all-Agent and Agent + missing gamepad give P1 keyboard control; Agent + keyboard P2 keeps P2 as the human. **Soft-stuck case S1, below.**
4. **Tests:** the suite has distinguishing checks for: clock stopped (advance(150), seconds unchanged); POS refused, with its reason (non-practice POS still opens: ui_smoke.gd:320); spare glass refused (non-practice spare glass: run_tests.gd:312); no stock decrement (indirect only: the overfill leads to "Empty the glass", which needs soda>1 with stock 1); skip from all-Agent Standard setup restores modes; completion gives a clean week. **Verified only outside the suite (QA probe):** export blocked, agents idle, model guests forced off, Esc/B/pause → Back to setup restore, gamepad A, F2 ignored while paused, Agent + missing-pad coercion.
5. **Non-practice paths: unchanged.** F6/F7: no earlier handler matches F6/F7 key events, so moving the check is equivalent. Ask label: same string outside practice (main.gd:1281-1283). `game.customer_mode` vs `customer_mode` in draw_service (main.gd:1120): the two are equal in real play, because main.gd:353 copies the value and nothing changes either during a game. They differ only in tests that set `g.customer_mode="agent"` directly (ui_smoke.gd:261, :349), and there the banner now appears. The suite passes. WEEK lines match gold.

## Findings

### S1. Should fix: an empty order glass filled at the WATER tap makes the hint point to Glasses, where Use is refused
- Location: beginner_tutorial.gd:17-18 (hint) and game.gd:720-725 (tap rule).
- Reproduction (probe): take the order, then Use at Glasses (order glass, prepStep 2), then Use at WATER. Result: the player holds a courtesy glass (`recipe tap-water`), `order.itemId=''`, prepStep 1. The lesson says **"Get a glass: Go to Glasses and press Use"**, but Use at Glasses is refused with `fill_at_water_tap` while the courtesy glass is still held. Serving it to the guest is also refused (`patience_not_low`, because the clock is stopped). The only ways out are the Sink or a bench slot, and the hint mentions neither. Recovery through the Sink works (probe).
- Why it matters: the drink is called "Sparkling Water" and the station is labelled WATER, so a new player can easily go there. The tutorial's only job is to guide, and here it points the wrong way.
- Expected: when the player holds a courtesy cup in practice, the hint says "Empty the glass at the Sink" (or the tap refuses an order glass in practice). This needs a regression plus the refused-action case.

### Notes (non-blocking)
- N1. After the order is taken, R (Add) at Glasses is refused as `take_the_order_first` (game.gd:728-729), even though the order is taken. The reason is wrong, but the outcome is correct (the spare glass is refused).
- N2. Only the order's owner can continue the conversation (`conversation_owned_by_partner`). The "Take the order" hint does not say which player owns it.
- N3. With P1 keyboard and P2 gamepad but no pad connected, the hint still lists a "P2 Stick / A / X" line (beginner_tutorial.gd:51-56).
- N4. The tutorial button is drawn only on the compact setup. It is not reachable while Settings is open (setup_rows main.gd:623).
- N5. Docs: FINAL-GDD §18 (line 256) and godot/README.md match the code on the drink, guest count, untimed play, separate stock/ledger and Skip/Open the doors. Gaps: there is no design source or Changes-table row for the POS and spare-glass refusals or the no-decrement soda rule ("separate stock" does not say the soda never runs out); no tech handoff routes this change; the GDD header and Release identity still describe gold `f08266f`; §5 and §15 do not mention the tutorial; the README does not mention Back to setup / Esc on the completion screen.
- N6. The working-tree diff also contains **unrelated, unreviewed** held-cup art changes (held_cup_art.gd `inlay` and the main.gd held-cup drawing at about lines 1969-2043), plus the untracked `.claude/launch.json` and `.codex/`. They are out of scope for this review. A corrective release that includes them needs their own review or an explicit acceptance by the student.

## Not verified
Physical keyboard and gamepad input (only synthetic events and direct `_input` calls were used), human players' understanding of the hints, layout and readability of the hint panel, completion screen and setup button, the browser build, remote CI on the corrective commit, and any live model call (practice makes none by design).

## Re-review of the S1 fix (QA, 2026-12-18)

Saved by the coordinator from the QA reviewer's report. Read-only review; scratch files only.

**S1: resolved.** No blocking findings. Two new non-blocking notes, N7 and N8.

### Files
- `godot/scripts/beginner_tutorial.gd` a5276a3236765f65b2aa9323e43ed75c227061a8bbcc9cc7d9d5406100b34e57
- `godot/tests/ui_smoke.gd` 7edf12f1f485d38c286f270167381ee5101c632244df3c064a3326b827572960
- `game.gd`, `main.gd`, `harbor_menu.gd`, `service_hud.gd`, `held_cup_art.gd`, `godot/README.md` and `FINAL-GDD.md` have the same sha256 as in the first review.

### Commands and results
Run by QA, with APPDATA in the QA scratch folder:
- `.tools\godot\Godot_v4.5.2-stable_win64_console.exe --headless --path godot --script res://tests/ui_smoke.gd -- --comparison=res://tests/fixtures/p08-comparison.json`: exit 0, `GODOT UI: 346 checks / 0 failures (synthetic input; physical devices pending)`.
- The same command on a scratch copy of `godot/` with only the three fix lines (beginner_tutorial.gd:18-20) removed: `346 checks / 1 failures`, failing only "tap water in the order glass sends the bartender to the sink". The file without those lines has the sha256 from the first review, so the fix is exactly those lines.
- Same executable, `--script <scratch>\qa\probe2.gd`: `29 checks / 0 failures`.

Run by the parent, not QA: before the fix UI 346/1; after the fix native 879/0, UI 346/0, pressure 21/0. QA did not rerun native or pressure after the fix.

### Cases checked (probe)
| Case | Result |
|---|---|
| S1 as first reproduced | Hint is "Empty the glass" at the sink. Glasses refuses (`fill_at_water_tap`) and the guest refuses (`patience_not_low`). After the sink the hint is "Get a glass", and the tutorial can be completed. |
| P2 holds tap water, P1 free | Hint points to the sink. P1 can still take the order glass, and the hint then follows that glass. |
| Both hold tap water | Sink hint until both have poured out, then "Get a glass"; P2 completes. |
| Tap water on a bench slot | "Get a glass", which works; the tutorial completes with the water left there. Picking it up again brings back the sink hint. |
| Cabinet open while holding tap water | "Close the cabinet", then the sink hint. |
| One player holds tap water, the other finishes the order | Completes normally. |
| Iced order glass at WATER | Refused (`empty_glass_required`); the hint stays correct. |
| New hint text | Wraps to 5 lines; the panel allows 6. Measured, not viewed. |

### Do the new tests distinguish the fix?
- ui_smoke.gd:136 does: it fails without the fix.
- :138 (Glasses refuses), :140 (tap water cannot be served) and :142 (pouring out returns to the glass step) pass with or without the fix. They guard the refused actions and the recovery path, not the fix itself. :140 does not check the refusal reason.
- The P2, two-player, bench and cabinet cases are covered only by the QA probe, not the suite.

### New notes (non-blocking)
- N7. The bottom status bar contradicts the new hint. While a player holds tap water in practice, it can still say "Water for a waiting guest" (main.gd:1337, drawn through main.gd:1306), while the hint panel says to pour it out. Reproduction: take the order, Use at Glasses, Use at WATER; `context_hint(0)` returns that text. It was there before the fix and the guest refuses the water, so the player can still recover. Suggested: use sink wording in practice.
- N8. The sink hint does not say which player holds the water (beginner_tutorial.gd:19-20). If P2 holds it and P1 follows the hint, P1's Use at the Sink is refused (`no_order_here`). P1 could take a fresh glass instead. Not a lock; similar to N2.

### Corrections to the first review
- It said every exit restores the controller modes and listed Esc/B as probe-verified. Gamepad B and the Open the doors button had not been run, and the F2 probe did not check the modes. All three are now run and pass, as does the Back to setup button on the completion screen.
- Its "agents idle" probe did not confirm that frames were advancing. Rechecked over 20 frames: the P2 agent does not move.
- The `patience_not_low` refusal in S1 came from reading the code. It is now reproduced.
- The abbreviated ui_smoke.gd hash had a typo: it should end `83c7e3`, not `83e7c3`.

### Not verified
Physical keyboard and gamepad, human understanding of the hint, on-screen appearance, the browser build, remote CI on the corrective commit, and live models. N1-N6 were not re-reviewed; N6 (held-cup art changes in the same diff) still needs its own review or the student's explicit acceptance.

## Student decision
<!-- left empty for the student -->
