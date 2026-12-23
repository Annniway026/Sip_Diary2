# SipDiary 2 — native Godot edition

Build `godot-0.5.0` (T19 guess-the-drink ordering on top of T18 shaker controls), export schema 22. Tested with **Godot 4.5.2 Standard / Compatibility**, Windows x86_64. The game, local teammate policy, customer profiles, input, UI, optional HTTP customer adapter and session export are GDScript/Godot resources. **Node.js and a browser are not runtime dependencies.** The original Web files remain a development reference.

Open [project.godot](project.godot) in Godot and press F6/F5, or run from the repository root:

```powershell
.\tools\run-godot.ps1
# With another installation:
.\tools\run-godot.ps1 -Godot 'C:\path\to\Godot.exe'
```

The helper prefers the ignored local `.tools/godot` portable engine, then `godot` on PATH. This machine's portable engine is a development tool and is not checked into source control. A clean checkout needs Godot; no npm install/start command is involved.

The helper uses an isolated `.tools/play-user-data` profile and an absolute workspace log path, restoring the calling shell's original APPDATA afterward. Direct editor/executable launches use Godot's ordinary user-data location.

## Play

Choose **First shift tutorial** on the title screen to practice greeting a guest, taking their order, making a Sparkling Water and serving it. The tutorial uses the Personality Pilot controls with one scripted guest and no time limit. Choose **Skip tutorial** (F2) during practice or **Open the doors** after serving to start a fresh week with your setup selections. You can also go straight into the week by choosing **Open the doors** on the title screen.

Select P1 and P2 independently: P1 Keyboard/Agent, P2 Keyboard/Gamepad/Agent. The primary acceptance combinations are **two people on one keyboard** and **P1 keyboard + P2 gamepad**. Human/Agent, Agent/Human and Agent/Agent remain available. Agents are deterministic local policies, distinct from the optional model-driven guests.

Setup initially shows P1/P2 controllers, Settings and Open the Doors. Expand Settings to choose 1-7 days, Scripted or Agent guests, Reduced Motion and audio. Scripted makes no network requests and needs no account or key.

Planning has no timer. W/S or arrows move independent cursors; A/D or left/right changes menu/quantity. Select Confirm and press the corresponding interaction key. Mouse −/+ buttons and the separate P1/P2 confirmation buttons also work. Click a purchase quantity to type 0–999, Enter to save, Esc to cancel. Every valid edit revokes both confirmations; stale confirmations cannot open the bar.

During service greet at a guest's seat, choose replies, then confirm. Take a glass → ice → measure ingredients → place on one of five work slots → shake/pour/garnish → take → deliver to the correct seat. Players can share partial drinks and directly pass cups. Retrieve dirty cups and wash **every** cup at the sink. A free spare glass can be filled at WATER and served once per visit when patience is at or below 50%, restoring 20 seconds without completing the formal order.

The nearby POS operator can change the menu for new arrivals or close early while the teammate continues working. Dirty seats persist across days in Standard and `--ordering=recommend`; in guess ordering every cup must be washed before closing. The normal week has three guests per day, seven daily receipts and a shared ledger. Day rent is $10; the original profit/insolvency rules remain.

## Daily drink unlocks

Personality Pilot opens each day with illustrated recipe cards for the new drinks. Use E, Enter, gamepad A or the on-screen button to advance to planning. Day 1 has two cards.

| Day | New drinks | Preparation focus |
| --- | --- | --- |
| 1 | Sparkling Water, Gin & Tonic | Add one mixer, then try a spirit plus a mixer |
| 2 | Daiquiri | Measure three ingredients and shake |
| 3 | Margarita | Reuse lime and shaking, then finish with rim salt |
| 4 | Negroni | Stir three equal portions and finish with orange |
| 5 | Espresso Martini | Shake four measured ingredients and finish with coffee beans |
| 6 | Old Fashioned | Stir four measured ingredients and finish with orange and cherry |
| 7 | Mojito | Add five measured ingredients, then finish with a separate mint portion and lime slice |

`data/drinks/menu.json` retains the provenance for six imported IBA recipes and defines game portions for all eight drinks. The tutorial reads its ingredient quantities from the same recipe and finishing rules as service. Shake, stir and build share the workbench Use interaction. Mojito uses one mint portion in the drink and one at finishing.

### Dialogue tags and future customer-model input

Each entry under `drinks` in `data/drinks/menu.json` contains `dialogueTags`. `flavors` is an array of canonical flavor IDs, `strength` is `light`, `medium`, `strong` or `alcohol-free`, and `baseSpirit` is an ingredient ID or `none` for an alcohol-free drink. Strength is an authored game category. `alcoholFree` is the flag used for hard restrictions. Keep it consistent with `strength` and `baseSpirit` when adding a drink. Run `node tools/sync-drink-discovery-menu.mjs` from the repository root after a catalog edit to update the standalone preview.

Guess-the-drink customer-model dialogue (T20) is described under [Live guess dialogue](#live-guess-dialogue-t20) below. The engine builds the legal options from `clue_pool()` and its turn rules, and a model never receives a drink name.

Each day starts with all unlocked drinks on the menu. From Day 2 onward, planning and the POS can narrow the menu to the starter pair or the newest drink plus water. POS changes apply to future arrivals. P1 V/C and P2 I/O (or Numpad 0 for next, gamepad Y) cycle currently unlocked materials independently. E/Enter/A adds one selected portion at INGREDIENTS, then finishing materials at the workbench. The contextual bottom hints show the selected material, stock and remaining required portions. A partial cup keeps its materials through placement and handoffs.

## Controls

Guess-the-drink ordering (T19, Pilot default since `godot-0.5.0`): at a seat, **E** greets and **E = "Got it"** takes the order. **R = "Could you tell me more?"** reveals one more clue, up to 3 times at 10 s of patience per ask. Each guest has a 5% chance of wanting an alcohol-free drink (`alcoholFreeOrderChance` in `data/rules/ordering.json`); otherwise taste chooses among the alcoholic drinks on the menu. Cocktail clues progress through flavour, strength and base spirit. Alcohol-free guests say they want an alcohol-free drink first, then describe the flavour if asked. The ask button disappears when a guest names the drink. The hint line lists what every guest who has ordered said, by seat. Mix whatever you think they want and serve it with E.

- **Exact** (the guest's hidden drink): price plus a tip of up to 20% of the price, proportional to the guest's remaining patience; each garnish mistake lowers the tip.
- **Close** (another menu drink that fits every clue they gave): price, no tip; the guest says it is not quite what they had in mind.
- **Wrong** (contradicts a clue, or matches no recipe): handed back. Pour it out at the sink (E) and make a new one; the order then earns no tip.
- **Handed-back glass to another guest.** E at the seat of a *different* guest who has ordered offers it there, and that guest judges it like any glass. Nothing can be added to it, a guest who already refused it is not offered it again (`already_handed_back_here`), and the sink pours it out.

**One kind of glass** ([UNIVERSAL-GLASS-SPEC.md](../design/UNIVERSAL-GLASS-SPEC.md), December 22, 2026; guess ordering only). Take a glass at Glasses at any time, before or after an order, and add ice, tap water and any ingredient in stock, in any order. It is a finished drink only with ice. A glass belongs to nobody until a guest accepts it: any glass can go to any guest who has ordered, and a wrong one costs that guest's tip. E at a guest who has not ordered always greets and takes the order, whatever you hold. Tap water (Water, or the jug on the prep table) is free and is never bought. A glass of only tap water adds 20 s, once per visit, to a guest who has ordered and has 50% patience or less.

**Lift to mix** ([LIFT-MIX-SPEC.md](../design/LIFT-MIX-SPEC.md), December 22, 2026; guess ordering only). A glass with two or more different main ingredients needs one lift: hold it and press the Shake key once, anywhere, before or after ice. Garnish, tap water and repeated portions do not count, and a shaken pour needs none, so Gin & Tonic, Negroni, Old Fashioned and Mojito are lifted. Until then the mix has no name, and serving it is refused at no cost (`lift_first`). Adding a new main ingredient afterwards needs another lift.

**Closing.** After the last guest leaves, the day settles only when no glass is held or on the workbench, the shaker is empty and every dirty cup is washed, wherever it is. Pour leftovers out at the Sink; their bought contents count as waste. End Shift is refused (`clear_glasses_first`) until then, and also while a guest is drinking or has a glass of water (`guests_still_have_glasses`). Standard and `--ordering=recommend` keep their earlier glass and closing rules.

What each guest actually wanted is shown only at settlement (T20 LD-13): delivering a drink or a guest leaving never names it, unless the guest named their own drink as a clue. The settlement screen and the week result show a scrollable summary list, one row per guest: guest, wanted, served (with "Handed back ×N" first), result (Exact, Close, Left, Lost), asks and tip with its detail ("$X (patience NN%)", plus garnish penalties) or one reason for no tip (no sale, drink handed back, close not exact, garnish mistakes, waited too long, in that order). Scroll with the mouse wheel, P1 W/S, P2 Up/Down or the gamepad D-pad/left stick; the totals and the E / Enter button stay fixed below the list. The week result groups guests under "Day N". Standard and `--ordering=recommend` keep the original receipt.

Click the book icon at the top right during planning or service to browse unlocked recipes. Each spread covers one drink, with portions on the left and preparation on the right. Use Previous/Next or Page Up/Page Down to turn pages, and Close book or Esc to return. The shift clock continues while the book is open.

Rule values live in `data/rules/ordering.json`. Design: [DRINK-DISCOVERY-SPEC.md](../design/DRINK-DISCOVERY-SPEC.md).

### One mode for players; two earlier modes kept apart

By the creator's decision of December 22, 2026, guess-the-drink is the only mode players can choose. Settings no longer offers Standard. The two earlier modes, Standard (the Web reference rules) and the recommendation flow (the P08/HPAIR evidence), are not deleted yet. Their code lives in [scripts/legacy](scripts/legacy/README.md) and their checks in `tests/legacy`. Only tests, captures and the `--ordering=recommend` argument still reach them; the notes about them below apply there.

`scripts/game.gd`, `agent.gd` and `main.gd` hold the guess game on their own and run with both `legacy` folders removed. The folder's README lists how to delete the modes and the small leftovers outside it.

Pilot controls (T18 + T19 + T21). Three action keys:

| Action | P1 keyboard | P2 keyboard | P2 standard gamepad |
| --- | --- | --- | --- |
| Move / select planning row; while your liquor cabinet is open, choose a bottle (one cell per press, you do not walk) | WASD | Arrows | Left stick / D-pad |
| **Take / place / pour / serve / talk** — greet and confirm, take a glass, open or close the liquor cabinet, pick up or put down a glass or the shaker on the workbench, pour the shaker into a glass, deliver, add tap water at Water, wash | E | Enter | South / A |
| **Add** — add the bottle selected in your open liquor cabinet, or the prep-table item you stand at (into the glass, or into the shaker for shaken drinks); also ice at Ice, garnish (carry the glass to it), tap water at Water | R | **Right** Shift | West / X |
| **Shake** — press repeatedly while holding the filled shaker (8 presses); refused while your cabinet is open. In guess ordering, press once with a built mix in hand to **lift** it | Q | Slash | East / B |
| Dialogue option 1 / 2 | F / G | Numpad 1 / 2 **or K / L** | LB / RB |
| Cycle recipes (Standard) | C | Numpad 0 **or O** | North / Y |
| Read next dialogue/memory page | T | P | Right stick click |
| Shared diary | J | J | Back / View |
| Pause / resume | Esc | Esc | Start / Menu |
| Export JSON | F5 or Save button | Same shared entry | Save button |

Ingredients (T21): every ingredient is unlocked from Day 1 in Pilot; drinks still unlock by day, and stock still comes only from planning, so an off-menu ingredient usually shows stock 0. Bottles live in the **liquor cabinet** on the left, in a 6×2 grid read row by row: tonic, gin, Campari, vermouth, rum, soda / tequila, triple sec, vodka, coffee liqueur, whiskey, bitters. Stand below the cabinet on the work side and press E to open it (a faint box and "E open" tag show the cell you start on; seats in reach keep E). While it is open you do not walk: each direction press moves your selection box one cell (no repeat when held, no wrap), R adds the selected bottle, E closes, Q is refused. Your box and a name tag above the cabinet are in your colour, and your hint line shows the bottle and its stock. Each player has their own cursor, remembered for the day; the cabinet closes when the shift ends. Fruit and pantry items (salt, lime, sugar, mint, lime slices, orange, cherry, sugar cubes, water, syrup, espresso, coffee beans, left to right) sit on the prep table where the Ingredients station used to be, reached from the corridor above it: the spot you would use is outlined in your colour and named, and R adds it. Each drink's ingredients sit next to each other. There are no ingredient selection keys in Pilot.

Shaker rules: one shared shaker starts on workbench slot 5. Shaken drinks (Daiquiri, Margarita, Espresso Martini): take a glass and add ice (before or after pouring), put the glass on the workbench, pick up the shaker, add each ingredient with R (bottles from the cabinet, the rest at the prep table), shake with Q, then press E facing the glass to pour. Stirred and built drinks go straight into the glass. Wrong containers are refused with a hint; an emptied shaker (E at the sink) records waste. Any held item — glass, shaker, dirty cup — can be put on a free workbench slot and picked up again with E; hand-offs go through the workbench (there is no Pass in Pilot). Within reach of a seat, E always greets, serves or collects. Standard keeps its original E use / R take-place / Q pass flow.

Within POS: operator up/down + confirm selects the menu/End Shift/Close. B closes the panel. Esc closes POS first, otherwise pauses. Standard mode retains shared 1/2/3 recommendations and Backspace declines the first unconfirmed request; the pilot uses owned dialogue choices instead.

Daily settlement has one Next Day action; the weekly result has one Back to Setup action. Either human player can confirm with their interaction control. Session export remains available with F5.

Gamepad assignment is exclusive to P2; the assigned device name is shown on Setup. Disconnect produces neutral P2 input, with no automatic keyboard takeover. Reconnection assigns an available device when none is assigned, then requires neutral controls. Pause, focus loss, screen changes and modal transitions suppress held actions until released. The diary does not pause service. Keyboard ghosting and physical controller mapping require actual hardware testing.

## Audio

Use **F6** to toggle music and **F7** to toggle sound effects. Both controls are in Setup Settings and Pause. The original *Rooftop Evening* track loops, and the settings apply across days and returns to Setup until the game closes. Pause and window focus loss suspend the track and stop active effects.

The original recordings play when you add ice, lift or stir a drink, receive payment, reach a successful week, or go bankrupt. Tap-based Godot actions use short versions of the original procedural cues for glass handling, ingredients, dialogue, and receipts. [Audio credits](assets/audio/CREDITS.md)

## Presentation and typography

The main menu, service room, recipes, and overlays share a soft-vinyl art style. The UI uses a 960 × 540 logical canvas with integer scaling (fractional in the browser build), a 60 FPS cap, and vertical sync disabled. World and collision coordinates stay at 1240 × 900. Static scenery is drawn by `scripts/room_art.gd`, and `scripts/service_motion.gd` animates movement, shaking, pouring, and disposal. P1 and P2 use mint and coral markers. Dialogue, patience, cups, inventory, and receipts are drawn from the live game state.

**Service labels ([SERVICE-LABELS-SPEC.md](../design/SERVICE-LABELS-SPEC.md), December 16, 2026).** Fixture names (bar seats, tables, Glasses, Ice, Sink, Water, POS, slots 1–5) appear only while a player is within reach of that fixture. Guests carry no number on the service screen. Each waiting guest's patience is a small pill above its head; it moves into the guest's own dialogue card header while that card is open, or onto the top edge of another player's card that covers the guest. Settlement rows and the Diary name guests by name only.

**Held-cup panels (T22, [HELD-CUP-PANEL-SPEC.md](../design/HELD-CUP-PANEL-SPEC.md) v2.4, Standard and Pilot).** While a player holds a cup, a small panel shows what is in it: P1 at the left margin `Rect2(4,108,96,103)`, P2 at the right `Rect2(860,108,96,103)`, outside the room. Nothing is drawn on a side whose player holds nothing, or a dirty cup. Order glasses (including handed-back ones, with a red outline and "back"), spare and filled water glasses and the shaker ("Shaker 3/8", "shaken") count as cups. The glass is drawn in layers: ice is its own bottom segment (empty until iced), each body portion fills one segment bottom-up in the order the ingredients were first added, with the ingredient's colour and an icon of up to 10×10 beside each group (more than 8 visible groups, or more than 11 segments, show "Layout limit" instead of squeezing) ("×N" for 2+), garnish goes on the rim, and extra portions show as a red "+k". The number of segments is the order's drink in Standard and Pilot recommend (public). In Pilot guess ordering it never comes from the order: the glass grows into as many slots as the largest recipe body in the current catalog (6 today) with no dividers above the fill, then fits the recipe once the player's own mix forms one; the shaker always grows. Until the glass exactly matches one recipe it is drawn as a plain rectangle (same width top to bottom, no stem; outline in pixel columns 10 and 52 of the panel, fill in columns 11–51); a glass of only tap water uses the same rectangle, headed "Water" (spare and filled courtesy glasses in Standard and recommend have no ice band), and the shaker keeps its tapered steel shape (v2.4, CP-04b/CP-21). When the engine's display fact `held_cup_exact_recipe` names an exact recipe (full counts including garnish, no extras, the mode's preparation done: prepStep 7 in Standard and Pilot recommend, iced in guess), the glass takes that recipe's shape and the footer shows the bare drink name, for example "Negroni", with no "=" prefix (CP-11b; no label on the shaker or water). The order never sets the shape or the name. Panels are hidden while the Diary is open, are drawn above the recipe book's dim layer, sit under the pause overlay, and never change engine state (`held_cup_view()` in `main.gd` is pure; the drawing reads only that view). Capture screens: `--screen=cup-recommend-half|cup-standard|cup-standard-finished|cup-guess-half|cup-guess-formed|cup-shaker|cup-overflow|cup-both|cup-book|cup-handed-back|cup-handed-back-partial|cup-table1-card|cup-table1-empty`.

Art sources and integration prompts: [archived hand-drawn provenance](../design/sipdiary-art-source/retired-godot/art/handdrawn/provenance.json) and [source archive](../design/sipdiary-art-source/README.md). Active generated artwork is bundled locally; no external image service is needed to play.

The active font has its own [license](assets/sipdiary/fonts/noto-sans-sc-LICENSE.txt). The previous Sip Pixel bitmap assets and generator remain in the project as reference.

The centered service scene has no right status sidebar. A compact top strip keeps every waiting guest's seat and engine-derived patience visible above the floating cards. Compact floating conversation cards connect to the guest and retain only the current dialogue, a small player/key cue and legal reply controls. Two simultaneous cards occupy separate lanes. Long dialogue remains readable through paging; the shared diary keeps heard clues and verified outcomes available. Dialogue choice buttons show concise action labels (ask, explain flavor, respect original, recall verified liking) rather than cutting off the end of a long choice. The diary exposes heard clues and verified outcomes, excluding private tastes and trust values.

## Matched response-delay sessions

Provide a local comparison JSON file at launch. The Windows helper also loads the configured local provider settings. Without a comparison file, timing is natural and Setup chooses a fresh scenario seed.

```powershell
pwsh -File tools/run-godot.ps1 -ComparisonFile 'C:/path/to/comparison.json'
godot --path godot -- --comparison=C:/path/to/comparison.json
```

The numbers in this example are synthetic. For evaluation, replace the samples with the frozen delay values chosen from the latency pilot. A missing or invalid file stops the game from starting and is flagged on Setup.

```json
{
  "scenarioSeed": 1234,
  "delayScheduleSeed": 2001,
  "delaySamplesMs": [1100, 1650, 2300],
  "pairId": "pair-01",
  "conditionOrder": 1
}
```

Use the same scenario seed, delay seed, ordered samples, controllers, dialogue mode and week length for paired sessions. Select **Scripted** or **Agent** on Setup according to the assigned order. Set `conditionOrder` to 1 or 2 for the session's position in the pair. Use an anonymous `pairId` of up to 32 letters, digits, dashes or underscores. Both fields are optional for local checks. Seeds are unsigned 32-bit integers and samples are integer milliseconds from 1 through 3000.

Each day, arrival slot, reply type and turn selects a sample deterministically. Both conditions buffer the reply until that opportunity in active game time. Only the waiting guest receives a patience exemption. If a requested model reply misses the opportunity, the game displays the authored continuation. The provider retains its three-second wall-time guard. Gameplay continues safely with authored replies if the provider is unavailable. If closing removes a guest before the scene redraws, a reply committed before closing remains briefly visible for reading. Closing still ends service on schedule.

Export with F5 or Save. Schema 21 adds comparison metadata, a build fingerprint, the gameplay configuration hash, the system prompt template hash and request-level prompt hashes. Source runs hash the native project files with the Godot engine revision. Packaged runs hash the compiled project files exposed by the pack. The hash and basis are null if the build cannot be identified. Agent sessions also record the configured model, pricing and reasoning effort when available. Request IDs link schedules, display/fallback events and any late provider results. The export records actual display and patience-exempt times separately from observed provider latency and includes known provider response IDs, models and reported token use. Cost is estimated from reported tokens and configured rates. Unknown usage is an empty object and unknown latency is null. If a fallback has a later result with usage, count the usage once by request ID. An export taken during a buffered reply includes its current status in `pendingReplies`.

## Tests

```powershell
.\tools\test-godot.ps1
```

This runs import validation, native domain tests, the real scene's synthetic-input smoke tests with the P08 comparison fixture, and pressure regressions. It detects `SCRIPT ERROR` as well as nonzero exit codes because Godot can sometimes exit zero after a script error. Logs go to ignored `.tools/`; seven-day test exports go to ignored `godot/test-output/`. Test user data is redirected inside `.tools/`.

Direct cross-platform commands after import:

```text
godot --headless --path godot --editor --import --quit
godot --headless --path godot --script res://tests/run_tests.gd
godot --headless --path godot --script res://tests/ui_smoke.gd -- --comparison=res://tests/fixtures/p08-comparison.json
godot --headless --path godot --script res://tests/pressure_review.gd
# The two earlier modes, while they are kept:
godot --headless --path godot --script res://tests/legacy/run_legacy_tests.gd
godot --headless --path godot --script res://tests/legacy/run_legacy_ui.gd -- --comparison=res://tests/fixtures/p08-comparison.json
godot --headless --path godot --script res://tests/legacy/run_legacy_pressure.gd
```

The main suite covers the guess game: ownership/contention/expiry cases, planning, collisions, one kind of glass, closing, mock provider lifecycle, keyboard plus simulated pad input, and a seven-day run using actual agent movement and actions. The legacy suite repeats the shared checks on the earlier modes and adds 29 frozen Web reference snapshots, courtesy water, dirty-seat persistence, conversation ownership/memory and their two seven-day runs. UI tests inject Godot key events into the real main scene; they are not physical-device evidence.

`tools/generate-godot-fixtures.mjs` uses Node **only to regenerate development comparison fixtures** from the Web reference. The checked-in JSON fixture is read directly by GDScript. The ordinary native tests and game do not require Node.

## Optional Agent guests

### Local OpenAI setup (Windows)

Run ` .\tools\configure-agent.ps1` from the repository root to enter a key in a masked desktop dialog (`-Console` uses a hidden terminal prompt). The key is encrypted with Windows DPAPI for the current user and stored in ignored `.tools/agent-key.dpapi`; no plaintext key is saved. Nonsecret model settings go to `.tools/agent-config.json`. The preset is `gpt-5.6-luna`, reasoning `none`, input $0.20 / output $1.20 per million tokens, verified against the [model page](https://developers.openai.com/api/docs/models/gpt-5.6-luna) on November 28, 2026. Access was exercised by the November 28 smoke; future access/performance is not guaranteed.

` .\tools\test-godot-agent.ps1` makes up to nine paid requests through the real native scene and provider in the earlier recommendation flow, testing preference questions, recommendation branches and confirmed orders for Nico, Theo and Ava. It fails on fallback rather than treating authored dialogue as live success. The sanitized `.tools/agent-live-report.json` records dialogue, accepted decisions, usage and latency; it contains no key or raw provider body. Automated ordinary tests remain offline. A live report does not assert human readability or guarantee future response times.

Launch with ` .\tools\run-godot.ps1` to load this encrypted local configuration, then choose Agent guests in Settings. Direct editor launches only read their inherited environment. Existing process environment settings override saved configuration. `SIPDIARY_REASONING_EFFORT` optionally sets the Chat Completions reasoning effort for models supporting it; the local preset uses `none` to avoid consuming the small output budget on reasoning.

In the earlier recommendation flow (`--ordering=recommend`), **Agent guests** give the model control of legal recommendation decisions, rather than using personality thresholds to preselect most answers. Its input includes the guest's flavor preferences, personality, actual drink/flavor, the player's current explanation, excerpts of the previous two exchanges (100 characters per speaker) and that guest's last two verified service outcomes. A live `accept` changes the drink and confirmed ticket, `hesitate` opens a clarification turn, and `decline` retains the original order. The third turn must resolve. Hard restrictions and menu availability still limit decisions; Scripted and error fallback retain the authored policy.

Pilot replies are freshly generated and must match the selected decision in the prompt; bounded validation checks legal decisions and rejects unsupported history/state claims. Past service informs the model's judgment, while the existing separate verified-memory page presents exact history. Semantic consistency of generated prose still requires live evaluation. Standard dialogue retains its constrained authored expressions. Player Agents remain local movement/service policies.

Setup distinguishes missing key, model and token rates from ready-but-unverified configuration. During service, `GUEST AI` shows accepted model replies, fallback count and the latest status. Exported reply events include `decision`, `authoredDecision` and `decisionChanged`, so actual branch changes can be compared with the scripted baseline. Configuration alone does not prove a successful live reply.

The native `HTTPRequest` adapter calls the existing Chat Completions interface directly from the operator's Godot process. It reads `SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, `SIPDIARY_INPUT_USD_PER_MILLION` and `SIPDIARY_OUTPUT_USD_PER_MILLION` from the launch environment. No private Node service is required. Verify model support and current rates before configuring these variables; no model is selected and no key is shipped.

An optional `SIPDIARY_CHAT_COMPLETIONS_URL` selects a compatible complete HTTPS endpoint; the default is OpenAI. Plain HTTP is limited to `127.0.0.1` for local adapters/tests. The configured key is sent to this endpoint, so use only the intended provider. Model support for JSON mode, `max_completion_tokens`, `store` and usage accounting is required. Error status exposes HTTP codes without exposing raw provider bodies or credentials. The request contract follows the [Chat Completions reference](https://developers.openai.com/api/reference/resources/chat).

Limits remain explicit: 3-second deadline, 84 attempts per process, at most 3 conversation calls / 2 standard calls per visit (5 per visit for guess dialogue, below), 2,400 input / 160 output tokens, $0.25 reserved spend, no retries. The process-level reservation is not reset by Back to Setup. Reservations are not refunded on error. Native validation checks exact identity/state, legal decisions, event references and bounded current reactions. Responses are buffered until an active simulation update and discarded when stale; only the pending guest receives patience compensation. Credentials and raw provider bodies are never written to session exports.

Without configuration, with invalid accounting/output, on refusal, timeout or network failure, authored continuation remains playable and emits `customer_agent_fallback`. Ordinary automated tests use synthetic envelopes and never request a paid reply. On November 28, ten genuine model replies passed two opt-in native probes, including acceptance, hesitation, rejection and a decision differing from the authored baseline. Use `tools/test-godot-agent.ps1 -Direct` for the direct-suggestion probe (up to six paid requests), which writes `.tools/agent-live-direct-report.json`. Human readability and the formal comparison suite remain unverified.

### Live guess dialogue (T20)

Rules: [LLM-DIALOGUE-SPEC.md](../design/LLM-DIALOGUE-SPEC.md) v2 to v4.1 (LD-01 to LD-21 and Appendix A), accepted by the creator on December 15, 2026. It applies to Personality Pilot guess ordering with **Agent** guests only. Scripted guests never call a model.

- **Turns.** The greeting (E), each "Could you tell me more?" (R) and each delivery reaction (exact, close or wrong) can be voiced. A name clue ("Actually, I'll just have a …") never calls the model: directness-3 openings, an exhausted category and the last-ask fallback all use the template.
- **Options.** For a clue turn the engine computes the tie set `next_clue()` draws from (`clue_choice()` in `scripts/game.gd`). It sends at most the first 3 in `clue_pool` order. The seeded pick is always drawn from the full tie set first, so the random stream is identical with or without a model, and the pick is the fallback.
- **Request.** The user message is exactly `{request_id, kind, guest, pastExperience, turn, asksSoFar, options, revealedKeywords}` for a clue, or `{request_id, kind, guest, pastExperience, outcome, moment, revealedKeywords}` for a reaction. `guest` is `{displayName, description, tone, verbosity, style, traits, voice}` from the profile; `voice` is the optional `interaction.voice` note (LD-16, at most 200 characters, copied from the spec's Appendix A) and is sent only if it passes profile validation (no fact word, drink name or guard word). `options` entries are `{clueId, type, keyword}`; no template is sent, and the engine keeps it for the fallback and the `templateEcho` flag (LD-16). Options are shown in a shuffled order from a per-order stream seeded by the run seed and order id (LD-15); it never draws from the clue or arrival streams, so Scripted and no-key runs are unchanged. `moment` is `served` for exact and close and `handed_back` for wrong (LD-17). `asksSoFar` is the engine's ask count including the ask being answered (0 for the greeting). `revealedKeywords` lists the chips already shown, without name-clue keywords. The target, drink names, menu, preferences, tips, prices, patience and earlier lines are never sent.
- **pastExperience (LD-11).** Built from `relationships[guest]` as it stood *before* this visit: `visits`, `familiarity` and `trust` (integers, familiarity and trust clamped to 0–3), and `recent`, the newest `memory.maxEncounters` encounters, oldest first, each `{daysAgo, outcome, match, wait}`. `match` is `wrong` if any glass was handed back on that visit, else `exact` or `close`, else `none`. **Wait bands** from `waitSeconds`: `short` below 40 s, `ok` from 40 s to below 70 s, `long` from 70 s. A first visit sends `{visits:0, familiarity:0, trust:1, recent:[]}`. A reaction, which comes after the visit is recorded, still sends the before-visit record.
- **Reply and validation (LD-04).** Clue: exactly `{request_id, clueId, line}`; reaction: exactly `{request_id, line}`. The `clueId` must be offered. The line must be 1–120 characters after trimming, on one line, pass the existing dialogue guard (digits, `$`, brackets, memory/promise/price words), and name no catalog drink (LD-20: case-insensitive, spaces and hyphens alike, plural `s`/`es`, `&` and `and` swapped, plus the short forms gin tonic, G&T, G and T, martini(s), old-fashioned and sparkling waters; single words such as espresso, sparkling, gin or tonic are left to the vocabulary rule). Fact words are matched case-insensitively from a word start, including inflections (`citrusy` counts as citrus). A flavor or base line may use only the chosen value and must contain it; a base may be named by its ingredient id or display name. LD-21: whisky, whiskies, scotch and bourbon count as the whiskey base, so they are refused in every other turn; a base:whiskey line may use them but must still contain whiskey. A strength line may use any strength word. A restriction line must contain "alcohol". A reaction may use only the facts already revealed on that order.
- **Fallback (LD-05).** Reasons: `missing-config`, `call-cap`, `reservation-cap`, `input-cap`, `timeout`, `network-error`, `invalid-json` (bad JSON, wrong keys or wrong types), `illegal-clue`, `banned-content`, `stale` (wrong `request_id`, or the order changed). The seeded clue with its template line is revealed, or the existing feedback stays for a reaction. There are no retries and nothing waits beyond 3 s.
- **Pending (LD-06).** The guest shows "…" and only that guest's patience is paused. R is refused with `guest_is_speaking`. E interrupts: the reply is discarded as `stale`, the seeded template clue is revealed, the order is taken and the guest's patience budget drops by `askPatienceCost` (10 s). The events record `interrupted:true`. Payment, tips and departure are settled at delivery; a reaction line only replaces the shown text when it arrives.
- **Display (LD-07).** Chips come from `clue_keyword()`. The model line is stored as clue `text` with `source: "model"` or `"template"`. No rule or Agent teammate reads it. Delivery reactions appear briefly as a notice when resolved. No target name is added (LD-13).
- **Caps (LD-08).** Up to 5 guess calls per visit; 84 attempts, $0.25 reservation, 2,400/160 tokens, 3 s and no retries are unchanged. The adapter reports the 85th attempt as `call-cap` for guess requests; the recommendation flow keeps its `reservation-cap` reason. The model id comes only from `SIPDIARY_MODEL`; no model is chosen in code. LD-19: the guess system instruction is kept to at most 1,100 UTF-8 bytes so that every guess request fits the unchanged input stand-in (UTF-8 bytes of all messages plus 128, at most 2,400); the tests check a fake seven-day week through the real `preflight` and a synthetic worst case with at least 100 bytes to spare.
- **Agent teammate (LD-12).** While its guest's clue reply is pending, the local Agent teammate sends neutral input at that seat: it never interrupts with E and never presses a refused R. It resumes after the line lands and its usual 1 s pause.
- **Target reveal (LD-13).** `targetRevealed` stays false during service. `settle()` sets it for every guess order of the day, backfills `targetDrink` in that day's relationship records, emits `guess_targets_revealed`, and stores the summary rows on the receipt as `guests` (`guess_summary_row()`). The Diary shows only the served drink for guess encounters.
- **Records (LD-09).** Each turn emits `guess_dialogue` with the existing reply-trace fields plus `turnKind`, `options` (in the shown order), `optionIndex` (the shown position of the chosen clue), `clueId`, `seededClueId`, `source`, `reason`, `validation`, `interrupted`, `templateEcho` (the line equals the chosen option's template, ignoring case and punctuation), `repeatLine` (the line equals one of this guest's earlier accepted lines this run), `latencyMs`, `usage` and `promptHash`; reactions also record `moment`. The two flags are measured only, never used to reject, and are null on template turns. Non-model turns record `scripted` or `name-clue` as the reason. Exports add `guessPromptHash` (the LD-10 system instruction); schema stays 22.

Offline checks: `tests/guess_dialogue.gd`, run by `tests/run_tests.gd`, uses fake or recorded replies only. A live smoke is run by the creator, not by the automated tests.

## Export and packaging

F5/Save writes schema-21 JSON to Godot `user://`, prints its absolute path and opens the containing folder. It identifies evidence as `godot-session`, including native build, engine, selected modes, device name, seed, known configuration, order/cup/payment/receipt state and events. Export before Back to Setup to retain a session.

`Windows Desktop` is a checked-in export preset. The PCK includes the native code, bitmap font and all customer JSON, excluding tests and captures:

```text
godot --headless --path godot --export-pack "Windows Desktop" build/SipDiary2.pck
godot --main-pack godot/build/SipDiary2.pck
```

An optimized release executable requires matching Godot export templates, then `--export-release "Windows Desktop"`. The local development build can also pair the official portable Godot executable renamed `SipDiary2.exe` with the adjacent `SipDiary2.pck`; this is a runnable native development package, not a template-built optimized Gold release. Builds and engine binaries are ignored by Git.

### Windows release from a clean checkout

Checked December 17, 2026: a fresh clone at `gold` (`f08266f`, no local changes) exported with `--export-release "Windows Desktop"` and the official Godot 4.5.2 `windows_release_x86_64.exe` template (set as `custom_template/release`, or install the templates). Output: `SipDiary2.exe` (SHA-256 `9a31dd7d…dfb6`) with `SipDiary2.pck` (`3ddac92e…c0`). Both a headless run (600 frames) and a windowed run (300 frames, OpenGL 3.3 Compatibility on Intel graphics) exited 0 with no script or engine errors. Keep the two files in the same folder. Not checked: a full played week on the packaged build, other machines.

### Web build

The browser build is live at <https://annniway026.github.io/Sip_Diary2/>, served by GitHub Pages from the `gh-pages` branch of the personal repository. The current build was exported from a clean checkout of `356169f` on December 19, 2026 (`gh-pages` commit `0f7c361`). It is newer than `gold`: it adds the first-shift tutorial, the new cup and service art, and the December 19 UI fixes. Earlier builds stay in the branch history: `gold` (`f08266f`) and `3687b1e`, both December 17. `3687b1e` added `window/stretch/scale_mode.web="fractional"` so the game fills the browser window (desktop builds keep integer scaling).

- **Template.** Godot 4.5.2 official export templates, `web_nothreads_release.zip` (SHA-512 of the `.tpz` checked against the release's `SHA512-SUMS.txt`). Install them with *Editor → Manage Export Templates*, or set `custom_template/release` in the `Web` preset to the extracted zip.
- **Single-threaded.** `variant/thread_support=false`, so the page needs no COOP/COEP headers and runs on GitHub Pages.
- **Guests.** The browser has no environment variables, so the customer adapter reports `missing-api-key` and every guest uses scripted replies. The key is not built into the page because anyone could copy it from a public site; live guests in the browser would need a small server that keeps the key and limits usage. Session export (F5) writes to the browser's `user://` storage.

```text
godot --headless --path godot --export-release "Web" build/web/index.html
```

Publish the contents of `godot/build/web/` plus an empty `.nojekyll` file on the `gh-pages` branch. Checked online on December 19 in headless Microsoft Edge at 1280×800, with scripted key presses: the title screen loads, and P1 completes the tutorial and reaches Day 1, at about 60 FPS with no console errors. In some automated runs, of this build and the December 17 one, the browser failed to load Godot's audio script (`index.audio.worklet.js`), which may leave the game silent. The cause is not known; reload the page if there is no sound. Not yet verified in the browser: people playing, a full two-player session, gamepad and audible sound.

Still pending: creator visual approval, actual two-human keyboard and keyboard/gamepad acceptance, physical disconnect/reconnect checks, a human seven-day playthrough, real provider acceptance, and a production-template release package. Existing Web acceptance is not relabeled as native acceptance.
