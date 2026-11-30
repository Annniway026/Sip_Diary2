# SipDiary 2

## G2/G3 progress — November 28, 2026

Native first playable is implemented; **review submission is incomplete**. [Current requirement-by-requirement audit](G2-G3-REVIEW.md) separates implementation, local checks and missing submission evidence. Source checkpoint: `9472241`; Godot `0.2.0`, schema 20. Older Web/build notes below are historical.

| Submission item | Where it lives / current state |
| --- | --- |
| 3–5 minute played recording | Pending; [capture outline](G2-G3-REVIEW.md#recording-outline-target-4-minutes-30-seconds) |
| Update GDD / Configuration | [GDD](INITIAL-GDD.md), [Configuration](INITIAL-CONFIGURATION.md); dated Changes since G1 at top |
| Agent team | [Run guide / executable entrypoint](agent-team/README.md), [coverage](agent-team/coverage-map.md), [starter provenance](agent-team/starter-agent-contracts.md), [actual H001 route](agent-team/handoffs/H001-pressure-review.md); v1.0.0 configured, implementation verified, review/creator decision tracked in H001 |
| Initial external playtest | [Log/protocol](evidence/INITIAL-PLAYTEST-LOG.md); qualifying session pending |
| Production plan / PPP / risks | [Tracker](PRODUCTION-TRACKER.md), [latest weekly PPP](production/PPP-2026-11-28.md), [Risk Register](RISK-REGISTER.md) |
| Deterministic checks / live evaluation | [Native evidence](evidence/GODOT-SIX-COCKTAILS-2026-11-28.md), [PR workflow](.github/workflows/godot-tests.yml), [live ledger](evidence/LIVE-EVALUATION.md); remote passing run and actual live trials pending |
| Submission repository | Configured origin is personal Sip_Diary2; designated course repository/main submission and post cutoff still need verification |

Review Nov 30; decisions by Dec 1; Alpha Dec 2; Beta Dec 4; Gold recording Dec 5. Three Braintrust replies are separately due Nov 30. No instructor approval is inferred.

**Current native build · `godot-0.3.0` · schema 21.** The native Godot game supports two players on one keyboard or P1 on keyboard and P2 on gamepad. P08 adds seeded matched response delays and usage telemetry for Scripted and Agent comparisons. [Run the native game, controls and tests](godot/README.md) · [Matched-delay setup](godot/README.md#matched-response-delay-sessions) · [Migration/parity criteria](GODOT-MIGRATION.md) · [Native verification](evidence/GODOT-NATIVE-2026-11-28.md).

Open `godot/project.godot` in Godot 4.5.2 and press F5, or run `.\tools\run-godot.ps1`. Native tests: `.\tools\test-godot.ps1`. Existing Web files and the notes below remain the historical reference; `npm start` launches that reference, not the current native target. Physical two-human/gamepad and live model acceptance remain pending.


**Latest: `p07-0.17.0` · export schema 18.** Setup now defaults to the three-personality dialogue pilot: Nico (curious), Theo (cautious), Ava (habitual), returning daily. Greet at a seat, choose between two replies (P1 F/G; P2 Numpad 1/2 or LB/RB), persuade through explanation or respect the original order, then confirm. Real delivery feedback supports next-day memory citations. Scripted mode works without credentials; Agent mode supports generated current reactions and legal decisions through the private adapter. Live model acceptance remains pending. [Pilot behavior, setup and verification](P07-DIALOGUE-PILOT.md). Earlier build notes below are historical.

## Solid map and circulation update

**`p07-0.16.0` · November 28, 2026 · map `compact-colliders-v1` · export schema 17 · 109 automated checks pass.** The map is now **1240×900**. Three evenly spaced tables are centered across the dining room; the bar and equipment have been repositioned to use the narrower floor. The opening immediately left of BAR 1 is **208 pixels / two bar-grid cells wide**, connecting the work floor to the dining room.

All visible equipment, five work slots, seven bar/POS cells, counter return and three tables are solid. Both human players and player Agents obey the same furniture and boundary collisions. Agents navigate around furniture on the shared floor, carrying drinks through the opening to distant tables and returning dirty cups to the sink. Each interaction has an accessible floor approach. Three customers per day, full-page planning and the deferred Tutorial entry remain. [Collision, circulation and browser verification](evidence/P07-solid-map-2026-11-28.md).

## Full-page planning update

**`p07-0.15.1` · November 28, 2026 · 105 automated checks pass.** Daily menu/purchasing is now a standalone screen matching **Set up your bar**, with the shared full-page panel style, responsive ingredient cards and live cash/purchase/remaining-budget figures. The bar and gameplay diagnostics appear after both players confirm. Each following day returns to the same planning screen.

Use menu previous/next buttons, ingredient −/+ buttons and individual confirmation buttons, or type quantities directly into the number fields. Tab navigates normal controls. With the page background focused, P1 uses W/S to select, A/D to change and E to confirm on the Confirm row; P2 uses arrows and Enter. Independent player cursors are visible in the HTML screen. Existing gamepad planning controls remain. Planning has its own Pause, Export and Back to Set up controls. An edit still clears both confirmations; budget and stock rules are unchanged.

**Tutorial · Coming soon** is a disabled setup entry only. Tutorial content and behavior remain deferred until the control scheme is finalized. [Planning screen verification](evidence/P07-planning-screen-2026-11-28.md).


**November 28 P07 implementation (`p07-0.15.0`, export schema 16):** Agent customers now use a private local model adapter, constrained dialogue selection, strict reply validation, three-second fallback, stale-result rejection, personal patience suspension and enforced request/token/cost bounds. Scripted mode needs no credentials. [P07 setup, decisions and acceptance](P07-ACCEPTANCE.md). Automated mocked-provider and HTTP checks pass; live model/pricing preflight and human acceptance remain pending. This supersedes earlier “P07 not connected” descriptions below and does not imply instructor approval.

**A two-player cooperative bar-management game.**

You and a friend run a bar for one week, feeling achievement and fellowship as you coordinate to get through each rush together.

This repository contains the proposal and the runnable **P06 regular-history seven-day prototype**. Two players share purchases, menu choices, drink ownership, stock, and one cash ledger.

## Bar grid and POS baseline

**`p06-0.14.0` · map `bar-grid-pos-v1` · schema 15 · 97 tests pass.** The widened counter uses **seven 104×104 grid cells**: four customer seats across the top, then two customer seats and **POS TERMINAL** down the right side. POS occupies the bottom right cell and is never assigned to a customer. Three independent dining tables and three daily visitors remain.

Walk to POS from inside Shared Work Area and press **E / Enter / gamepad A**. Its in-game panel shows **live stock and cash**, edits the current menu and executes **End Shift**. Keyboard: P1 W/S + E, P2 arrows + Enter; Esc closes. Gamepad: D-pad/stick + A, B closes. Mouse buttons work too. The operator stays at the terminal while the teammate and shift clock continue.

Menu edits apply to **new arrivals**; existing requests, recipes and prices remain intact. End Shift **immediately stops arrivals and settles the day**. Unfinished orders leave, consumed ingredients become waste, rent is charged once and dirty cups persist into the following day. The receipt records early closing and the actual closing time. [POS rules, validation and browser evidence](P06-POS-ACCEPTANCE.md).

## Complimentary-water baseline

**`p06-0.13.0` · map `island-dining-v3` · schema 14 · 92 tests pass.** A separate **WATER TAP** now sits beside SINK. Take a spare empty glass at GLASSES with **P1 R / P2 Right Shift / gamepad X**, then **E / Enter / A** at the tap and again at the guest's seat. E at GLASSES also gives a spare when there is no confirmed order awaiting a glass. An untouched glass already taken for a ticket can be filled at the tap; that ticket returns to glass retrieval.

When the guest's patience meter is **50% or lower**, complimentary water restores **20 seconds**, once per visit. It is free, uses no soda/ingredients and does not complete the ordered drink or award familiarity. Early/repeated/expired-customer attempts leave the water in the player's hand. Existing closing/overtime limits still apply.

The water cup remains with the guest. On departure it joins the formal drink's dirty cup, and **every cup must be collected and washed** before the seat becomes Clean. This also applies when the guest leaves without receiving the ordered drink. Player Agents can fill/serve an inherited spare glass and clean all cups; they do not proactively select this optional tactic. [Water rules and verification](P06-WATER-ACCEPTANCE.md).

## Island layout baseline

**`p06-0.12.0` · map `island-dining-v2` · 1440×900 · 3 customers/day.** The single continuous scene has **Dining Area above** and **Shared Work Area below**. The island has one upper-edge bar seat and one right-edge bar seat; three independent tables line the upper perimeter.

Guests enter, reserve an available **bar seat first**, and use a dining table when the bar is full. They follow waypoints through public aisles, avoiding the work area and table furniture. **Take orders at the guest's seat** with E / Enter / gamepad A, then remember the customer's drink and seat. Bar delivery/collection works from inside the work area; dining-table delivery/collection requires leaving it and approaching that table. Each order/seat/payment preserves the customer ID and seat mapping.

All seats use **Empty → Occupied → Eating → Dirty → Clean**. Empty and Clean are available. Taking away a dirty cup leaves its seat Dirty until the cup is washed at SINK. The existing preparation, recipe selection, multiple cups, weekly familiarity and unified setup remain. Export schema 13; player Agent v6 uses the same seat interactions. Customer-model integration remains pending P07.

**87 automated checks pass**, including full-week 21-delivery/21-wash regression, bar-first overflow, near/far service zones and obstacle-avoiding customer routes. Actual browser inspection confirmed the upper/lower layout, human ordering at the upper bar from the work area, and the first three arrivals mapped to BAR 1, BAR 2 and TABLE 1. [Acceptance and evidence](P06-ISLAND-ACCEPTANCE.md).

## Historical dining-room build (superseded)

Current build **`p06-0.11.0`**, **85 automated checks pass**, map `dining-room-v1`: the floor expands from 960×480 to **1440×720**, with **two dining tables** and **three visitors per day**. This is the development workload baseline. Older eight-visitor and counter-delivery notes below describe historical builds.

Greet, listen and confirm at ORDER. The customer independently selects a clean table and walks there. Remember their drink and table: seated figures and active-order summaries do not repeat the request, and cups show the drink actually made without a recipient label. Choose a recipe with the selectors, **P1 C**, or **P2 Numpad 0** before measuring at INGREDIENTS. Multiple confirmed orders and cups can coexist. Serve using **E / Enter / gamepad A** beside the customer's table; wrong tables and drinks cannot pay. Use SINK to discard a mistaken drink and remake it.

After ten seconds of drinking, the customer leaves a dirty cup. Interact at the table to collect it, then interact at SINK to wash. **The table becomes available only after washing.** Carry one cup at a time. Dirty tables and carried dirty cups persist into the following day if cleanup is neglected; New game resets them. Closing permits cleanup during the existing 30-second overtime limit. Remaining guests leave by that cutoff.

Player Agents use the same seating, preparation, delivery and washing actions (`local-service-agent-v5`). Customer Agent remains the disclosed script fallback until P07. The 20-profile catalog remains, but the reduced three-slot daily schedule no longer promises visits from all 20 during a week. Human route/readability and workload tuning remain to be playtested. See [dining acceptance and evidence](P06-DINING-ACCEPTANCE.md).

## Unified game setup

The current build opens on the in-game setup screen. Choose Player 1, Player 2, customer mode and 1–7 days together, then **Start game**. The service interface appears after starting. **New game / settings** returns to this screen; export before resetting.

Customer mode defaults to **Scripted**. **Agent · Script fallback preview** records the requested Agent configuration, but currently runs authored customers until P07 is connected. The setup and session summary disclose this fallback. Exports and session-start records include `requestedCustomerMode`, actual `customerMode: authored`, and `customerFallbackReason`; player Agents remain the local deterministic controllers. Settings are locked for each run.

## Run P06

**Customer-system test — November 27:** [Current-build test report and raw browser trace](evidence/P06-customer-system-test-2026-11-27.md). All 21 profiles validate; **77 automated checks pass**. A complete two-day Agent/Agent browser run produced 16 paid orders, eight verified memory replies, eight name reveals and $70 profit, with no losses or captured console errors. Human usability acceptance remains separate.

**Latest `p06-0.10.0` — Stranger familiarity and 20 customers:** Every individual starts anonymous with familiarity **0**. Correct delivery adds **1** to shared team familiarity; **2** reveals their name across figures, conversation, queue and diary. Conversation, wrong drinks, expiry and decline award no familiarity. Twenty JSON-authored individuals differ in preferences, alcohol restrictions, phrasing and recommendation limits. Paired-day arrival cohorts allow repeat visits; familiarity lasts for the week. Trust still controls recommendation acceptance separately. Export schema **11**. **76 local tests passed**, including HTTP delivery of every profile. Visual acceptance of this build is pending. See the [20-customer roster and rules](CUSTOMER-PROFILES.md) and [validation evidence](evidence/P06-stranger-familiarity-2026-11-27.md).

**Latest `p06-0.9.1` — JSON customer profiles:** [Rowan](src/data/customers/rowan.json), [Mina](src/data/customers/mina.json), [Jules](src/data/customers/jules.json) and the [walk-in archetype](src/data/customers/walkin.json) now define preferences, hard restrictions, ordering style, voice, dialogue templates and interaction limits. The game reads validated JSON directly. A customer-context builder supplies only the active customer's profile, own verified history and legal response choices for future P07 agents. [Structure, agent usage and editing guide](CUSTOMER-PROFILES.md). Run `npm run validate:customers`; **74 tests pass**, and actual browser startup with JSON modules passes. Earlier build notes below are historical.

**Latest `p06-0.9.0` — November 27:** Rowan, Mina and Jules now return with engine-verified service history, explicit trust/acceptance rules, hard restrictions and a shared diary. Greet, listen, then optionally suggest **1: Gin, 2: Highball, 3: Water** before confirming. **J** opens the in-bar diary without pausing. Three suggestions maximum per visit; rejected suggestions preserve the current ticket. Only actual outcomes enter memory. New week resets relationships.

Run `npm start` and open the printed local URL; choose **2+ test days** for return encounters. **69 local checks pass**, including a verified earlier service changing Mina's later legal response, restriction/deadline cases, full-week Agent regression and HTTP resources. Actual browser smoke confirms the bar and diary overlay render. Human relationship/readability acceptance remains pending. [P06 rules, evidence and acceptance steps](P06-ACCEPTANCE.md). Build `p06-0.9.0`, export schema **10**; customer responses are authored, with model integration planned for P07. All earlier build notes below are historical.

## P05 development history

**Latest `p05-0.8.2` — November 27:** Orders start with a short speech-bubble conversation. At ORDER / SERVE, press **E / Enter / gamepad A** to greet, press again to hear the customer's menu drink, then press again to confirm the ticket. Requests remain hidden in customer/ticket/queue labels until the reply. Either player can continue the conversation; Agents use the same interactions with 1.5 seconds between turns. Patience continues throughout. **61 local checks passed**; screenshot acceptance remains pending. See [conversation evidence](evidence/P05-ordering-dialogue-2026-11-27.md).

**Latest `p05-0.8.1` — November 27:** Numbered customer figures now appear at ORDER / SERVE, with their requested drinks. Arrival numbers remain fixed as the queue advances and continue across the week. Tickets, queue rows and cups show the same customer number. Delivery validates the front customer, order, cup and actual recipe before payment; payments and cup history record the recipient. The one-active-order scope remains. **59 local checks passed**, including different queued recipes and teammate delivery. Screenshot acceptance is pending: the in-app browser could not connect to the local preview.

**Latest `p05-0.8.0` — November 27:** [Five-slot workbench and daily planning](evidence/P05-workbench-planning-2026-11-27.md). HANDOFF is removed. Put cups into any of five WORKSTATION slots with **P1 R / P2 Right Shift / gamepad X**; **E / Enter / A** processes a placed cup. Cups preserve their own progress when transferred and can be removed for sink disposal at any stage. Tools remain future work; one active order remains the scope.

Daily menu and purchasing are available **inside the game**, with independent player cursors: P1 W/S selects and A/D changes; P2 arrows; E/Enter confirms on the Confirm row. Mouse controls remain beside the stage. **No planning countdown:** both players, including Agents, must confirm the same plan; any edit clears both confirmations. Agent v4 can propose a plan and respects human edits. Export schema 9, map `five-slot-workbench-v1`. **57 local checks passed; visual acceptance is pending because browser access was unavailable.** Earlier entries below are historical.

**Current map build `p05-0.7.0`:** [November 26 blockout and verification](evidence/P05-map-blockout-2026-11-26.md). Seven rectangles follow the creator's perimeter layout: glasses and ice left, workstation top, ingredients and sink bottom, order/serve and handoff right. Approach a rectangle to highlight it, then interact. Collect/measure at INGREDIENTS; shake, pour, and garnish at WORKSTATION. Areas are walkable in this test. Geometry is centralized in `src/map.js` for later artwork replacement. **55 local checks passed**; creator route/difficulty acceptance remains pending. Export records map `perimeter-blockout-v1`. The v0.6 entry below describes the previous layout.

**Current build `p05-0.6.0`, export schema 8:** [Human/Agent log analysis and resulting changes](evidence/P05-human-agent-week-2026-11-25.md). Agents proactively receive and retrieve glasses by proximity, with a bounded courtesy window for a closer human, and stop retrying missing ingredients. Eight visits are scheduled daily. Choose **1–7 test days** before Start (seven by default). Short runs finish at normal settlement and are labeled tests.

At measurement, human players can choose a recipe; **Match ticket** is the default. An incorrect drink turns red and cannot be served. Carry it to **SINK** and interact to discard, then fetch a fresh glass and remake. Materials are not refunded and customer patience keeps running. Select Match ticket before remaking. No per-player task/plan/target UI has been added. The bar still handles one active drink at a time. Local verification: **51 checks passed**; a new human acceptance run remains pending.

**Recorded P05 evidence:** [Agent/Agent timed-week review](evidence/P05-agent-week-2026-11-25.md), build `p05-0.5.0`, seed `3608632556`: 42/42 paid orders, seven successful midnight/overtime completions, $268 cash/$168 profit, consistent ledger and stock. This run does not exercise expiry, queue saturation, failed overtime or human pressure; it retains an 80/20 action split.

Run `npm start` with Node.js 22+ and open [the local preview](http://127.0.0.1:4173/). Choose the two controllers and start. Plan the menu and purchases within 45 seconds, or open early with both Ready votes.

During the 20:00–00:00 shift, confirm the front ticket at **Front Counter**, retrieve a glass at **Glass Rack**, add ice at **Ice Freezer**, then measure, shake, pour and garnish at **Workstation**. Return to **Front Counter** to serve. Players can pass the drink or use the tray. The queue shows individual patience. At midnight, a confirmed ticket can finish during up to 30 seconds of overtime, while its patience keeps running.

See [P05 acceptance](P05-ACCEPTANCE.md) for timing, settlement, and playtest cases. Run `npm test` to check the current build.

## G2/G3 review entry — historical November 25, 2026

**Current evidence is partial:** P02/P03 keyboard acceptance and 31 local deterministic/resource-loading checks support input, controller selection, rule-based player agents, ownership, and accounting. A creator-reported [coordination finding](evidence/P04-agent-coordination-2026-11-25.md) led to the fixed-tray policy. Human visual retesting, timed pressure, customer agents, live comparison, external playtesting, and independent production-agent handoff evidence remain pending. A local workflow definition is not a passing CI run.

The course requires submission in **`columbia-university-ai-games/final-Annniway026`**, using the last push to `main` before the post deadline. This personal development repository is not that destination. The final-repository access check returned 404 on November 25; existence/access and the actual post deadline need confirmation. No remote has been replaced or course repository created by this update.

| G2/G3 item | Location / status |
| --- | --- |
| 3–5 minute first-playable recording | Not yet supplied; see the [recording/evidence checklist](G2-G3-REVIEW.md) |
| Update GDD and Configuration, dated Changes since G1 | [GDD](INITIAL-GDD.md), [Configuration](INITIAL-CONFIGURATION.md) |
| Complete role coverage | [coverage-map.md](agent-team/coverage-map.md) |
| Two tailored starter agents | [Adaptation contract and executable-evidence gaps](agent-team/starter-agent-contracts.md) |
| Routed handoff and human decision | [H001 scaffold, not an executed handoff](agent-team/handoffs/H001-pressure-review.md) |
| Additional agent origin notes | No added production agents asserted; two dated friction instances required before adding one |
| Initial external Playtest Log | [Pending session record](evidence/INITIAL-PLAYTEST-LOG.md) |
| Deterministic checks and CI | [Local result](evidence/2026-11-25-local-checks.md), [workflow](.github/workflows/deterministic-tests.yml); remote run pending |
| Budgeted live evaluation and agent/baseline trace | [Evaluation record and bounds](evidence/LIVE-EVALUATION.md); no live trials yet |
| Tracker and Alpha/Beta/Gold acceptance | [Production tracker](PRODUCTION-TRACKER.md); proposed baseline, not G3-approved |
| Weekly PPP and updated risks | [PPP](production/PPP-2026-11-25.md), [Risk Register](RISK-REGISTER.md) |
| Gate decisions | Required issue in the designated course final repository; URL pending |

## P04 development history

**Expanded-loop evidence (`p04-0.5.0-prep`):** [Agent/Agent eight-stage run review](evidence/P04-expanded-agent-week-2026-11-25.md). Fourteen orders complete correctly; final cash is $95 with -$5 profit. The review separates functional completion from the missed economic objective and highlights an 80/20 action split and untested unfinished-drink transfer. Historical fixed-recipe $184 runs below are different scenarios, not expected outcomes for random arrivals.

**Recorded mixed-control evidence:** [P1 keyboard / P2 Agent full-week review](evidence/P04-human-agent-week-2026-11-25.md) confirms 49 paid orders, 47 cooperative tray deliveries, two human direct deliveries, $506 ending cash/$406 profit, and valid inventory/ledger. It also identifies 43 rejected human attempts and a missing-garnish/feedback question. Participant eligibility and consent are not supplied, so this is not the required external playtest.

**Recorded automatic-run evidence:** [Complete Agent/Agent browser log review](evidence/P04-agent-week-2026-11-25.md) confirms seven days, 14 completed tray handoffs, $184 final cash/$84 profit and no sampled following regression. Mixed human/Agent acceptance and the course's external playtest remain separate.

Run `npm start` with Node.js 22+ and open `http://127.0.0.1:4173`. **Before every game/test**, choose each player's controller in **Who is playing?**, then select **Start game / test**. Both default to Human/Keyboard. All four human/agent combinations are supported; P2 also retains optional human gamepad input. P1 keyboard uses WASD + E, Q to pass. P2 keyboard uses arrows + Enter, Slash to pass.

Controller choices stay fixed for that week. **New week / change players** returns to setup and clears the old session, so export first. No simulation or purchases occur before Start. Pause and window focus suspend both automated planning and service.

The player Agent is **`local-service-agent-v2`**, a deterministic local rule-based bartender, not a language model and not the proposed customer agent. It uses public observations and the same movement, interaction, handoff, stock and payment validation as a human. It makes no API calls. Human keypresses do not steer an Agent-selected player.

In mixed sessions, the human manages shared purchases/menu, manual orders, closing, and next day. Click only the human player's Ready button; the Agent confirms its own Ready automatically afterward. There is no pre-session task assignment or task-swap control. Human station use and direct passing remain legal; an Agent yields when it observes a human starting preparation in the same frame.

Task/next-step labels and destination markers have been removed at the creator's request. The internal policy still uses separate fixed tray approaches and returns to MIX after staging rather than following a moving teammate. Solid-body collisions remain unimplemented. Diagnostic intent records stay in JSON exports but are excluded from the on-page log.

With **two Agents**, the test policy buys for two Gin & Tonic orders daily, readies both players, stages/picks up through TRAY and serves, closes, and advances to the next day automatically. It is a reproducible test policy, not an optimized strategy or proof of player enjoyment.

Build **`p04-0.4.3`**, export schema **6**. Session start and JSON export record controllers and policy, without a user-selected team assignment. Export-only `agent_intent` records support diagnosis. Service actions identify the acting player's controller; automatic week actions identify their actor. Keep human/human, mixed, and agent/agent runs separate when interpreting results. See [P04 acceptance](P04-ACCEPTANCE.md).

Choose a menu and purchase quantities, then click both Ready buttons. During service, customers automatically request random drinks from the active menu. Prepare at MIX, pass or use TRAY, and deliver at SERVE. Close shift to review the receipt, then plan the next day. Finish seven days with at least $30 profit. Export JSON before New week clears the session.

P04 uses untimed planning, automatic random customer requests, manual closing, and zero tips. A yellow ! above SERVE marks a waiting customer. P05 adds timed pressure and queues. All money is integer game dollars; stock costs, sales and rent use whole-dollar values. No save/resume or persistent best score is implemented.

`npm test`: **31 automated checks pass**, including real local HTTP delivery of styled HTML/CSS/all modules, absence of removed UI, hidden diagnostic intent text, the post-pass regression, fixed tray approaches, same-frame human priority, controller isolation, full Agent/Agent week, mixed handoffs, and accounting. The HTTP test needs permission to connect to a loopback port. Visual retesting and physical gamepad testing remain pending.

### Plain-text or blank game page

The [November 25 browser smoke check](evidence/P04-browser-smoke-2026-11-25.md) confirmed the current styled setup, successful Start/reset and drawn bar/avatars without task/target overlays. This does not identify the exact cause of the earlier reported plain-text page or replace human gameplay acceptance.

Run `npm start` from this directory and open **http://127.0.0.1:4173/** or `/index.html`. Do not double-click the HTML file: browser module loading needs the local preview. Both entries serve HTML, with CSS/JavaScript using proper content types; relative resource paths also support compatible static hosting under a subdirectory. Restart an old server and refresh. Direct file opening or resource failure now shows an explicit startup message. If the issue persists, retain the exact URL and message; local serving checks are not visual acceptance.

## P02 input baseline (historical)

P03 uses the same independent movement and input streams. P02's separate station acknowledgements remain covered by core regression tests; the current app uses service actions at those stations.

Run `npm test` for automated input and app-wiring checks. See [P02 setup, acceptance steps, evidence limits, and pending hardware checks](P02-ACCEPTANCE.md). **Keyboard acceptance passed** based on the creator's test and [reviewed session JSON](evidence/P02-keyboard-test.md): simultaneous movement and two same-frame dual interactions. Physical gamepad acceptance remains pending. This is a browser Canvas spike; Cocos remains a candidate. Instructor feedback is still pending; this work does not imply G1 approval.

## Pitch and project documents

| Material | Link | Contents |
| --- | --- | --- |
| Pitch deck | [Download the PowerPoint](SipDiary2-Pitch.pptx) | Twelve editable slides with English speaker notes for a presentation of approximately 4–5 minutes |
| Update GDD | [Read the Game Design Document](INITIAL-GDD.md) | Dated Changes since G1, current evidence limits, cooperative loop, pressure, agent hypothesis and design targets |
| Update Configuration Document | [Read the Configuration Document](INITIAL-CONFIGURATION.md) | Current P04 runtime, proposed agent contract, production-role gaps, checks and future limits |
| Historical Initial Project Plan | [Read the G1 plan](INITIAL-PROJECT-PLAN.md) | Original estimates and P02–P04 notes; [production tracker](PRODUCTION-TRACKER.md) supersedes the old dates |

**Recording:** Pending. The 3–5 minute recording has not been added. GitHub may require downloading the PowerPoint to view its slides and speaker notes.

## Players and intended experience

The game is for friends who enjoy coordinating under pressure. Its primary motivation is **challenge**, supported by **fellowship**. A useful playtest signal would be teammates starting another week to beat their previous profit and explaining the new strategy they want to try.

The design pillars are shared responsibility, flexible coordination, readable consequences, and relationships through service.

## Core loop

Before each shift, both players plan the menu and purchase supplies together.

1. **Act:** Read a customer request, recommend a drink, and divide conversation and preparation work.
2. **Respond:** The customer reacts. Preparation consumes stock, time advances, and delivery produces payment and service feedback.
3. **Interpret:** Assess preferences, trust, remaining supplies, queue pressure, and time until closing.
4. **Next action:** Change a recommendation, prioritize an urgent order, or redistribute tasks.

At closing, review profit, waste, and customer responses, then adjust the next day's plan. The shared weekly result gives the team a reason to try again.

## Pressure and cooperation

Two visible systems create pressure: the shift clock and each customer's patience. The proposed clock runs from 20:00 to 00:00 over 120 active seconds. Customer patience starts at admission and continues until delivery, with initial budgets of 60 seconds and later budgets of 45 seconds. Waiting lowers tips; expiry loses the order.

Players can respond together by changing responsibilities. One can deliver a finished drink before its customer leaves while the other handles the next recommendation. Pause freezes the simulation. Waiting for an AI response suspends only that customer's patience; the shift and other service continue.

These numbers are initial tuning assumptions, not established difficulty. The GDD and Configuration Document specify the detailed pause, warning, closing, overtime, and comparison rules.

## Customer agents and comparison

A customer agent receives its character, its own verified service history, current permitted observations, and legal response choices. It proposes a short response within those limits. The engine validates the result and controls money, stock, clocks, trust, and persistent memory. Invalid, late, or unavailable responses use authored fallback.

**Hypothesis:** Specific responses to prior service will help teammates recognize regulars, share what they know, and adapt recommendations together.

The comparison uses scripted customers with preset dialogue and branches, including the same underlying memory and trust mechanics. It tests whether generated expression adds useful discovery beyond those authored branches. If the baseline works equally well, the project can retain verified relationships and simplify customer presentation.

## Initial scope and approval request

The proposal includes two simultaneous local players, one bar, a small menu, finite stock, seven shifts, a limited cast of returning customers, and an agent/scripted comparison. Online matchmaking, decoration, staff management, and a branching campaign are excluded. Extra variants and visual polish are the first cuts.

**Approve** would authorize this bounded cooperative prototype and comparison. A **Hold** would require corrective evidence such as an input demonstration, a smaller scope, a validated customer response contract, or a fairer observable test.

## Open questions and planned roles

Open questions are marked in each document. Review and Alpha/Beta/Gold dates were supplied on November 25. Remaining questions include the actual post cutoff, course-repository access, available hours, actual earlier concepts, target input hardware, model/provider selection and prices, timing balance, and asset provenance. Budget figures are planning estimates, not measured results or vendor quotes.

Planned development-assistance coverage includes design critique, gameplay implementation support, customer-agent integration support, QA/evaluation support, and documentation/attribution support. These are planned roles rather than completed assignments. The human creator owns design decisions, integration, scope, and acceptance. In-game customer agents have no development permissions.

## References and attribution

[Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) informs the ordering, preparation, payment, and shop-economy structure. [Overcooked! 2](https://www.team17.com/games/overcooked-2) informs cooperative task division. SipDiary 2 changes the setting and emphasizes shared recommendations and regular-customer relationships in a stable bar.

This repository does not include reference-game media or code. Potential reuse from the earlier SipDiary requires individual compatibility and provenance review. See [GDD Section 18](INITIAL-GDD.md#18-references-reuse-and-attribution) for the detailed source and terms register.

**November 25 update (v0.4.4):** P04 passed per creator report. Requested follow-ups add automatic random orders from the active menu and a waiting-customer ! at the front counter. Manual order buttons are removed. Agent tests use the same arrivals; results vary by drink requests. Follow-up playtest steps are in [P04 acceptance](P04-ACCEPTANCE.md).

**Preparation expansion before P05:** The active build now requires receive at FRONT COUNTER → GLASS RACK → ICE FREEZER → WORKSTATION (measure, shake, pour, garnish; four separate presses) → FRONT COUNTER to serve. The map and ticket show the route. Pass/TRAY work with unfinished drinks too. Agents follow the same steps. Glasses/ice are free; ingredients are deducted at measurement and garnish. See [expanded rules and playtest](P04-ACCEPTANCE.md).
