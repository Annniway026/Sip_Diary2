# SipDiary 2 — Godot migration and pixel UI rebuild

> **Historical migration/design checkpoint; status pointer updated November 30, 2026.** Current target is native godot-0.3.0/schema 21 at source d0cf4f7. The dated rules/results below apply to their original snapshots; native daily unlocks/cards, starter execution/H001 acceptance and ten-call live smoke are now recorded. Current scope/evidence: [submission status](../status/SUBMISSION-STATUS.md), [GDD](INITIAL-GDD.md), [configuration](INITIAL-CONFIGURATION.md), [tracker](../status/PRODUCTION-TRACKER.md).

Date: 2026-11-28 (America/New_York)
Status: the pure native Godot playable build `godot-0.1.0` is implemented. Automated and native rendering checks are done; acceptance on real two-player devices is still pending. See the [run notes](../../godot/README.md) and the [native evidence](../../evidence/GODOT-NATIVE-2026-11-28.md).

This request brings the engine migration and the art rebuild into the project's scope, replacing the matching exclusions in the old plan. The `p07-0.17.0` / schema 18 gameplay in the current working tree is kept, including the uncommitted three-person dialogue pilot. The old Web version stays during the migration as a rules reference and regression tool; Godot becomes the target runtime. Course approval, human acceptance and live-model acceptance are each still recorded separately; this scope change does not imply that any of them passed.

## 1. Confirmed runtime decisions

| Decision | Option confirmed by the user | Scope note |
| --- | --- | --- |
| Final runtime dependency | Godot 4 + GDScript; offline Scripted mode needs no browser or Node.js | No Node.js gameplay core and no transitional sidecar |
| Main two-player devices | Two players on one keyboard + keyboard/one gamepad | Two gamepads would need a new P1 gamepad choice, assignment of two separate devices and matching hardware acceptance; this is not a direct carry-over of the current Web input support |

The user explicitly confirmed pure Godot and these two main input combinations. The project, tests and CI are pinned to Godot 4.5.2 Standard; the official portable engine was downloaded into the ignored folder `.tools/godot` and actually run. Optional Agent customers reach the service directly through Godot HTTPRequest; credentials are configured only by the local operator, with no Node.js service dependency.

## 2. Visual target and pixel rules

The target is a warm, compact night bar: a deep purple-black background, a walnut counter, cream text and amber highlights. Customers, workstations and players are the focus of the picture; diagnostic information goes into a separate debug view. All player-visible text keeps the project's existing English, so a visual-only change does not introduce translation or missing-glyph problems.

| Item | Rule |
| --- | --- |
| Base canvas | 960×540; default window 1920×1080. `viewport` stretch, keep aspect, integer scaling, leftover space as margins. Check at least 960×540, 1366×768, 1920×1080 and 2560×1440 |
| World and coordinates | The existing 1240×900 rule coordinates are kept; the world view is mapped at 0.5× to 620×450, placed at (12,56). Only drawing positions are quantized; collision, speed and distance are computed in the original rule coordinates |
| Layout | The top 40 px shows the Day, clock and shared cash; about 300 px on the right holds player actions and the current conversation; the bottom shows context hints. Planning, daily settlement and weekly settlement are full separate screens |
| Grid | 4 px layout grid, 8 px panel padding, 8/12 px panel spacing. Integer positions and sizes; no arbitrary fractional scaling of icons or fonts |
| Palette | Ink `#171622`, Panel `#252338`, Raised `#37334D`, Wood `#765041`, Cream `#F4E5C6`, Muted `#AC9FAD`, Amber `#E9AE54`, Mint `#74C6AE`, Rose `#DC7887`, Red `#DF6066`. A few extra light/dark steps may be added while keeping one palette |
| Font | Body text uses the project's original Sip Pixel 5×7 bitmap glyphs at 10 px size/line height; titles use integer 2×/4×. The font and its licence are committed with the project. No anti-aliasing, subpixel positioning, system fonts or mixed-in emoji |
| Icons | Main icons 16×16, hint icons 8×8; 1 px/2 px hard edges; key caps, glasses, coins, stock, washing and conversation share one pixel density. Icons keep text beside them, so actions are never guessed from a picture alone |
| Panels | 2 px dark border, 1 px inner highlight, 2 px hard shadow; square or pixel-stepped corners. One shared NinePatch; no smooth rounded corners, blur, gradients or continuous rotation |
| Players | P1 Mint + number 1 + square marker; P2 Rose + number 2 + diamond marker. The identity appears on the character, input card, confirmation ticket and held-cup hint, and stays distinguishable for colour-vision differences |
| Customers and glasses | Customers keep the current number/known-name rules; glasses are drawn at their holder or slot, and binding is decided by the core. Held-cup details use only information already known and never reveal hidden recipes, preferences or remote orders |
| Motion | Character idle 2 frames / 2 fps; walk 4 frames / 8 fps; interaction feedback 3 frames / 12 fps; button press offset 1 px; panel transitions no longer than 120 ms. Motion only reads rule events; animation callbacks must never deduct stock or take payment |
| Accessibility | Reduced Motion turns off flashing, floating text and walking bounce, while keeping static state changes; patience is shown by length, icon and text together; pause/focus loss stops both simulation and animation |

The visual reference is the [pixel UI layout board](../../design/godot-pixel-board.svg). It is an early layout/palette proposal, not a runtime screenshot. The real font, panels, pixel characters and fixtures are now in Godot; the [native frame](../../evidence/godot/service.png) is an actual engine render. Final art review still awaits the user's acceptance.

## 3. Screens and two-player flow

1. **Setup**: choose P1/P2 controllers separately; choose Scripted/Agent, Standard/Dialogue Pilot and 1–7 test days. The current Pilot and seven-day configuration are the defaults. Show the real device connection state; Tutorial stays Coming soon, and this migration does not fake content that is not implemented.
2. **Planning**: the menu and the current stock/purchase amount/unit price of the five ingredients are shown together; live cash, purchase total and remaining cash; two independent cursors and two confirmation tickets. Any valid change revokes both confirmations. No timer; the bar opens only after both players confirm the same revision.
3. **Service**: a fixed shared camera; keep three tables, six bar seats, one POS, five work slots and a two-tile-wide passage. Actionable hints appear only when close; each player's dialogue card is shown separately, and the teammate can still move.
4. **POS**: only the actual operator controls the panel; the other player and the shift continue. Shows stock, menu toggles, End Shift and Close; closing early uses the existing settlement rules.
5. **Diary**: the shared known-customer diary does not pause service; it shows only clues heard and verified history, with diagnostic data kept elsewhere.
6. **Settlement / Result**: the daily settlement shows sales, purchases, rent, walkouts, waste and remaining funds; Next Day is offered except on the last day. The weekly result keeps the bankruptcy/profit-goal judgement and offers export and a return to Setup.

## 4. Godot implementation boundaries

Current project structure (scene layout is drawn by GDScript):

```text
godot/
  project.godot / export_presets.cfg
  scenes/main.tscn
  scripts/game.gd                 # authoritative rules, seven days, preparation, ownership, seats, economy
  scripts/geometry.gd             # shared collision and navigation
  scripts/conversation.gd         # personality, dialogue and verified memory
  scripts/input_router.gd         # two keyboard routes / P2 gamepad
  scripts/agent.gd                # local teammate policy
  scripts/main.gd                 # pixel UI, drawing, input context
  scripts/customer_provider.gd    # optional native HTTP model adapter
  data/customers/                 # 21 bundled customer profiles and their schema
  assets/font/                   # original bitmap font, atlas and licence
  tests/                         # native rules, Web comparison and scene input tests
```

- **Domain**: pure data + commands + `step(inputs, dt)` + events. It must not read Node, Input, the system clock or UI controls. Keep the existing maximum step of 0.05 s, simultaneous sampling of both players' input and the fixed resolution order. Switching between settlement and service is decided only by the rules.
- **InputRouter**: each physics tick first produces two independent InputFrames, with movement/interact/pass/pickup/choice/recipe and the chosen revision/orderId, then submits them to the Domain together. Each player has independent hold/edge locks, and UI input and world input are mutually exclusive.
- **Presentation**: draws from state and events; it must never change business state by moving sprites, hiding buttons or playing motion early. Godot physics and the ported rules must not each move the player again; the original circle collision and shared path algorithm are kept first to ensure equivalence.
- **Agent policy**: keep the four Human/Agent combinations; the Agent uses the same movement, collision, pickup, preparation and payment commands. The Observation is a snapshot of public information; mutable authoritative objects and the future schedule must never be exposed to the policy.
- **Customer provider**: Scripted is fully offline; the native HTTPRequest adapter keeps limits, validation, deadline, fallback and discarding of stale replies. The key comes only from the operator's environment; it is never written into the Godot project, the PCK or the session. Real paid calls are not accepted yet; see the native run notes.
- **Export**: give Godot its own build and evidenceKind; keep sessionId, seed, controllers, configuration, tick, activeMs, orders/glasses/payments/daily settlements and events. Any schema change must carry an explicit version, and Godot exports must not be marked as browser-session. Device names and connection events are recorded too.

## 5. Rule preservation and test mapping

Current source and tests take priority over numbers in historical documents that later versions replaced. Each row below needs a matching Godot automated result; the current automated results are in the native evidence. Passing automation does not replace human or real-gamepad acceptance.

| ID | Behaviour that must be kept | Web reference | Godot acceptance |
| --- | --- | --- | --- |
| G01 | Two-player same-frame movement/interaction; diagonal normalization; independent edge locks for each player; holding does not repeat | `src/core.js`, `test/input.test.js`, `test/proactive.test.js` | Two input sets in the same tick; separate hold/release; simultaneous successful events share the same frame |
| G02 | Seven-day state chain; 1–7 day tests; three guests a day arriving at 0/18/36 s; no planning timer | `src/economy.js`, `test/economy.test.js`, `test/dining.test.js` | Fixed-seed seven-day replay: 21 orders, 7 daily settlements, no walkouts in a normal completed run |
| G03 | Double confirmation of the same revision; a change clears the tickets; no overspending; no double purchase | `test/planning.test.js` | Crossed edits from two cursors; stale confirmations refused; opening deducts once |
| G04 | One holder per glass; bound to orderId/customerId/itemId/seatId; handing over keeps progress | `test/service.test.js`, `test/preparation.test.js`, `test/dining.test.js` | Same-frame contention/handover/delivery produces exactly one legal transfer; no wrong guest and no double payment |
| G05 | Eight preparation steps; five slots; putting down separate from working; wrong recipe/missing ingredients/discarding all keep the books consistent with stock | `src/preparation.js`, `test/preparation.test.js` | Shaking/pouring/garnishing only at a workstation; consumption never negative or doubled |
| G06 | Solid furniture collision, 208 px passage; three tables/six bar seats/POS; public-area routes | `src/map.js`, `test/collision-navigation.test.js` | Every interaction point is reachable; humans and the Agent share collision; display scaling does not change reach |
| G07 | Seat states Empty→Occupied→Eating→Dirty→Clean; a seat reopens only after every dirty glass is washed; kept across days | `src/dining-state.js`, `test/dining.test.js` | Two-glass cleanup; taken but unwashed does not reopen; still dirty the next day after closing |
| G08 | Courtesy water is not a formal order; at ≤50% patience it adds 20 s, once per visit; uses no ingredients and adds no familiarity | `test/courtesy-water.test.js` | Too-early/repeat/after-leaving water refused; both formal glasses and water glasses must be washed |
| G09 | POS limited to the actual operator and position; menu changes affect only new guests; closing early charges rent once | `src/pos.js`, `test/pos.test.js` | The teammate can keep acting; existing orders unchanged; normal planning after Next |
| G10 | Deadline/midnight resolved before same-tick delivery; 120 s shift + 30 s overtime; no catch-up of paused time | `src/economy.js`, `test/economy.test.js` | Before/at/after threshold cases; double settlement refused |
| G11 | Nico/Theo/Ava personalities, two options, dialogue ownership/revision; preparation only after confirmation | `src/conversation.js`, `test/conversation.test.js` | The teammate cannot take over the conversation; stale choices refused; both persuading and respecting the original order can complete |
| G12 | Customer numbers and known names; restrictions first; memory cites only that customer's verified events | `test/relationships.test.js`, `test/customer-profiles.test.js` | Return-visit causality, failed/delivered/preference distinctions; no cross-customer or hidden trust leaks |
| G13 | Agent/Scripted switch; 3 s timeout; pause buffering; late/expired replies refused; budget not bypassed | `test/customer-agent.test.js`, `test/customers.test.js`, `test/serve.test.js` | Mock normal/timeout/error/offline/pause/switch states; check fallback events |
| G14 | Starting cash 100; rent 10 a day; one ledger reference; profit ≥ 30 is a successful week; negative cash is bankruptcy | `src/economy.js`, `test/economy.test.js` | Daily reconciliation; duplicate payment/rent idempotent; cash = 100 + total profit |
| G15 | HH/HA/AH/AA; human edits take priority; the Agent never confirms for a human or remote-controls their character | `src/controllers.js`, `test/controllers.test.js` | A short flow for each of the four combinations; AA fixed-seed seven days; mixed runs keep the human plan |

## 6. Confirmed input scheme and implementation mapping

Action names describe business meaning; the concrete Godot `InputMap` names are separate for each player, and devices must be assigned explicitly. The keys below follow the current Web build where possible to reduce relearning.

| Action | P1 keyboard | P2 keyboard | P2 single gamepad |
| --- | --- | --- | --- |
| Move / select planning row | WASD | Arrow keys | Left stick / D-pad |
| Interact / work / confirm | E | Enter | South (Xbox A) |
| Pick up / put down / take an empty glass | R | Right Shift | West (X) |
| Hand directly to the teammate | Q | Slash | East (B); closes the POS while in it |
| Dialogue option 1/2 | F / G | Numpad 1 / 2 | LB / RB |
| Switch recipe | C | Numpad 0 | North (Y) |
| Planning: change quantity/menu | A / D | Left / Right | Left / Right |
| Planning: confirm | E on the Confirm row | Enter on the Confirm row | A on the Confirm row |
| Diary | J (shared) | Same shared entry | Back/View |
| Pause / resume | Esc (shared) | Same shared entry | Start/Menu |

- Esc first closes the current POS; it pauses only when no POS is open, so one key press never triggers two actions. When not paused, the Diary does not block the teammate or the shift.
- A conversation consumes only its owner's option edges; the POS consumes only its operator's navigation and confirmation. Entering or leaving these screens clears the matching edges so the same key press does not pass through.
- Losing focus freezes automatically and clears movement and actions; resuming requires releasing and pressing again. A disconnect only neutralizes that device's input and shows a notice; it does not switch to the keyboard automatically or take over the other player. Reconnecting keeps the explicit device assignment and waits for buttons to be released.
- The stick deadzone stays at 0.2 with normalization; the D-pad is not affected by stick drift. With a keyboard and gamepad both connected, no device may drive both players.
- Planning keeps mouse buttons, quantity editing and visible focus; clicking P1/P2 confirm is an explicit matching action. Human double confirmation still cannot be replaced by automated tests.
- For laptops without a numeric keypad, P2 K/L dialogue keys and an O recipe key were added; the original Numpad keys still work. P1 T / P2 P / P2 right stick press page through long dialogue and verified memory. Main-keyboard 1/2/3 are still used for Standard recommendations.
- If two gamepads are chosen as a main option, add an explicit list of the two devices, mutually exclusive assignment and disconnect-reset tests; the current baseline only defines a P2 gamepad.

## 7. Migration order and exit criteria

| Stage | Deliverables | Exit criteria for the stage |
| --- | --- | --- |
| M0 Rule freeze | Snapshot/version of the current working tree; seed and normalized input/event samples; record of input decisions | Web baseline results separated from environment failures; uncommitted changes recorded and their content kept |
| M1 Godot shell and visual sample | project, pixel theme, Setup/Planning/Service layout, independent input sampling, base map | The engine imports and runs; no blur at four resolutions; both players move at the same time; pixel density can be checked on real hardware |
| M2 Rule core port | week, preparation, ownership, collision/navigation, seats/washing/POS, ledger | Godot tests for G01–G10/G14 pass; fixed-seed diff has no unexplained changes |
| M3 Customers and local Agent | profiles, relationships, dialogue, public observation, policy, provider adapter, export | G11–G13/G15 pass; offline play without credentials; the live model is still accepted separately |
| M4 Full pixel assets and UI | bitmap font and licence, atlas, NinePatch, characters, fixtures, icons, feedback animation | Setup→seven days→Result is consistent throughout; long text pages/wraps without clipping; motion can be turned off |
| M5 Regression and delivery | native executable package, launch notes, Godot CI, human recordings/JSON | Automation, visual and main real-device layers all pass; no browser needed; the pure native offline package has no Node dependency |

Each stage writes the actual commands, engine version, build version and evidence files to the tracker; a plan is never written as a pass. The whole rule loop runs end to end before the final art replaces placeholders. A UI sample on its own does not count as a completed migration.

## 8. Re-establishing testing

**A. Freeze and diff**: the Web pure-function tests keep running. Record the fixed seed, an explicit per-tick dt, both players' InputFrames, weekAction/POS commands and normalized state as the Godot reference; do not rely on the two engines happening to share a random algorithm. The port explicitly reuses the original LCG or records the random value stream. Compare order/glass/seat bindings, stock, the ledger, deadlines and event order; exclude platform fields such as session UUID, export time and device names. Every difference must be explained or fixed.

**B. Godot headless**: use the in-project test runner, where `SceneTree` returns a non-zero exit code on failure; the target command is `godot --headless --path godot --script res://tests/run_tests.gd`. The runner is implemented and has been run on this machine; on Windows `tools/test-godot.ps1` is recommended, which checks both script errors and the process exit code. CI has a separate native job pinned to 4.5.2 that does not install Node.js; remote CI has not run yet. The Web reference keeps its existing test job. Cover G01–G15, especially simultaneous contention, expired delivery, replies arriving during pause and dirty glasses across days; directly assigning a delivery or changing cash must never be used as evidence that seven days pass.

**C. In-engine visual QA**: render Setup, Planning, a full queue, both players' separate dialogues, POS, Diary, daily settlement and weekly result for real; take screenshots at the four resolutions and check font sharpness, text overflow, focus, distinguishing markers, UI overlap, the pause overlay and motion off. Screenshots must state the Godot version, renderer and window size; the layout board cannot serve as rendering evidence.

**D. Real two-player devices**: record the Windows version, keyboard/gamepad models, input mode, number of participants, build and recording. At minimum: both players move at the same time for 2 s; two-player same-tick interaction; one player holds while the other repeats; same-frame glass grab; handing glasses/wrong seat/washing; separate planning and revoking confirmation; teammate keeps going while one operates the POS; pause, Alt-Tab, disconnect/reconnect and stick drift. Passing with two keyboards does not prove the hardware has no ghosting; passing seven Agent/Agent days does not prove two humans can play.

**E. Full week and live mode**: a 1-day run for fast iteration, 2 days to check return-visit memory, 7 days to check the economy and persistent state. Complete seven days on the main real devices and export the 7 daily settlements and the configuration. Agent mode separately checks real calls, actual latency/usage/cost; with no credentials or no network, it must continue with the Scripted fallback. No paid model call was made in this pass.

## 9. Current evidence and definition of done

This check is in the [pre-migration baseline](../../evidence/GODOT-MIGRATION-BASELINE-2026-11-28.md). The pure Godot core, pixel presentation, native input, customer dialogue/memory, optional native model adapter, JSON export and PCK packaging are implemented. Native automation and actual rendering have been checked; real two-player devices, a human seven-day run, the live model and final art acceptance are still pending; see the native evidence.

The migration is complete only when all of these hold: native Godot launch and the full seven-day loop; evidence on the new runtime for every preserved rule in this table; consistent pixel visuals across the whole flow; human two-player acceptance on the main input devices; offline with no Node dependency (if the pure Godot route is chosen); and the Agent's private service and packaging/runtime dependencies clearly recorded. Until these conditions are met, the README should not describe the migration as complete.

## 10. Engine references

- [Godot: Multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html): viewport and integer scaling strategy.
- [Godot: Using fonts](https://docs.godotengine.org/en/stable/tutorials/ui/gui_using_fonts.html): pixel fonts and subpixel settings.
- [Godot: Input](https://docs.godotengine.org/en/stable/classes/class_input.html): per-device input and connection state. Check the stable documentation for the minor version actually used.
