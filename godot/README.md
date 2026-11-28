# SipDiary 2 — native Godot edition

Build `godot-0.2.0`, schema 20. Tested with **Godot 4.5.2 Standard / Compatibility**, Windows x86_64. The game, local teammate policy, customer profiles, input, UI, optional HTTP customer adapter and session export are GDScript/Godot resources. **Node.js and a browser are not runtime dependencies.** The original Web files remain a development reference.

Open [project.godot](project.godot) in Godot and press F6/F5, or run from the repository root:

```powershell
.\tools\run-godot.ps1
# With another installation:
.\tools\run-godot.ps1 -Godot 'C:\path\to\Godot.exe'
```

The helper prefers the ignored local `.tools/godot` portable engine, then `godot` on PATH. This machine's portable engine is a development tool and is not checked into source control. A clean checkout needs Godot; no npm install/start command is involved.

The helper uses an isolated `.tools/play-user-data` profile and an absolute workspace log path, restoring the calling shell's original APPDATA afterward. Direct editor/executable launches use Godot's ordinary user-data location.

## Play

Select P1 and P2 independently: P1 Keyboard/Agent, P2 Keyboard/Gamepad/Agent. The primary acceptance combinations are **two people on one keyboard** and **P1 keyboard + P2 gamepad**. Human/Agent, Agent/Human and Agent/Agent remain available. Agents are deterministic local policies, distinct from the optional model-driven guests.

Choose 1–7 days, Standard or the default Nico/Theo/Ava personality pilot, Scripted or Agent guests, and optional Reduced Motion. Scripted makes no network requests and needs no account or key. Tutorial remains Coming soon.

Planning has no timer. W/S or arrows move independent cursors; A/D or left/right changes menu/quantity. Select Confirm and press the corresponding interaction key. Mouse −/+ buttons and the separate P1/P2 confirmation buttons also work. Click a purchase quantity to type 0–999, Enter to save, Esc to cancel. Every valid edit revokes both confirmations; stale confirmations cannot open the bar.

During service greet at a guest's seat, choose replies, then confirm. Take a glass → ice → measure ingredients → place on one of five work slots → shake/pour/garnish → take → deliver to the correct seat. Players can share partial drinks and directly pass cups. Retrieve dirty cups and wash **every** cup at the sink. A free spare glass can be filled at WATER and served once per visit when patience is at or below 50%, restoring 20 seconds without completing the formal order.

The nearby POS operator can change the menu for new arrivals or close early while the teammate continues working. Dirty seats persist across days. The normal week has three guests per day, seven daily receipts and a shared ledger. Day rent is $10; the original profit/insolvency rules remain.

## Six-cocktail menu

Dialogue Pilot now uses six cocktails imported from the user's BarKnowledge IBA snapshot (2026-11-13), plus Sparkling Water. Standard retains its original three-drink catalog for Web parity.

| Cocktail | Authored game flavor tags | Preparation family |
| --- | --- | --- |
| Daiquiri | Citrus, sour, light | Shake |
| Margarita | Citrus, sour, agave | Shake |
| Mojito | Mint, refreshing, sparkling, light | Build |
| Negroni | Botanical, bitter, strong | Stir |
| Old Fashioned | Oak, strong, aromatic | Stir |
| Espresso Martini | Coffee, sweet, rich | Shake |

`data/drinks/menu.json` preserves the original six database records, source URLs, exact ingredient measures, methods and snapshot metadata. Game prices, integer inventory portions and flavor tags are separately authored abstractions. The existing shared workbench stages represent mixing, pouring and finishing; they do not simulate each original technique. Original measures are not converted into stock quantities. Garnish stock is a shared finishing portion.

Planning offers citrus/mint, bitter/oak/coffee, or the full six, always with water. Both players can edit all required ingredients in two columns; click a buy quantity to type it. Recipe cycling includes all seven entries. POS changes affect future arrivals only. Existing three-key recommendations remain exclusive to Standard. Imported-drink affinity uses the customer's existing liked/disliked flavor tags; prohibitions take priority. All six are available in this increment; progressive unlocks and the new acquired-clue recommendation flow are still pending.

## Controls

| Action | P1 keyboard | P2 keyboard | P2 standard gamepad |
| --- | --- | --- | --- |
| Move / select planning row | WASD | Arrows | Left stick / D-pad |
| Interact / process / confirm | E | Enter | South / A |
| Take / place / spare glass | R | **Right** Shift | West / X |
| Pass | Q | Slash | East / B |
| Dialogue option 1 / 2 | F / G | Numpad 1 / 2 **or K / L** | LB / RB |
| Cycle available recipes | C | Numpad 0 **or O** | North / Y |
| Read next dialogue/memory page | T | P | Right stick click |
| Shared diary | J | J | Back / View |
| Pause / resume | Esc | Esc | Start / Menu |
| Export JSON | F5 or Save button | Same shared entry | Save button |

Within POS: operator up/down + confirm selects the menu/End Shift/Close. B closes the panel. Esc closes POS first, otherwise pauses. Standard mode retains shared 1/2/3 recommendations and Backspace declines the first unconfirmed request; the pilot uses owned dialogue choices instead.

On the weekly result screen, either human player's confirm button returns to Setup; mouse Back to Setup also works.

Gamepad assignment is exclusive to P2; the assigned device name is shown on Setup. Disconnect produces neutral P2 input, with no automatic keyboard takeover. Reconnection assigns an available device when none is assigned, then requires neutral controls. Pause, focus loss, screen changes and modal transitions suppress held actions until released. The diary does not pause service. Keyboard ghosting and physical controller mapping require actual hardware testing.

## Pixel presentation

960×540 internal viewport, nearest filtering, integer stretch and letterboxing. Original map/collision coordinates stay 1240×900; presentation maps them at half scale. P1 is mint with a rectangular numbered marker; P2 is rose with a diamond marker. Project-owned `Sip Pixel` bitmap glyphs, hard-edged panels, shelf/fixture details and discrete character frames keep the same pixel density. Reduced Motion disables character blinking/foot animation and floating feedback.

The font has its own [license](assets/font/LICENSE.txt). `python tools/generate-pixel-font.py` regenerates the checked-in font/atlas using only Python's standard library; Python is also development-only.

Long reactions and verified same-customer memory use separate readable pages. Dialogue choice buttons show concise action labels (ask, explain flavor, respect original, recall verified liking) rather than cutting off the end of a long choice. The diary exposes heard clues and verified outcomes, excluding private tastes and trust values.

## Tests and evidence

```powershell
.\tools\test-godot.ps1
```

This runs import validation, native domain tests and the real scene's synthetic-input smoke tests. It detects `SCRIPT ERROR` as well as nonzero exit codes because Godot can sometimes exit zero after a script error. Logs go to ignored `.tools/`; seven-day test exports go to ignored `godot/test-output/`. Test user data is redirected inside `.tools/`.

Direct cross-platform commands after import:

```text
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/run_tests.gd
godot --headless --path godot --script res://tests/ui_smoke.gd
```

The native suite includes 29 frozen Web reference snapshots, ownership/contention/expiry cases, planning, collisions, courtesy water, dirty-seat persistence, conversation ownership/memory, mock provider lifecycle, keyboard plus simulated pad input, and two seven-day Standard/Pilot runs using actual agent movement and actions. UI tests inject Godot key events into the real main scene; they are not physical-device evidence. [Recorded implementation checks](../evidence/GODOT-NATIVE-2026-11-28.md).

`tools/generate-godot-fixtures.mjs` uses Node **only to regenerate development comparison fixtures** from the Web reference. The checked-in JSON fixture is read directly by GDScript. The ordinary native tests and game do not require Node.

## Optional Agent guests

The native `HTTPRequest` adapter calls the existing Chat Completions interface directly from the operator's Godot process. It reads `SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, `SIPDIARY_INPUT_USD_PER_MILLION` and `SIPDIARY_OUTPUT_USD_PER_MILLION` from the launch environment. No private Node service is required. Verify model support and current rates before configuring these variables; no model is selected and no key is shipped.

Limits remain explicit: 3-second deadline, 84 attempts per process, at most 3 conversation calls / 2 standard calls per visit, 2,400 input / 160 output tokens, $0.25 reserved spend, no retries. The process-level reservation is not reset by Back to Setup. Reservations are not refunded on error. Native validation checks exact identity/state, legal decisions, event references and bounded current reactions. Responses are buffered until an active simulation update and discarded when stale; only the pending guest receives patience compensation. Credentials and raw provider bodies are never written to session exports.

Without configuration, with invalid accounting/output, on refusal, timeout or network failure, authored continuation remains playable and emits `customer_agent_fallback`. Automated tests use synthetic envelopes and never request a paid reply. Genuine model latency, usage, cost, behavior and human readability remain unverified.

## Export and packaging

F5/Save writes schema-19 JSON to Godot `user://`, prints its absolute path and opens the containing folder. It identifies evidence as `godot-session`, including native build, engine, selected modes, device name, seed, known configuration, order/cup/payment/receipt state and events. Export before Back to Setup to retain a session.

`Windows Desktop` is a checked-in export preset. The PCK includes the native code, bitmap font and all customer JSON, excluding tests and captures:

```text
godot --headless --path godot --export-pack "Windows Desktop" build/SipDiary2.pck
godot --main-pack godot/build/SipDiary2.pck
```

An optimized release executable requires matching Godot export templates, then `--export-release "Windows Desktop"`. The local development build can also pair the official portable Godot executable renamed `SipDiary2.exe` with the adjacent `SipDiary2.pck`; this is a runnable native development package, not a template-built optimized Gold release. Builds and engine binaries are ignored by Git.

Still pending: creator visual approval, actual two-human keyboard and keyboard/gamepad acceptance, physical disconnect/reconnect checks, a human seven-day playthrough, real provider acceptance, and a production-template release package. Existing Web acceptance is not relabeled as native acceptance.
