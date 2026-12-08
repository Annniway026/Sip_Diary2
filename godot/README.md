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

Select P1 and P2 independently: P1 Keyboard/Agent, P2 Keyboard/Gamepad/Agent. The primary acceptance combinations are **two people on one keyboard** and **P1 keyboard + P2 gamepad**. Human/Agent, Agent/Human and Agent/Agent remain available. Agents are deterministic local policies, distinct from the optional model-driven guests.

Setup initially shows P1/P2 controllers, Settings and Open the Doors. Expand Settings to choose 1-7 days, Standard or the default Nico/Theo/Ava Personality Pilot, Scripted or Agent guests, Reduced Motion and audio. Scripted makes no network requests and needs no account or key.

Planning has no timer. W/S or arrows move independent cursors; A/D or left/right changes menu/quantity. Select Confirm and press the corresponding interaction key. Mouse −/+ buttons and the separate P1/P2 confirmation buttons also work. Click a purchase quantity to type 0–999, Enter to save, Esc to cancel. Every valid edit revokes both confirmations; stale confirmations cannot open the bar.

During service greet at a guest's seat, choose replies, then confirm. Take a glass → ice → measure ingredients → place on one of five work slots → shake/pour/garnish → take → deliver to the correct seat. Players can share partial drinks and directly pass cups. Retrieve dirty cups and wash **every** cup at the sink. A free spare glass can be filled at WATER and served once per visit when patience is at or below 50%, restoring 20 seconds without completing the formal order.

The nearby POS operator can change the menu for new arrivals or close early while the teammate continues working. Dirty seats persist across days. The normal week has three guests per day, seven daily receipts and a shared ledger. Day rent is $10; the original profit/insolvency rules remain.

## Daily drink unlocks

Personality Pilot opens each day with illustrated recipe cards for the new drinks. Use E, Enter, gamepad A or the on-screen button to advance to planning. Day 1 has two cards. Standard uses its original menu and planning flow for Web parity.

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

For future T19 customer-model dialogue, use `clue_pool()` in `scripts/game.gd` to get the candidate clues from the catalog, then apply the engine's turn rules before creating the model input. Pass only the clue IDs and values permitted for that turn, plus approved persona context. Include a drink name only when the engine permits a name clue. Validate the returned clue ID and wording against the allowed facts, and use a scripted line if either fails validation. T19 currently uses scripted lines.

Each day starts with all unlocked drinks on the menu. From Day 2 onward, planning and the POS can narrow the menu to the starter pair or the newest drink plus water. POS changes apply to future arrivals. P1 V/C and P2 I/O (or Numpad 0 for next, gamepad Y) cycle currently unlocked materials independently. E/Enter/A adds one selected portion at INGREDIENTS, then finishing materials at the workbench. The contextual bottom hints show the selected material, stock and remaining required portions. A partial cup keeps its materials through placement and handoffs.

## Controls

Guess-the-drink ordering (T19, Pilot default since `godot-0.5.0`): at a seat, **E** greets and **E = "Got it"** takes the order. **R = "Could you tell me more?"** reveals one more clue, up to 3 times at 10 s of patience per ask. Cocktail clues progress through flavour, strength and base spirit. Alcohol-free guests say they want an alcohol-free drink first, then describe the flavour if asked. The ask button disappears when a guest names the drink. The ticket shows the facts the guest has already said. Mix whatever you think they want and serve it with E.

- **Exact** (the guest's hidden drink): price plus a tip of up to 20% of the price, proportional to the guest's remaining patience; each garnish mistake lowers the tip.
- **Close** (another menu drink that fits every clue they gave): price, no tip; the guest says what they really wanted.
- **Wrong** (contradicts a clue, or matches no recipe): handed back. Pour it out at the sink (E) and make a new one; the order then earns no tip.

Click the book icon at the top right during planning or service to browse unlocked recipes. Each spread covers one drink, with portions on the left and preparation on the right. Use Previous/Next or Page Up/Page Down to turn pages, and Close book or Esc to return. The shift clock continues while the book is open.

Rule values live in `data/rules/ordering.json`. The earlier recommendation flow (used for the P08/HPAIR evidence) remains available with `--ordering=recommend`; Standard is unchanged. Design: [DRINK-DISCOVERY-SPEC.md](../design/DRINK-DISCOVERY-SPEC.md).

Pilot controls (T18 + T19). Three action keys:

| Action | P1 keyboard | P2 keyboard | P2 standard gamepad |
| --- | --- | --- | --- |
| Move / select planning row | WASD | Arrows | Left stick / D-pad |
| **Take / place / pour / serve / talk** — greet and confirm, take a glass, pick up or put down a glass or the shaker on the workbench, pour the shaker into the order's glass, deliver, wash | E | Enter | South / A |
| **Add** — stand at an ingredient on the shelves and press to add it (into the glass, or into the shaker for shaken drinks); also ice at Ice, garnish (carry the glass to it), spare water glass at Glasses | R | **Right** Shift | West / X |
| **Shake** — press repeatedly while holding the filled shaker (8 presses) | Q | Slash | East / B |
| Dialogue option 1 / 2 | F / G | Numpad 1 / 2 **or K / L** | LB / RB |
| Cycle recipes (Standard) | C | Numpad 0 **or O** | North / Y |
| Read next dialogue/memory page | T | P | Right stick click |
| Shared diary | J | J | Back / View |
| Pause / resume | Esc | Esc | Start / Menu |
| Export JSON | F5 or Save button | Same shared entry | Save button |

Ingredient shelves: every ingredient has its own spot and icon. Bottles (spirits, liqueurs, bitters, tonic, soda) stand on the back bar under the left counter; fruit and pantry items (lime, sugar, salt, orange, espresso, syrup, coffee beans, sugar cubes, water, cherry, mint, lime slices) on the front shelf where the Ingredients station used to be. Only unlocked ingredients appear, always in the same spot. The spot you would use is outlined in your colour and named; R adds that ingredient. There are no ingredient selection keys in Pilot.

Shaker rules: one shared shaker starts on workbench slot 5. Shaken drinks (Daiquiri, Margarita, Espresso Martini): take a glass and add ice, put the glass on the workbench, pick up the shaker, add each ingredient with R at its shelf spot, shake with Q, then press E facing the glass to pour. Stirred and built drinks go straight into the glass. Wrong containers are refused with a hint; an emptied shaker (E at the sink) records waste. Any held item — order glass, shaker, spare or filled water glass, dirty cup — can be put on a free workbench slot and picked up again with E; hand-offs go through the workbench (there is no Pass in Pilot). Within reach of a seat, E always greets, serves or collects. Standard keeps its original E use / R take-place / Q pass flow.

Within POS: operator up/down + confirm selects the menu/End Shift/Close. B closes the panel. Esc closes POS first, otherwise pauses. Standard mode retains shared 1/2/3 recommendations and Backspace declines the first unconfirmed request; the pilot uses owned dialogue choices instead.

Daily settlement has one Next Day action; the weekly result has one Back to Setup action. Either human player can confirm with their interaction control. Session export remains available with F5.

Gamepad assignment is exclusive to P2; the assigned device name is shown on Setup. Disconnect produces neutral P2 input, with no automatic keyboard takeover. Reconnection assigns an available device when none is assigned, then requires neutral controls. Pause, focus loss, screen changes and modal transitions suppress held actions until released. The diary does not pause service. Keyboard ghosting and physical controller mapping require actual hardware testing.

## Audio

Use **F6** to toggle music and **F7** to toggle sound effects. Both controls are in Setup Settings and Pause. The original *Rooftop Evening* track loops, and the settings apply across days and returns to Setup until the game closes. Pause and window focus loss suspend the track and stop active effects.

The original recordings play when you add ice, complete a stir, receive payment, reach a successful week, or go bankrupt. Tap-based Godot actions use short versions of the original procedural cues for glass handling, ingredients, dialogue, and receipts. [Audio credits](assets/audio/CREDITS.md)

## Presentation and typography

960×540 internal viewport with integer stretch and letterboxing. The new hand-drawn artwork uses linear texture filtering. World/collision coordinates remain 1240×900 and presentation maps them at half scale. `scripts/bar_art.gd` fits furniture texture regions to the existing collision rectangles and keeps the approved setup/settlement artwork aligned with existing controls. P1/P2 have mint/rose numbered markers; transparent character sprites move independently from the static environment. Dialogue, cups, dirty-state markers, patience, inventory and receipts remain runtime drawings driven by the authoritative game state. The bundled Noto Sans SC font, natural sentence/title case and measured wrapping remain active. Settings, POS, diary and pause use matching rounded plum panels.

Art sources and integration prompts: [hand-drawn provenance](assets/sipdiary/art/handdrawn/provenance.json). Generated artwork is bundled locally; no external image service is needed to play.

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

## Tests and evidence

[Current submission status](../docs/status/SUBMISSION-STATUS.md) records the imported-game local 377/0 + 85/0 + 21/0 run, historical independent P08 review, personal CI links and locally repaired/unpublished course root workflow. These are distinct evidence claims.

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
```

The native suite includes 29 frozen Web reference snapshots, ownership/contention/expiry cases, planning, collisions, courtesy water, dirty-seat persistence, conversation ownership/memory, mock provider lifecycle, keyboard plus simulated pad input, and two seven-day Standard/Pilot runs using actual agent movement and actions. UI tests inject Godot key events into the real main scene; they are not physical-device evidence. [Recorded implementation checks](../evidence/GODOT-NATIVE-2026-11-28.md).

`tools/generate-godot-fixtures.mjs` uses Node **only to regenerate development comparison fixtures** from the Web reference. The checked-in JSON fixture is read directly by GDScript. The ordinary native tests and game do not require Node.

## Optional Agent guests

### Local OpenAI setup (Windows)

Run ` .\tools\configure-agent.ps1` from the repository root to enter a key in a masked desktop dialog (`-Console` uses a hidden terminal prompt). The key is encrypted with Windows DPAPI for the current user and stored in ignored `.tools/agent-key.dpapi`; no plaintext key is saved. Nonsecret model settings go to `.tools/agent-config.json`. The preset is `gpt-5.6-luna`, reasoning `none`, input $0.20 / output $1.20 per million tokens, verified against the [model page](https://developers.openai.com/api/docs/models/gpt-5.6-luna) on November 28, 2026. Access was exercised by the November 28 smoke; future access/performance is not guaranteed.

` .\tools\test-godot-agent.ps1` makes up to nine paid requests through the real native scene and provider, testing preference questions, recommendation branches and confirmed orders for Nico, Theo and Ava. It fails on fallback rather than treating authored dialogue as live success. The sanitized `.tools/agent-live-report.json` records dialogue, accepted decisions, usage and latency; it contains no key or raw provider body. Automated ordinary tests remain offline. A live report does not assert human readability or guarantee future response times.

Launch with ` .\tools\run-godot.ps1` to load this encrypted local configuration, then choose Personality Pilot + Agent guests. Direct editor launches only read their inherited environment. Existing process environment settings override saved configuration. `SIPDIARY_REASONING_EFFORT` optionally sets the Chat Completions reasoning effort for models supporting it; the local preset uses `none` to avoid consuming the small output budget on reasoning.

The default **Personality Pilot + Agent guests** now gives the model control of legal recommendation decisions, rather than using personality thresholds to preselect most answers. Its input includes the guest's flavor preferences, personality, actual drink/flavor, the player's current explanation, excerpts of the previous two exchanges (100 characters per speaker) and that guest's last two verified service outcomes. A live `accept` changes the drink and confirmed ticket, `hesitate` opens a clarification turn, and `decline` retains the original order. The third turn must resolve. Hard restrictions and menu availability still limit decisions; Scripted and error fallback retain the authored policy.

Pilot replies are freshly generated and must match the selected decision in the prompt; bounded validation checks legal decisions and rejects unsupported history/state claims. Past service informs the model's judgment, while the existing separate verified-memory page presents exact history. Semantic consistency of generated prose still requires live evaluation. Standard dialogue retains its constrained authored expressions. Player Agents remain local movement/service policies.

Setup distinguishes missing key, model and token rates from ready-but-unverified configuration. During service, `GUEST AI` shows accepted model replies, fallback count and the latest status. Exported reply events include `decision`, `authoredDecision` and `decisionChanged`, so actual branch changes can be compared with the scripted baseline. Configuration alone does not prove a successful live reply.

The native `HTTPRequest` adapter calls the existing Chat Completions interface directly from the operator's Godot process. It reads `SIPDIARY_API_KEY`, `SIPDIARY_MODEL`, `SIPDIARY_INPUT_USD_PER_MILLION` and `SIPDIARY_OUTPUT_USD_PER_MILLION` from the launch environment. No private Node service is required. Verify model support and current rates before configuring these variables; no model is selected and no key is shipped.

An optional `SIPDIARY_CHAT_COMPLETIONS_URL` selects a compatible complete HTTPS endpoint; the default is OpenAI. Plain HTTP is limited to `127.0.0.1` for local adapters/tests. The configured key is sent to this endpoint, so use only the intended provider. Model support for JSON mode, `max_completion_tokens`, `store` and usage accounting is required. Error status exposes HTTP codes without exposing raw provider bodies or credentials. The request contract follows the [Chat Completions reference](https://developers.openai.com/api/reference/resources/chat).

Limits remain explicit: 3-second deadline, 84 attempts per process, at most 3 conversation calls / 2 standard calls per visit, 2,400 input / 160 output tokens, $0.25 reserved spend, no retries. The process-level reservation is not reset by Back to Setup. Reservations are not refunded on error. Native validation checks exact identity/state, legal decisions, event references and bounded current reactions. Responses are buffered until an active simulation update and discarded when stale; only the pending guest receives patience compensation. Credentials and raw provider bodies are never written to session exports.

Without configuration, with invalid accounting/output, on refusal, timeout or network failure, authored continuation remains playable and emits `customer_agent_fallback`. Ordinary automated tests use synthetic envelopes and never request a paid reply. On November 28, ten genuine model replies passed two opt-in native probes, including acceptance, hesitation, rejection and a decision differing from the authored baseline; [live evidence and limitations](../evidence/LIVE-EVALUATION.md). Use `tools/test-godot-agent.ps1 -Direct` for the direct-suggestion probe (up to six paid requests), which writes `.tools/agent-live-direct-report.json`. Human readability and the formal comparison suite remain unverified.

## Export and packaging

F5/Save writes schema-21 JSON to Godot `user://`, prints its absolute path and opens the containing folder. It identifies evidence as `godot-session`, including native build, engine, selected modes, device name, seed, known configuration, order/cup/payment/receipt state and events. Export before Back to Setup to retain a session.

`Windows Desktop` is a checked-in export preset. The PCK includes the native code, bitmap font and all customer JSON, excluding tests and captures:

```text
godot --headless --path godot --export-pack "Windows Desktop" build/SipDiary2.pck
godot --main-pack godot/build/SipDiary2.pck
```

An optimized release executable requires matching Godot export templates, then `--export-release "Windows Desktop"`. The local development build can also pair the official portable Godot executable renamed `SipDiary2.exe` with the adjacent `SipDiary2.pck`; this is a runnable native development package, not a template-built optimized Gold release. Builds and engine binaries are ignored by Git.

Still pending: creator visual approval, actual two-human keyboard and keyboard/gamepad acceptance, physical disconnect/reconnect checks, a human seven-day playthrough, real provider acceptance, and a production-template release package. Existing Web acceptance is not relabeled as native acceptance.
