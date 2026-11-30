# SipDiary 2 — Update Game Design Document

**November 30 native update:** The default Personality Pilot unlocks eight drinks across seven days. New drinks have illustrated preparation cards before each day's planning. [Unlock sequence and rules](agent-team/tasks/daily-drink-unlocks.md) supersede the November 28 deferral for drink progression and recipe cards.

## Changes since G1 — November 28, 2026 (current status)

Current target: **pure Godot/GDScript `godot-0.2.0`, schema 20**, checkpoint `9472241`. This section supersedes older runtime/status statements below; those entries retain dated development history. [Review/evidence matrix](G2-G3-REVIEW.md) · [native instructions](godot/README.md) · [proposed production baseline](PRODUCTION-TRACKER.md).

- Implemented: shared planning, two local input streams, solid furniture/navigation, multi-cup preparation and handoffs, seated service, dirty-cup cleanup, POS, stock/ledger, seven shifts and results. Godot replaces the earlier browser target by creator decision.
- Verified histories, Nico/Theo/Ava dialogue pilot, Scripted/Agent modes and bounded native HTTP customer adapter are implemented. Engine-owned legal outcomes, timeout/stale-result/budget fallback remain separate from model prose. No real provider contribution is established by mocked checks.
- Pilot now has six cocktails plus Sparkling Water; Standard retains the original catalog for parity. [Six-cocktail validation](evidence/GODOT-SIX-COCKTAILS-2026-11-28.md) records 245 domain and 20 synthetic scene checks; [native evidence](evidence/GODOT-NATIVE-2026-11-28.md) records baseline parity, week simulations and renders. These support rule correctness, not external-player experience.
- Prototype findings led to seat-based delivery, persistent cleaning, collision-aware routes and explicit dialogue agreement. Creator mixed-play traces informed earlier coordination changes; no qualifying outside-course playtest is recorded. The claim that generated customer expression improves the next shared decision remains an open hypothesis.
- Still missing: real model/scripted comparison with cost/failures, consented external log, two tailored starter executions and routed human-decided handoff, remote passing CI evidence, recording and designated course-main submission. Physical two-person/gamepad acceptance is pending.
- Proposed scope keeps the implemented service/history loop. Progressive drink unlocks, acquired-clue recommendation redesign and full tutorial are deferred. G2/G3 instructor decisions and remaining human hours are unknown; this is Update, not an approved Final baseline.

**Native migration update · November 28, 2026:** The current target is pure Godot/GDScript with a pixel-art UI. The creator confirmed same-keyboard two-player and keyboard + P2 gamepad acceptance. [Native run/controls/tests](godot/README.md) and [migration evidence](evidence/GODOT-NATIVE-2026-11-28.md) supersede historical browser-only or engine-migration exclusions below. Physical-device and live model acceptance remain pending.

**November 27 grid/POS revision (`p06-0.14.0`):** Widened the island into seven grid cells: four upper seats, two right seats and bottom-right POS. The nearby operator opens an in-game panel with live inventory, current-menu editing for new arrivals and immediate End Shift settlement. Existing orders retain their recipes; dirty cups persist after closing. Map `bar-grid-pos-v1`, schema 15, player policy v8; 97 tests pass. [Current rules and evidence](P06-POS-ACCEPTANCE.md).


**November 27 complimentary-water update (`p06-0.13.0`):** Added WATER TAP beside SINK and spare glasses. At ≤50% patience, a complimentary water serving restores 20 actual waiting seconds once per visit. It is separate from formal drink preparation/payment/familiarity. All used water and drink cups must be washed before the seat reopens. Map v3, schema 14, player policy v7; 92 tests pass. [Rules and evidence](P06-WATER-ACCEPTANCE.md).


**November 27 island-layout revision (`p06-0.12.0`):** Upper Dining Area / lower Shared Work Area replaces left/right rooms. Two bar seats on the upper/right island edges provide service from inside the work area; three perimeter tables require leaving it. Guests reserve bar seats first at arrival, then overflow to tables, and order at their seats. Unified seat states: Empty → Occupied → Eating → Dirty → Clean. Map `island-dining-v2`, schema 13, player policy v6; three daily guests remain. [Current rules and acceptance](P06-ISLAND-ACCEPTANCE.md) supersede the prior dining-room layout below.


**November 27 dining-room development update (`p06-0.11.0`):** Creator requested a larger dining map, self-selected seating, memory-based table delivery and dirty-cup collection/washing. Current default is **three customers per day**, two tables and a 1440×720 floor. Multiple active orders/cups can coexist. Seats remain unavailable until the cup is collected and washed at SINK; neglected dirty state persists across days. Export schema 12; player policy `local-service-agent-v5`; customer-model integration remains future P07 work. [Rules, acceptance and evidence](P06-DINING-ACCEPTANCE.md) supersede older eight-arrival, single-active-order and counter-delivery runtime descriptions below. Workload, route length and human readability still need creator playtesting.


## November 27 P06 implementation update

Current build **`p06-0.9.0`**, export schema **10**. Three regulars (Rowan, Mina, Jules), stable identities with unique arrival numbers, legal recommendations, verified per-customer history, clamped trust and a shared diary are implemented. See [P06 acceptance](P06-ACCEPTANCE.md) for the complete profile, acceptance, service-delta and return-probability tables; these resolve **CFG-03** for this runtime. Trust starts at 1. Hard alcohol-free restrictions override all trust values. The diary exposes only heard clues and factual outcomes; full diagnostics remain in exports.

Players keep P05's greet → listen → confirm flow and five-slot preparation. Before confirmation, suggest a menu drink with 1/2/3 or the service buttons (at most three per visit). Accepted choices update the ticket; rejected choices preserve it. J toggles the in-bar diary without pausing. Days 1–2 reserve visits 4–6 for the regulars if admitted; subsequent occurrences use explicit trust-dependent chances. Relationship memory retains three completed encounters per regular plus structured outcome counts, resets each week, and never ingests dialogue prose. Returns cite this customer's verified outcome IDs only. All menus retain preferred Water as a legal option.

**69 automated checks pass**. Browser smoke confirms the P06 bar, ordering bubble and diary overlay render and service keeps running while reading. Human two-day recommendation/readability acceptance remains pending. Customer-model calls, a customer-mode comparison switch and provider fallback remain P07 work; current customers are authored. Historical runtime statements and open configuration tables below are superseded where this update specifies implementation.


Version: 0.2 · Updated November 25, 2026; original design November 15

Status: G2/G3 Update; demonstrated subset and proposed production scope distinguished below
Design owner: Project creator  
Target: Browser-based, local two-player cooperative bar management

## Changes since G1 — November 25, 2026

**November 27 revision, `p05-0.8.0`:** [Workbench and planning rules/evidence](evidence/P05-workbench-planning-2026-11-27.md). Independent HANDOFF is removed in favor of five workbench slots. Cups own progress and move without state reset; take/place is separate from processing. Shake/pour/garnish act on a placed cup; any partial cup can be retrieved and discarded at SINK. Concrete tools and parallel orders remain excluded. Daily menu/stock selection is inside the game with separate player cursors and Agent actions. Planning has no timer; only both confirmations of the current plan open service, and any accepted change clears both votes. Fifty-seven local automated checks pass. Actual visual and outside-course acceptance remain pending; browser access was unavailable for this revision. This supersedes earlier timeout/handoff behavior.

**November 26 map revision, `p05-0.7.0`:** [Functional blockout](evidence/P05-map-blockout-2026-11-26.md). Seven rectangular walkable areas follow the supplied perimeter layout, leaving central shared floor. Proximity is measured to rectangle edges; the nearest area highlights and accepts interaction. Collect/measure moves to the bottom INGREDIENTS area, with shake/pour/garnish retained at the top WORKSTATION. The loop remains eight actions. Handoff positions move to the lower right. Art and furniture collision are deferred for this function test. Fifty-five local checks pass; an actual browser order completed through reception, collection, handoff, and delivery. Human route/difficulty acceptance remains open.

**P05 mixed-play revision, `p05-0.6.0`:** [Observed playtest and design response](evidence/P05-human-agent-week-2026-11-25.md). The supplied Human/Agent week completed 38 orders but assigned all reception/glass retrieval to the human and produced 1,366 Agent missing-stock rejections. The revised player policy chooses these steps by distance, takes initiative after a closer human's two-second courtesy window, respects fresh human interactions and cup ownership, and checks stock before interacting. Planned daily arrivals increase from six to eight while patience, queue limits, and shift duration stay fixed. Humans can choose a wrong recipe at measurement; wrong drinks must be discarded at a new sink and remade from a fresh glass, with no material refund or patience reset. Pre-session duration is now 1–7 days; short sessions are explicitly tests. One active drink remains the scope. Agent intents remain hidden in the page. Fifty-one local checks pass; improved human cooperation/difficulty is still a playtest question.

**Current playable build, P05:** Timed planning, 20:00–00:00 service, visible customer patience, and overtime now run on the eight-step preparation loop. Receiving at the front counter confirms the ticket. The [P05 acceptance record](P05-ACCEPTANCE.md) describes the implemented timing and verification. The P04 entries below describe earlier builds.

**Current UI direction, p04-0.4.3:** At the creator's request, setup now selects only controllers. Preparation/delivery definitions, swaps, task/next-plan text and target displays are removed. Fixed-tray anti-following behavior stays internal; diagnostic intentions are exported but hidden on the page. A reported plain-text page prompted relative resource URLs, explicit startup errors and a 31-check suite including actual local HTTP resource/type checks. Visual acceptance remains pending. This supersedes the historical displayed task/intent UI described below.

**P04 coordination revision:** A creator-reported playtest excerpt showed the empty-handed maker following the server after passing, with roughly 60–63 pixels between avatars, and reported unclear intentions. [Finding and verification](evidence/P04-agent-coordination-2026-11-25.md). Build `p04-0.4.2` adds explicit preparation/delivery agreement, fixed tray handoff positions, visible task/next-step/destination feedback, between-order swaps, and return-to-MIX behavior. These address a specific usability cause without claiming a completed outside-course playtest or proven fellowship. Player Agents remain local rule policies, distinct from proposed customer agents.

This living file keeps its original filename so existing links continue to work. This section governs implementation status; later design sections remain targets unless explicitly verified here.

| Change / finding | Evidence and limit | Design consequence |
| --- | --- | --- |
| Browser Canvas/JavaScript replaces the candidate Cocos scaffold for the current prototype | [P02](P02-ACCEPTANCE.md), [P03](P03-ACCEPTANCE.md), [P04](P04-ACCEPTANCE.md) | Retain the existing browser runtime for the proposed production slice; no engine migration before Gold |
| Simultaneous keyboard streams and cooperative pass/tray/delivery path have evidence | [P02 keyboard review](evidence/P02-keyboard-test.md), [P03 keyboard review](evidence/P03-keyboard-test.md) | Preserve two active players and shared ownership; physical gamepad support remains unverified |
| Seven-day purchasing, menu, stock, receipts, and accounting work in deterministic tests | [November 25 local checks](evidence/2026-11-25-local-checks.md); P04 is an uncommitted working-tree build | Keep the week/ledger system; do not infer external-player enjoyment or completed human P04 acceptance |
| P04 currently uses manual sequential orders, manual closing, no service clock/patience, and zero tips | [P04 acceptance/status](P04-ACCEPTANCE.md) and `src/economy.js` | Section 9 pressure rules are still proposed P05 work, not current behavior |
| P04 uses integer whole game dollars, not integer cents | `src/economy.js`, [updated configuration](INITIAL-CONFIGURATION.md#changes-since-g1--november-25-2026) | Keep whole-dollar accounting for the demonstrated build; decide/test fractional tips before changing money representation |
| Customer memory and in-game agent comparison remain unimplemented | No runtime customer-agent module or live trace found in the inspected working tree | The agent hypothesis is not confirmed. Protect verified-history recommendations in the proposed scope and test them before claiming G2 evidence |
| New combined review and production dates supplied | User-supplied G2/G3 assignment; [review index](G2-G3-REVIEW.md) | November 30 review, decisions by December 1, Alpha December 2, Beta December 4, Gold recording December 5 |

**G2 decision requested:** Approval to refine the demonstrated cooperative experience once an agent-integrated playable, external observation, CI run, and comparison trace support it. Current documents alone do not supply those missing results.

**G3 decision requested:** Approval of the proposed dated scope in the [production tracker](PRODUCTION-TRACKER.md), including explicit fallback triggers. The plan becomes Final only when the instructor approves G3 and the decision/baseline revision is recorded.

**Role coverage:** [agent-team/coverage-map.md](agent-team/coverage-map.md). All human accountability and current delegation gaps are explicit. [Risk Register](RISK-REGISTER.md) tracks evidence since G1. [Initial Playtest Log](evidence/INITIAL-PLAYTEST-LOG.md) separates observations from interpretations; no external session is claimed yet.

**Course repository:** Submission must live on `main` in `columbia-university-ai-games/final-Annniway026`. The current development remote is the separate personal `Sip_Diary2` repository. The course-repository lookup returned 404 on November 25; this does not distinguish missing repository from insufficient access. Resolve access without merging the earlier single-player project. The post deadline itself was not included in the supplied text.

## 1. Document status and design authority

This document specifies the proposed cooperative version of SipDiary. It is a design target, not a claim that all features exist. The inspected `cocos-last-call-week/README.md` describes a seven-day, single-player bar game with drink preparation, customer patience, and accounting. That work is a candidate foundation. Simultaneous two-player input, shared planning, limited-stock purchasing, persistent customer relationships, and generative customer behavior require implementation or verification for this version.

**Labels:** **Decision** means a working choice for this prototype; **Hypothesis** means a claim to test; **Tuning** means a provisional numeric value; **OPEN** means an unresolved question. Working choices remain revisable after evidence from playtests.

This GDD covers experience, mechanics, systems, evaluation, and scope. The separate [Update Configuration Document](INITIAL-CONFIGURATION.md) distinguishes current runtime from proposed model/provider, prompts, schemas, credentials handling, and production delegation. Reader Section 5.2 was inspected November 25; executable role artifacts and actual use/evaluation evidence still need completion.

## 2. The X and high concept

**The X:** You and a friend run a bar for one week, feeling achievement and fellowship as you coordinate to get through each rush together.

SipDiary combines short service encounters with daily business decisions. Two players share a menu, stock, earnings, and a reputation with regulars. During a rush they exchange information, recommend drinks, prepare orders, and change responsibilities as bottlenecks develop. Between shifts they discuss what worked and plan the next day.

The distinctive opportunity is a connection between cooperation and customer memory: remembering a regular is useful because that knowledge changes what the team recommends and how it allocates attention.

## 3. Intended players and motivation

**Audience:** Pairs of friends who enjoy manageable pressure, short planning discussions, and improving a shared result. No real cocktail knowledge is required; every recipe and ingredient property is available in the game. The classroom prototype is designed for adult playtest participants.

**Primary motivation: challenge.** Players learn to coordinate more effectively and pursue a higher weekly net profit. **Supporting experience: fellowship.** Recovering from mistakes together and recognizing each other's contribution should make the result feel shared.

**Observable motivation hypothesis:** After completing a week, teams voluntarily select another week and state a concrete change to their strategy, such as buying less of an unpopular ingredient or switching who handles regulars. A higher profit alone does not establish fellowship.

**Observable cooperation hypothesis:** Both players make consequential choices; they communicate about a customer, stock, or queue and adapt at least one decision together. A player merely waiting for the other to finish is evidence of a design problem.

## 4. Design pillars

| Pillar | Design consequence | Evidence to observe |
| --- | --- | --- |
| Shared responsibility | One inventory, ledger, and weekly result; both players can affect service | Players describe successes and mistakes as team outcomes |
| Flexible coordination | Initial workstations suggest responsibilities without locking permanent roles | Players hand off tasks in response to demand |
| Readable consequences | Recipe, stock, patience, and financial feedback explain outcomes | Players can identify why a drink failed or profit fell |
| Relationships through service | Regulars react to confirmed history; relevant clues remain accessible | Players connect an earlier encounter to a later recommendation |

Customer dialogue must support these pillars. More dialogue is not automatically better: it should reveal a usable preference, explain a reaction, or acknowledge a meaningful prior interaction.

## 5. Concept selection and alternatives

The selected direction is two-player cooperative bar management because it connects the intended fellowship to a repeated, observable task and gives customer memory a practical use.

Two comparison concepts are documented below as **proposed alternatives for the design record**. They are not represented as previously built or playtested concepts; the creator must confirm or replace them with the actual concepts explored before the pitch.

| Concept | Potential value | Reason to prefer the selected direction |
| --- | --- | --- |
| Single-player precision bartending | Clear individual mastery of recipes and preparation | Does not directly test the intended experience of succeeding with a friend |
| Conversation-first bar narrative | More time to discover individual customers | Branching narrative adds content work and can make cooperation incidental |
| Two-player weekly bar management — selected | Shared pressure, repeatable strategy, and returning customers | Makes team decisions and the proposed value of memory observable in the same loop |

**OPEN C01:** Confirm two genuine earlier concepts and the creator's reasons for rejecting them before recording the pitch.

## 6. Core loop and larger progression

### 6.1 Service loop: Recommend → Serve → Read the outcome → Adapt

| Stage | Player activity | System behavior |
| --- | --- | --- |
| Act | Read a request, choose a recommendation, and divide conversation/preparation work | Show available menu options, current stock, and queue |
| Respond | Prepare and deliver the agreed drink | Customer accepts or rejects the recommendation; time advances, waiting customers lose patience, preparation consumes stock, and delivery produces payment and a reaction |
| Interpret | Discuss what the response reveals about preference and trust; check workload, remaining patience, and time until closing | Show specific feedback, updated stock, customer patience, the shift clock, and service history |
| Next action | Change the next recommendation, switch responsibilities, or prioritize an order before its customer leaves | Apply the new action to the current shared state and repeat; time spent deciding remains part of the service challenge |

Example: A returning customer says the previous drink was too bitter. Player 1 recommends the milder option and tells Player 2 why. Player 2 notices that its mixer is running low. Together they decide whether to use that stock for this regular or suggest another compatible drink. The resulting response informs the next encounter and the following day's purchases.

### 6.2 Day and week loops

1. **Before opening:** Read the public demand hint, review customer notes, select the active menu, and purchase supplies together.
2. **During service:** Repeat the service loop while customer patience and the queue create pressure.
3. **At closing:** Review sales, tips, purchases, rent, discarded ingredients, lost orders, and relationship events.
4. **Next day:** Change menu, stock, or division of work using that evidence.
5. **After day seven:** Receive the shared weekly outcome, compare with the team's previous record, and choose whether to try another strategy.

## 7. Players, controls, and cooperation

**Decision:** G2 targets two people on one computer with a shared screen. Online networking is excluded. The target input arrangement is keyboard controls for Player 1 and a gamepad for Player 2, subject to the first hardware check. Both players must be able to act simultaneously; taking turns on one pointer is not sufficient to validate the intended cooperation.

The bar has a customer counter, preparation area, serving tray, and cleanup point. Each player controls a distinct bartender and can move between workstations. One player can converse while the other prepares a drink. Either can take either role, and a visible ownership marker identifies who currently holds an order or object.

- Recipe cards and confirmed order tickets are shared. Verbal communication is useful without being the only way to recover essential information.
- Preparation uses discrete interactions: choose a glass, add measured ingredients, finish, place on tray, and deliver. Continuous physical pouring is optional polish, not a G2 dependency.
- An object can have only one holder. A pickup or stock deduction is resolved atomically by the engine; conflicting inputs receive a visible unavailable indication.
- A confirmed order has one ID. The same drink or order cannot be paid twice.
- During planning, either player may edit a shared draft purchase. Both select Ready before the engine commits the purchase and starts service.
- Either player can pause. Pausing suspends patience and prevents additional gameplay actions until resumed.

**OPEN C02:** Verify available gamepad and simultaneous input support. If this arrangement fails, choose and test two distinct keyboard layouts before adding more content. Do not describe sequential mouse use as completed cooperative support.

## 8. Menu, stock, and economy

**Decision:** Start with three recipes: Gin & Tonic, Whiskey Highball, and Sparkling Water. Their preparation concepts can draw on the existing project. Extra-shot variants are excluded initially. Each recipe has visible taste tags and ingredient requirements so players can recommend without external knowledge.

The prototype uses abstract whole ingredient portions. One cocktail consumes one spirit portion, one mixer portion, and one garnish portion; water consumes one soda portion. Ice is a free preparation step. Incorrect preparation or discarding consumes whatever portions were actually used. Ingredients cannot be negative, and a drink cannot be started with unavailable ingredients. Players may decline an order or offer an available alternative.

**Tuning proposal, not measured balance:**

| Item | Initial value |
| --- | --- |
| Opening cash / opening inventory | 100 game dollars / zero stock |
| Cocktail sale price / sparkling water sale price | 15 / 5 |
| Spirit / mixer / garnish purchase cost per portion | 2 / 1 / 1 |
| Daily rent | 10 |
| Tip | 0–2, determined by explicit quality and timeliness rules |
| Active recipes per shift | 2 or 3, including water |
| Success target | Complete seven days with at least 30 net profit |

These values deliberately differ from the existing single-player economy and require a feasibility/balance pass. The model does not set prices or tips.

**Accounting:** Weekly net profit = sales + tips − purchases − rent. Purchases are expensed when made; remaining stock has no final resale value. Material usage is tracked operationally, not charged again. Cash = opening cash + cumulative net profit. Daily rent is charged exactly once at closing. No borrowing, top-up, or emergency purchase is included initially.

Success means finishing seven days at or above the profit target. Finishing below the target is a completed but unsuccessful week. If closing rent makes cash negative, the week ends in bankruptcy. At zero cash, play may continue if remaining stock supports service. All recipes, costs, and target values are fixed within an evaluation build.

## 9. Pressure systems: passing time, customer patience, and teamwork

### 9.1 Intended pressure and player choices

**Decision:** Pressure comes from two visible systems operating together: the shift clock limits the team's remaining service time, while each customer's patience limits how long that individual will wait. Neither waits for the players to finish discussing their strategy. Players must balance speed, suitable recommendations, preparation accuracy, and attention to regulars.

The intended experience is recoverable pressure followed by shared achievement: "We noticed the queue growing, changed our division of work, and got through it together." The game should make a bottleneck understandable before it becomes a loss. Failure is a reason to adjust the next decision, rather than an unexplained punishment.

### 9.2 In-game time and shift structure

**Tuning:** Each shift runs from **20:00 to 00:00**. One active real second advances the displayed clock by **two in-game minutes**, giving a 120-second service window. These are proposed values for the cooperative version, not measurements or a promise to preserve the old single-player timing.

The clock starts only after both players confirm Ready. During service it advances continuously while players move, recommend, read dialogue or recipes, prepare drinks, clean up, and discuss what to do next. Opening a recipe card or customer diary does not pause service. Both players can act at the same time; one player's conversation does not block the other's preparation.

The clock, arrival schedule, and patience use the engine's active simulation time. They do not depend on model-generated text or the agent's interpretation of elapsed time. Global pause and browser backgrounding suspend the simulation; returning to the game does not cause a jump forward. Paused gameplay cannot be used to prepare or deliver orders.

Planning, onboarding, daily summaries, and the weekly result are outside service time. **Tuning:** Allow up to 45 seconds for timed daily planning, then commit the last valid affordable purchase draft and open automatically. A draft that is not affordable cannot be confirmed; the last valid draft starts empty, so the timeout cannot create debt or invalid stock. Display a countdown and a final warning. An untimed learning mode may allow longer planning, but is excluded from timed comparisons.

A normal week targets **20–25 minutes**, including seven shifts, planning, possible overtime, summaries, and onboarding. Actual duration and reading time must be measured; this is a target, not a hard wall-clock guarantee.

### 9.3 Customer patience

Each admitted customer has an independent waiting budget, starting when they enter the visible queue. Waiting continues through clarification, recommendation, preparation, and the trip to deliver the drink. Accepting an order, changing workstations, reopening dialogue, or asking a question does **not** reset patience. A finished drink on the tray does not stop the customer's wait: completing the delivery is part of the team's responsibility.

**Tuning:** Let `w` be the customer's accumulated active waiting seconds and `T` their patience budget. Display remaining patience as `P = max(0, 1 - (w / T)^2)`. The meter falls slowly at first and faster near the deadline. Proposed budgets are 60 seconds on days 1–2, 50 on days 3–4, and 45 on days 5–7. These are active real-time seconds, distinct from the displayed in-game minutes.

Show the meter above the customer, a remaining-seconds label, and readable mood changes. At 50% and 20% remaining patience, add a distinct visual cue; sound is optional and never the only warning. The curve and warning thresholds must be identical in agent and scripted conditions.

**Consequences:**

- A correct, timely delivery earns its fixed sale price. For a correctly prepared drink, the initial tip rule is `round(2 × P, 2)` game dollars at delivery; an accepted but imperfect drink receives no tip. Recipe acceptance/quality is engine-defined. This makes waiting costly even when the customer stays.
- At the waiting deadline (`w >= T`), the customer leaves without payment. The engine expires the order before accepting a delivery at or after that deadline, so a tie cannot pay a departed customer.
- Ingredients already used remain spent. An expired order's drink is marked for disposal and cannot be paid for or reassigned to another customer; discarding does not charge ingredients a second time.
- An expired confirmed order records one service failure and reduces trust once under Section 10. A customer who leaves before confirming an order is logged as an unserved visit, without the confirmed-order trust penalty. It can still cost the team a possible sale.
- The agent may express impatience, but cannot shorten or extend a waiting budget, reset a timer, or add an arbitrary penalty. Longer waits affect tips continuously; trust changes follow the explicit service-outcome rules rather than additional hidden time penalties.

### 9.4 Arrivals and difficulty progression

Use a maximum of six visits per day, or 42 per week. Queue capacity counts all admitted, unresolved customers, including those being served. If a scheduled arrival finds the bar full, defer it to the next free slot before closing; if none becomes available, record it as an unadmitted visit. It earns no payment and creates no service-memory event. Do not create an invisible overflow queue.

| Days | Admitted-customer cap at one time | Patience budget | Intended coordination demand |
| --- | --- | --- | --- |
| 1–2 | 2 | 60 active seconds | Learn handoffs and complete orders without crowding |
| 3–4 | 3 | 50 active seconds | Handle an arrival while another order is in preparation |
| 5–7 | 3 | 45 active seconds | Recover from short arrival clusters and protect urgent orders |

Start with spaced arrivals, then test short clusters within the daily visit cap. Tune arrival spacing first; shorten patience only if players can already understand the feedback and operate the controls. Customer dialogue length must stay bounded as pressure rises. Do not increase difficulty by making text unreadable or hiding required information.

The same seed controls candidate arrival slots, demand hints, and customer assignments. Relationship-dependent returns can change which candidates actually arrive; log that divergence rather than claiming both conditions had identical realized customers.

### 9.5 How pressure creates cooperation

Both players see the same clock, queue, order IDs, and patience indicators. The game suggests an initial counter/preparation split, but neither job is permanently assigned. If the oldest order is nearly out of patience, the player at the counter can deliver a finished drink while the other starts the next preparation. If recommendations become the bottleneck, both may briefly handle customers before one returns to production.

Example: At 23:20, one regular has ten seconds left and a finished drink is on the tray, while a new arrival needs a recommendation. One player delivers to the regular immediately; the other discusses the new customer's preferences. If both continue discussing the new order, the regular can leave and the prepared drink becomes waste. The loss follows visible timing and task choices.

Fast service is not always the best decision. A team may spend a few seconds finding a suitable recommendation to protect a regular's trust, or offer a simpler compatible drink to clear a queue. The goal is meaningful negotiation under pressure, with enough recovery time for teammates to help each other.

### 9.6 Closing, overtime, and AI waiting

At 00:00, stop new admissions and freeze the displayed shift clock at closing. Unconfirmed visits depart without an order penalty. Already confirmed orders receive at most **30 active seconds of overtime** to finish. Their own patience continues to fall during overtime; the earlier of the personal deadline or overtime deadline ends an unfinished order. No new recommendations or confirmations are accepted after closing. Settle only after all confirmed orders are resolved or the overtime deadline is reached, and charge rent once.

When a customer is waiting on its own AI response, suspend **only that customer's** patience until validated feedback or the three-second fallback deadline. The shift clock, overtime clock, other customers' patience, and the other player's work continue. A pending response cannot override closing or extend overtime. Global pause also suspends request dispatch/result presentation; buffered results are revalidated on resume.

Apply the same pending-state rule in the scripted condition. For comparison sessions, use a seeded, matched response-delay schedule in both conditions, fixed from a latency pilot, with a three-second maximum. If generation finishes early, buffer it until the scheduled display time; if it misses that display time, use the authored fallback and log the miss. This avoids giving one condition systematically more personal waiting time or different service interruptions. Record pending durations and run ordinary usability sessions separately with natural response times.

### 9.7 Pressure-system acceptance and playtest evidence

- Verify clock speed, pause/background behavior, patience expiry, and overtime boundaries using the same active-time source.
- Verify that clarification and order confirmation never refill patience, and that making a drink does not freeze it before delivery.
- Verify a timeout cannot produce duplicate trust loss, payment, or ingredient charges, including when delivery and departure occur in the same update.
- Observe whether teams notice warnings, explain why a customer left, and redistribute work before the next loss. Log waiting time at delivery, walkouts, overtime, waste, and bottleneck-related handoffs.
- Ask whether pressure felt manageable together, whether either player spent long periods idle, and whether reading customer dialogue prevented useful action. Repeated unavoidable walkouts, silent waiting, or one player doing everything trigger a timing/control revision before content expansion.

**OPEN C13:** Validate shift speed, arrival spacing, patience curve, warning thresholds, and the reading/latency allowance with two-player playtests. The values above are initial tuning, not established difficulty.

## 10. Customers, preference, and memory

**Decision:** Three named regulars plus one generic walk-in archetype. Characters use fictional profiles, simple taste tags, and a short, consistent voice. Example working profiles:

| Regular | Stable preference | Behavior to test |
| --- | --- | --- |
| Rowan | Mild drinks; avoids bitter options | Becomes more receptive after suitable recommendations |
| Mina | Botanical flavors; dislikes repeated mismatches | Refers to a previous mismatch before accepting another suggestion |
| Jules | Alcohol-free only | Remembers whether the team respected that constraint |

These are design examples, not existing implemented character claims. A hard restriction cannot be overridden by high trust or persuasive dialogue.

The engine maintains preference tags, hard restrictions, a trust value from 0–3, and verified encounter events. A successful matching service increases trust by one; a mismatch or abandoned confirmed order reduces it by one; values are clamped. A customer declining a recommendation before an order is confirmed is not automatically a service failure.

For compatible drinks, trust changes the engine-defined acceptance threshold. Trust also affects eligibility for later return slots. To guarantee opportunities to test memory, each regular has at least one scheduled follow-up; additional return slots use explicit trust-dependent probabilities. The agent may express willingness to return, but cannot create an arrival.

Only verified events enter durable memory: offered drink, accepted choice, served result, wait outcome, and applicable trust change. The last three encounters plus a structured summary are sufficient for G2. Generated claims cannot become history merely because they appeared in dialogue.

Players see a compact diary of observed preferences and confirmed events, not hidden trust numbers or future arrivals. No cross-week memory is included. Starting another week resets relationships and inventory while preserving the local team profit record.

## 11. Agent hypothesis and baseline

**Bounded behavior:** Given its character, its own verified history, the current public offer, and the engine's permitted response set, the customer agent selects an allowed response and produces a short in-character explanation. It cannot rewrite preferences, invent transactions, access another customer's private history, change money, or override hard restrictions.

**Affected experience:** Discovering a regular's response to earlier service should create useful information for teammates to discuss, increasing shared decision-making and perceived relationship continuity.

**Hypothesis:** Compared with authored customer responses, agent customers will prompt more accurate references to past service and more recommendations or task handoffs motivated by that history, without materially reducing readability or increasing perceived unfairness.

**Primary baseline:** Scripted customers with preset dialogue and response branches. Both conditions have the same preferences, engine-managed trust, history, legal outcomes, economy, and UI. The baseline includes authored acknowledgments of prior service; it is not intentionally memoryless. This tests the incremental value of agent interpretation and expression rather than merely the existence of a trust system.

**What replacing the agent removes:** Responses composed from the particular combination of verified encounters within the agent's bounds, beyond the finite authored dialogue branches. The baseline can still produce trust, repeat visits, and relationship discovery. The proposal is that the agent makes that discovery more specific and useful to the team; this is unproven. If players get equivalent understanding from the baseline, use the simpler system.

**Primary playtest question:** Do teams connect a regular's current response to earlier service and use that understanding to make a later decision together?

## 12. Systems and knowledge boundary

```mermaid
flowchart TD
    P[Two players: plan, recommend, prepare, deliver] --> V[Engine validation: phase, ownership, stock, order, payment]
    V --> W[Authoritative world state: cash, stock, orders, clocks, trust, verified history, future schedule]
    W --> E[Context builder: permitted observations and this customer's history only]
    subgraph K[Agent knowledge boundary]
        E --> C[Agent context: character, relevant events, current offer, allowed responses]
        C --> A[Agent action proposal: response ID and short dialogue]
    end
    A --> Q[Validate schema, IDs, permitted outcome, history references, freshness]
    Q -->|Valid| W
    Q -->|Invalid or late| F[Authored fallback for the same permitted outcome]
    F --> W
    W --> B[Feedback: dialogue, order tickets, stock, diary, queue, ledger]
    B --> P
```

The world knows the full schedule, other customers' state, ledger, and rules. The context builder does not send hidden future arrivals, random generator state, test condition labels, answer keys, or unrelated private histories to the customer agent. A customer may know their own preferences even when the players have not discovered them. Character knowledge and player knowledge are distinct.

**Response contract:** Each response identifies the customer, encounter, state version, selected legal response ID, optional verified event IDs, and bounded dialogue. A stale response cannot affect a newer encounter. Dialogue stays short and cannot promise rewards or outcomes outside the selected response.

The engine builds the legal response set from preference, trust, offered drink, and phase. The agent chooses within that set; it never adjudicates recipe correctness. Since structural validation cannot guarantee every sentence is consistent, disallow unsupported event references, restrict numeric claims, use authored outcome labels, and audit dialogue during playtests. On ambiguity, show the authored line and log the rejected generation.

For G2, use at most two generation requests per visit: arrival/history cue and response to the first recommendation. Further clarification and delivery reactions use authored text with verified event slots. Calls happen at encounter boundaries, never every frame or ingredient action.

## 13. Feedback, interface, and presentation

- **Planning:** Shared menu, purchase draft, available cash, demand hint, diary, and two Ready indicators.
- **Service:** Shared bar view, distinct player markers, order IDs, selected recommendations, recipe cards, ownership markers, queue and patience indicators, and visible stock counts.
- **Customer feedback:** A short line plus an explicit acceptance/rejection cue. Players should not need to infer a binding order from ambiguous prose.
- **Settlement:** Sales, tips, purchase spending, rent, daily and cumulative profit, stock remaining, and notable verified customer events.
- **Week end:** Shared result and previous local record, with Replay and Review choices.

Use the existing bar artwork where compatible with simultaneous readability. Reuse recognizable customer portraits to support memory. Keep essential state readable without audio or color alone. Provide control reminders, scalable dialogue text, separate music/effects toggles, and pause. English is the initial interface language.

## 14. Scope and cut order

| Included by G2 prototype target | Excluded |
| --- | --- |
| Two simultaneous local players; one bar | Online play, accounts, matchmaking |
| Three recipes and finite shared stock | Recipe editor, complex physical simulation |
| Planning, service, settlement, seven-day result | Decoration, equipment trees, staff management |
| Three regulars and simple walk-ins | Large cast, branching story campaign |
| Engine-owned memory and bounded agent/scripted switch | Unrestricted chat, voice generation, autonomous world editing |
| Local evaluation logs and replayable scenario seeds | Persistent cloud profiles and cross-week relationships |

**Cut order:** Extra variants and animation polish → additional dialogue variety → third recipe → generic customer variety → compressed shift duration. Preserve two active players, at least two distinguishable recipes, returning customers, verified memory, and the baseline switch. If those cannot fit, request a Hold/re-scope rather than removing the feature needed to test the hypothesis.

**G3 target:** Improve the tested slice, address G2 evidence, and document the decision to retain or remove generation. No new major subsystem is presumed.

## 15. Evaluation and acceptance criteria

### 15.1 Engineering acceptance

1. Two distinct input devices control two bartenders concurrently; either can complete a service task.
2. Conflicting interactions cannot duplicate objects, deduct stock twice, or double-pay an order.
3. Purchases, sales, and rent reconcile; replaying a receipt does not charge rent again.
4. Every customer response either validates against the current encounter or uses the same-outcome fallback.
5. Context inspection confirms that one customer cannot access unrelated private state or future schedules.
6. A seven-day run reaches a valid result; failed and interrupted runs remain in the record.
7. Restart resets customer memory and stock while preserving only the explicitly allowed local record.

### 15.2 Playtest design

First conduct a two-player usability pilot to check controls and whether both players have meaningful work. Then target four pairs for a directional, within-pair comparison. Each pair plays an agent week and a scripted week; counterbalance order and use matched scenario sets to reduce learning effects. This is a small exploratory study, not statistical proof.

Record condition, seed, order, completion, profit, errors, blocked/idle time, calls, latency, tokens, fallback, and cost. With participant consent, capture team conversation or observer notes; do not send participants' conversation to the customer model. Use anonymous pair IDs.

An observer codes a **history-informed team decision** when a player references a verified earlier encounter and the team changes or confirms a recommendation or handoff because of it. Incorrect recollections are recorded separately. Also ask each player what changed for a regular, why, whether their own actions mattered, and whether they want another week.

**Provisional success signal:** At least three of four pairs make a correct history-informed decision in the agent condition; at least three show more such decisions than in the scripted condition; both players can name a consequential contribution. Readability must remain acceptable, and unsupported memory claims must not be presented as facts. Report raw counts, exposure to returning customers, and contrary evidence rather than only pass/fail.

Interpretation limits: richer prose may attract attention without changing decisions; profit can improve through practice; a reluctant replay may reflect session length. If the baseline performs as well, retain engine memory and simplify customer presentation. If both conditions fail, revise the service loop or feedback before expanding the cast.

## 16. Latency and cost budgets

All figures below are **planning targets**, not benchmark results or quoted provider prices. Model selection remains **OPEN C03**.

| Budget | Target and basis |
| --- | --- |
| Local interaction feedback | Under 100 ms for pickup/selection acknowledgement on the test machine; measure in the prototype |
| Generated customer response | Median ≤1.5 s; p95 ≤3 s from request to validated display |
| Deadline | At 3 s, use authored fallback and ignore late results |
| Customer waiting fairness | Suspend only that customer's patience during its pending response; shift/overtime and other service continue. Use the matched response-delay protocol in Section 9.6 for comparisons |
| Normal requests/week | 7 days × 6 visits × 2 requests = at most 84 |
| Retry allowance | At most 10 additional requests/week; never block service for a retry |
| Context/output cap | 1,000 input tokens and 160 output tokens per request; trim history before calling |
| Planning unit-rate ceiling | Assume $1/million input tokens and $4/million output tokens, without caching discounts |
| Typical estimated token cost | 84 × (800 × $1 + 120 × $4) / 1,000,000 = $0.10752, approximately $0.11/week |
| Maximum token envelope at assumed rates | 94 × (1,000 × $1 + 160 × $4) / 1,000,000 = $0.15416/week |
| Enforced session allowance | $0.25/week for model usage; fall back when projected usage exceeds the allowance |

The cost estimate excludes hosting, taxes, optional tools, image generation, and development-agent use. Before enabling a provider, record its dated prices and billing behavior and recompute the cap. If actual rates exceed the assumed ceiling, reduce requests or use the baseline. Reserve output cost before dispatch, count failed attempts where billed, and record actual usage. Request count, token limit, and spending allowance all apply independently.

Preload arrival lines when safe, cap context, and use authored delivery feedback to protect the service rhythm. Do not conceal latency by changing rules only for the agent condition. Log pending-time exposure because generated dialogue can otherwise alter the effective difficulty.

## 17. Risk profile

Ratings describe the proposed version, using current evidence rather than completed playtests.

| Dimension | Rating | Evidence / uncertainty | Mitigation and trigger |
| --- | --- | --- | --- |
| IP / Concept | Medium | Existing credits list generated art/music and third-party sound; exact sound source pages and generation-plan rights are not established here | Maintain a per-asset provenance register; replace assets whose permitted use cannot be established before external distribution |
| Business / Audience | Medium | Intended audience is clear, but no cooperative-version demand or replay evidence is supplied | Test with friend pairs, ask about voluntary replay, and avoid a commercialization claim at this gate |
| Technology | High | Existing inspected documentation describes single-player service; concurrent controls and agent integration need proof | Build an input/ownership spike first, test schema/fallback separately, and keep service fully playable with authored customers |
| Team | High | One human owner must integrate controls, economy, agents, and evaluation; planned assistant roles do not add accountable human owners | Limit work in progress, require human review of changes, and cut content if integration consumes the available buffer |
| Genre / Mechanics | High | Shared-control congestion and customer reading may interfere with rush coordination; no supplied cooperative playtest establishes balance | Run a two-player paper/greybox test before polish; simplify preparation and shorten dialogue if one player waits or rushes become unreadable |
| Timeline | High | November 16 review is imminent; official G2/G3 dates and available development hours are not supplied | Freeze the initial slice, confirm gate dates, estimate work after the input spike, and cut in the documented order before adding systems |

**Shared cause of High ratings:** Moving from a single-player foundation to simultaneous cooperation while also introducing bounded customer generation creates integration and validation work for one owner. These risks are correlated. The common mitigation is a small vertical slice with controls and authored customers first, followed by the isolated agent comparison.

## 18. References, reuse, and attribution

| Reference or source | Specific mechanic, moment, or asset | Borrow/change and terms handling |
| --- | --- | --- |
| [Good Pizza, Great Pizza — official site](https://www.goodpizzagreatpizza.com/) | Customer order → preparation → payment and shop economics | Design reference for service structure; change to a two-player bar with shared recommendations and customer memory. No reference-game code or media is authorized for reuse by this GDD |
| [Overcooked! 2 — official Team17 page](https://www.team17.com/games/overcooked-2) | Cooperative preparation and serving toward a shared score; dynamic kitchens emphasize coordination | Borrow the design goal of coordinated task division; use one stable bar and relationship-informed choices. Do not import its art, audio, levels, or code |
| Existing SipDiary project | `cocos-last-call-week/assets/`, `assets/scripts/`, README, and `CREDITS.md` | Candidate internal reuse after compatibility review; the exact reused files and changes must be entered in the implementation record |
| Character and scene art | Existing credits report creator sketches refined/generated with GPT Image; manifests record sources | Preserve generation/provenance records; confirm applicable account/service terms before distribution. This document does not certify exclusive rights |
| Rooftop Evening music | Existing credits identify Suno-generated background music | Keep optional until generation date, plan, and applicable permitted-use evidence are recorded; replace if unresolved |
| Five Pixabay effects | Existing credits list stirring, ice, payment, and ending sounds | Record exact item URLs, authors where available, download evidence, and applicable terms before distribution; listing Pixabay alone is insufficient |
| Noto Sans SC / Permanent Marker | Local font license files are identified in existing credits | Preserve and inspect the bundled SIL OFL / Apache 2.0 notices when retaining these assets |
| Cocos and dependencies | Existing project uses Cocos Creator 3.8.8 and records dependencies | Keep dependency versions and license notices; check applicable engine/runtime distribution terms before release |

The first two rows are design comparisons, not claims of permission to copy. No specific reference-game footage timestamp has been supplied; add a captured moment if one is used in the deck. The attribution list must be updated to reflect what actually ships.

## 19. Planned development-agent coverage and human decisions

This is planned role coverage, not a report that separate agents have been assigned or work completed.

| Role | Planned contribution | Human acceptance responsibility |
| --- | --- | --- |
| Design critique | Challenge the loop, scope, and hypothesis; identify contradictions | Creator chooses mechanics and intended experience |
| Gameplay implementation support | Propose controls, order ownership, stock, and accounting changes | Creator reviews integration and verifies two-player behavior |
| Customer-agent integration support | Draft context/schema/fallback and inspect knowledge leakage | Creator approves prompts, provider, budget, and allowed behavior |
| QA / evaluation support | Suggest meaningful checks, summarize logs, surface negative results | Creator conducts/oversees playtests and interprets evidence |
| Documentation / attribution support | Maintain links, provenance questions, and draft summaries | Creator verifies claims, terms evidence, and submission contents |

The creator's confirmed direction is the title, two-player weekly bar premise, challenge/fellowship goal, service loop, and customer-agent comparison. Detailed numeric tuning, control arrangement, character examples, and evaluation thresholds in this initial draft are assistant-proposed working recommendations, subject to creator review. In-game customers are separate from these development-assistance roles.

## 20. Initial work plan and gate dependencies

| Gate or work package | Date/status | First work and exit evidence |
| --- | --- | --- |
| G1 review | November 16, 2026 review; decision posted by November 17 per supplied assignment | Present 3–5 minute pitch, linked deck/GDD/configuration/plan, bounded scope, numeric budget assumptions, and explicit approval request |
| Input and ownership spike | First development task after authorization | Two simultaneous players complete one order without duplicate ownership or payment |
| Authored cooperative slice | After input spike | Planning → stock → multiple orders → settlement; both players have meaningful actions |
| Regular/history slice | After service loop works | A verified earlier service event changes a later permitted response; players can inspect a diary clue |
| Agent/baseline integration | After history slice | Switchable conditions, legal-response validation, deadline fallback, and measured usage |
| Pilot and revision | Before G2 | Usability evidence, recorded failures, measured session duration, and updated scope |
| G2 | Combined review November 30, 2026; decision by December 1 | Agent-integrated first playable, external observation, CI/live evidence, and updated documents |
| G3 | Same combined review and decision dates, with a separate decision | Proposed scope lock through Alpha December 2, Beta December 4, Gold recording December 5 |

The earlier rows preserve the initial dependency order. The [production tracker](PRODUCTION-TRACKER.md) supplies the dated proposed scope through Gold and the missing capacity/access checks. Transfer/adopt those task fields in the actual external tracker; no Asana/Notion records are claimed to have been created. G3 approval, not this initial table, identifies the Final production baseline.

## 21. Open questions and largest uncertainties

| ID | Question | Resolution needed |
| --- | --- | --- |
| C01 | What two concepts were actually explored before this one? | Creator confirmation before final pitch |
| C02 | Does the target machine support reliable simultaneous keyboard/gamepad input? | First technical spike |
| C03 | Which provider/model meets the latency and price envelope? | Dated pricing check and measured requests before enabling live calls |
| C04–C05 | Review/milestone dates supplied November 25; what is the post deadline and actual remaining capacity? | Creator confirmation; use the production tracker for the current proposed dates |
| C06 | Does shared work remain meaningful when both players can perform every task? | Cooperative usability pilot |
| C07 | Is a seven-day week achievable within 20–25 minutes without exhausting players? | Timed pilot; compress shifts if needed |
| C08 | Does agent expression add value beyond scripted memory acknowledgments? | Counterbalanced comparison |
| C09 | Can players understand relationship changes without seeing numeric trust? | Diary/feedback observation and recall questions |
| C10 | Are proposed prices, rent, and demand achievable but challenging? | Feasibility run and human playtest before freezing evaluation build |
| C11 | Are all retained assets' permitted uses documented? | Asset-by-asset provenance review |
| C12 | Section 5.2 read November 25; are executable role artifacts, manifest, use traces and check links complete? | Complete and verify the listed delegation/evaluation gaps before submission |
| C13 | Do passing time and individual patience create readable, recoverable pressure for both players? | Test the Section 9 timing, warning, and matched-delay rules with friend pairs; revise before adding content |

The largest uncertainties are the quality of simultaneous cooperation, the incremental benefit of generation over a competent scripted baseline, and reliable response time within budget. Adding recipes or characters does not resolve these uncertainties.

## 22. Decision requested and Hold conditions

**Approve** would authorize a bounded local cooperative prototype: simultaneous controls, a small menu and stock system, a seven-day shared result, verified regular memory, and an agent/scripted comparison within the stated runtime allowance. It would not authorize online infrastructure, new major content systems, or uncapped model spending.

**Hold** is appropriate if the playable slice cannot give both players meaningful agency, the customer agent cannot remain within the knowledge/action boundary, the proposed comparison cannot distinguish agent value from existing memory mechanics, or the confirmed schedule cannot support the essential slice. Corrective work is respectively an input/cooperation spike, a restricted response-contract demonstration, a revised baseline and playtest question, or a smaller scoped plan with dates.

Gate approval is separate from the course grade. A failed agent hypothesis is an acceptable design finding if the prototype and evidence make the result inspectable.

## 23. Companion submission checklist

- [ ] Creator reviews working choices and confirms actual prior concepts.
- [ ] Initial Configuration Document exists with open questions and planned role coverage.
- [ ] Initial Project Plan has confirmed gate dates and tasks through G2.
- [ ] Deck includes system boundary, all six risks, budget basis, attribution, and decision request.
- [ ] Record a 3–5 minute presentation and replace all Post link placeholders.
- [ ] Publish one SipDiary thread with recording, deck, GDD, configuration, and plan links.
- [ ] By November 19, reply to two classmates with fewer than two replies, citing a specific unclear/missing moment and describing the experience before proposing a cause.

Course dates above come from the supplied assignment. They are not evidence that any submission, approval, recording, or peer reply has already occurred.

## November 25 preparation-loop revision before P05

The creator expands each drink to eight separate actions: receive order at front counter, retrieve glass at glass rack, add ice at ice freezer, measure ingredients at workstation, shake there, pour there, garnish there, and serve at front counter. The playable map includes these four stations plus the shared handoff tray. The ticket is shared; the held glass/preparation object has one holder and may transfer during any preparation stage. The prototype uses exact abstract portions and discrete presses for all drinks, including water. Glass/ice have no cost; water garnish consumes zero portions. Spirits/mixers deduct at measuring; garnish deducts at garnishing. Closing discards only actually consumed portions, with no second expense. Clock/queue/patience remain P05 work.
