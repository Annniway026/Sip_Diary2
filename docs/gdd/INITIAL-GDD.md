# SipDiary 2 — Update Game Design Document

> **Superseded at G4 (December 16, 2026).** This is the G2/G3 Update GDD, kept unchanged as the accepted baseline. The current document is [FINAL-GDD.md](FINAL-GDD.md).

## Changes since G1 — November 30, 2026 (current status)

Current target: **native Godot/GDScript godot-0.3.0, schema 21**, game source checkpoint **d0cf4f7**, Godot 4.5.2 Standard. [Current submission status](../status/SUBMISSION-STATUS.md) indexes evidence and remaining gaps.

- Shared untimed planning, two local input streams, seated dialogue, multi-cup preparation/passing, solid furniture/navigation, delivery/cleaning, POS, stock/ledger and seven-day results are implemented. Nico/Theo/Ava, verified history, Scripted/Agent, native HTTP fallback, matched delays and usage exports are implemented.
- Default Pilot has **seven cocktails plus water**, unlocked across seven days with illustrated cards. [Unlock rules](../../dev-agent-history/tasks/daily-drink-unlocks.md). Hand-drawn art, native fonts/UI and audio are integrated. Full interactive tutorial remains excluded. Conversational drink discovery is now creator-selected planned replacement T19; current runtime still uses persuasion.
- Team v1.0.0 is tailored and has actually executed H001 with fresh review; **creator acceptance is recorded November 30**. [H001 decision](../../dev-agent-history/handoffs/H001-pressure-review.md). No new development role added; CLI startup failure is separately disclosed.
- November 28 real-model smoke accepted ten replies, 1,038–2,331 ms, $0.001131 estimated token cost. Earlier network-error billing unknown. Fresh encounters do not establish history-informed player benefit. [Live ledger](../../evidence/LIVE-EVALUATION.md).
- [P08 independent review](../../dev-agent-history/handoffs/P08-latest-2026-11-30.md) passed 377 domain + 85 scene + 21 pressure checks on its recorded worktree. [Course CI repair](../../dev-agent-history/handoffs/course-ci.md) subsequently tested the imported d0cf4f7 game with the same zero-failure counts. Personal CI links are recorded in H001; course root CI repair is local/reviewed, remote run pending.
- PT-01 outside-course session is now recorded (Standard Human/Agent, Scripted guests); controls/Agent dominance/repetition findings route to T16–T18. Still needed: retest, real history-informed Agent/Scripted contribution evidence, formal paired ledger, recording/post, verified course main/CI, actual available hours and G2/G3 decisions. No Final baseline or hardware/human acceptance inferred.

**November30 creator reflection / planned scope update:** [HPAIR-02](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md) shows the Agent can choose differently, but immediate acceptance bypasses the authored branch's explicit player memory-recall turn. This automated branch motivates selecting/refining the existing [conversational drink-discovery draft](../../design/DRINK-DISCOVERY-SPEC.md) in [T19 scope lock](../status/PRODUCTION-TRACKER.md#november-30-scope-revision--hpair-02-reflection): fixed engine target, validated dialogue/memory clues, player-owned guess/confirmation. Draft existed Nov28; selection rationale is Nov30. Not implemented or instructor-approved; no human/model-memory causal benefit claimed.

## 1. Document status and design authority

This living GDD describes the current native First Playable and unproven experience hypotheses. [game.gd](../../godot/scripts/game.gd) owns outcomes; native data owns content. Implementation corrections below document existing behavior, not new rules. Creator/instructor retain scope and gate decisions. The [pre-update version at d0cf4f7](https://github.com/columbia-university-ai-games/final-annniway026/blob/d0cf4f720aad061bf76df8ce2b54ea3167d775f7/INITIAL-GDD.md) preserves earlier Web checkpoints and G1 proposals. Current production work lives in [the tracker](../status/PRODUCTION-TRACKER.md).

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

1. **Before opening:** Read the day's new recipe cards in Pilot, select the active menu, and purchase supplies together.
2. **During service:** Repeat the service loop while customer patience and the queue create pressure.
3. **At closing:** Review sales, tips, purchases, rent, discarded ingredients, lost orders, and relationship events.
4. **Next day:** Change menu, stock, or division of work using that evidence.
5. **After day seven:** Receive the shared weekly outcome and choose whether to try another strategy; persistent best-score storage is not implemented.

## 7. Players, controls, and cooperation

**Decision:** G2 targets two people on one computer with a shared screen. Online networking is excluded. Target arrangements are two independent keyboard layouts or P1 keyboard/P2 gamepad; physical two-human/device acceptance remains pending. Both players must be able to act simultaneously; taking turns on one pointer is not sufficient to validate the intended cooperation.

The bar has a customer counter, preparation area, serving tray, and cleanup point. Each player controls a distinct bartender and can move between workstations. One player can converse while the other prepares a drink. Either can take either role, and a visible ownership marker identifies who currently holds an order or object.

- Recipe cards and confirmed order tickets are shared. Verbal communication is useful without being the only way to recover essential information.
- Preparation uses discrete interactions: choose a glass, add measured ingredients, finish, place on tray, and deliver. Continuous physical pouring is optional polish, not a G2 dependency.
- An object can have only one holder. A pickup or stock deduction is resolved atomically by the engine; conflicting inputs receive a visible unavailable indication.
- A confirmed order has one ID. The same drink or order cannot be paid twice.
- During planning, either player may edit a shared draft purchase. Both select Ready before the engine commits the purchase and starts service.
- Either player can pause. Pausing suspends patience and prevents additional gameplay actions until resumed.

**OPEN C02:** Verify available gamepad and simultaneous input support. If this arrangement fails, choose and test two distinct keyboard layouts before adding more content. Do not describe sequential mouse use as completed cooperative support.

## 8. Menu, stock, and economy

The default Pilot has seven cocktails plus Sparkling Water, introduced across seven days. [Unlock rules](../../dev-agent-history/tasks/daily-drink-unlocks.md) record the sequence; [menu.json](../../godot/data/drinks/menu.json) owns exact portions/prices/preparation/garnishes and unlockDay. Illustrated cards precede untimed planning. Future recipes are refused in Planning/POS; current tickets retain agreed recipes after menu edits. Standard keeps its reference flow.

Current game.gd uses whole game dollars/portions: opening cash 100, zero purchased stock, daily rent 10, success at seven days with net profit at least 30. Recipes/costs vary by catalog; the original one-spirit/one-mixer draft is not the expanded Pilot. Glasses/ice are free. Actual measurement/garnishing consume portions; discards/unfinished orders record waste without charging twice.

Net profit = sales + tips − purchases − rent; cash = opening cash + cumulative net profit. Stock has no end-week resale. Rent settles once. Negative cash after settlement ends in bankruptcy; a completed week below target is unsuccessful. No borrowing/emergency purchase or model-created tips. Existing engine tests enforce accounting/ownership.

## 9. Pressure systems: passing time, customer patience, and teamwork

### 9.1 Intended pressure and player choices

**Decision:** Pressure comes from two visible systems operating together: the shift clock limits the team's remaining service time, while each customer's patience limits how long that individual will wait. Neither waits for the players to finish discussing their strategy. Players must balance speed, suitable recommendations, preparation accuracy, and attention to regulars.

The intended experience is recoverable pressure followed by shared achievement: "We noticed the queue growing, changed our division of work, and got through it together." The game should make a bottleneck understandable before it becomes a loss. Failure is a reason to adjust the next decision, rather than an unexplained punishment.

### 9.2 In-game time and shift structure

Existing native service lasts 120 active seconds (displayed 20:00–00:00) plus at most 30 seconds overtime. Both current planning confirmations are required before opening. Recipe cards, planning, receipts and week results are outside service time. **Planning is untimed**; the G1 45-second auto-purchase proposal is not implemented. Global pause/loss of focus suspend simulation. Human reading/session duration remains unmeasured.

### 9.3 Customer patience

Current native admissions have **110 active seconds base patience** (`game.gd`), replacing the G1 60/50/45-second proposal. Waiting continues through dialogue, preparation and delivery; finishing a cup does not stop it. The meter uses the existing quadratic curve. Dialogue/workstation changes do not reset patience.

At wait greater than or equal to the applicable budget, expiry takes precedence: only delivery strictly before deadline pays. Late/repeated delivery cannot repost payment, consume ingredients again or duplicate relationship outcomes. The accepted H001 before/equal/after regression distinguishes these cases.

Only the guest awaiting a response receives its recorded pending-time exemption; shift/overtime and others continue. Complimentary water at 50% patience or below adds 20 seconds once per visit, uses a separate cup and does not complete/pay the formal order. Closing/overtime limits remain. [H001 evidence](../../dev-agent-history/handoffs/H001-pressure-review.md) · [native guide](../../godot/README.md).

### 9.4 Arrivals and difficulty progression

Current game.gd schedules **three visits/day**, at service seconds 0, 18, 36 subject to capacity/seating; queue cap three. Pilot uses Nico/Theo/Ava. This replaces the initial six-visits/day table. Difficulty progression now includes recipe complexity through unlocks; human workload tuning remains pending. Unadmitted visits earn no payment or service-memory event.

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

Default Pilot has **Nico (curious), Theo (cautious), Ava (habitual)** returning daily. [conversation.gd](../../godot/scripts/conversation.gd) and native profiles define turns, restrictions and authored choices; Standard retains its reference roster. Accept can change the agreed drink; hesitate asks for clarification; decline keeps the original. Hard restrictions and unlocked menu remain binding.

The engine owns trust/familiarity and verified outcomes. The Pilot model receives its own last two verified service outcomes plus bounded recent conversation/legal choices. Prose never becomes historical fact. Separate memory presentation uses exact engine records. Cross-week relationships are excluded. The original Rowan/Mina/Jules design examples remain in the archive.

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
        C --> A[Agent action proposal: legal decision and short dialogue]
    end
    A --> Q[Validate schema, IDs, permitted outcome, history references, freshness]
    Q -->|Valid| W
    Q -->|Invalid or late| F[Authored fallback for the same permitted outcome]
    F --> W
    W --> B[Feedback: dialogue, order tickets, stock, diary, queue, ledger]
    B --> P
```

The world knows the full schedule, other customers' state, ledger, and rules. The context builder does not send hidden future arrivals, random generator state, test condition labels, answer keys, or unrelated private histories to the customer agent. A customer may know their own preferences even when the players have not discovered them. Character knowledge and player knowledge are distinct.

**Response contract:** Provider JSON supplies a legal decision and bounded dialogue. The native request lifecycle separately binds customer/encounter identity, freshness and permitted history; the archived response_id JSON example is not the raw native provider shape. A stale response cannot affect a newer encounter. Dialogue stays short and cannot promise rewards or outcomes outside the selected response.

The engine builds the legal response set from preference, trust, offered drink, and phase. The agent chooses within that set; it never adjudicates recipe correctness. Since structural validation cannot guarantee every sentence is consistent, disallow unsupported event references, restrict numeric claims, use authored outcome labels, and audit dialogue during playtests. On ambiguity, show the authored line and log the rejected generation.

Current native caps are at most three Pilot conversation calls or two Standard calls per visit, with no automatic retries. Calls occur at encounter boundaries, never every frame or ingredient action. Exact historical memory presentation and delivery outcomes remain engine-owned.

## 13. Feedback, interface, and presentation

- **Planning:** Shared daily cards/menu, purchase draft, available cash and two confirmation indicators.
- **Service:** Shared bar view, distinct player markers, order IDs, selected recommendations, recipe cards, ownership markers, queue and patience indicators, and visible stock counts.
- **Customer feedback:** A short line plus an explicit acceptance/rejection cue. Players should not need to infer a binding order from ambiguous prose.
- **Settlement:** Sales, tips, purchase spending, rent, daily and cumulative profit, stock remaining, and notable verified customer events.
- **Week end:** Shared weekly result; persistent best-score storage is excluded.

Use the existing bar artwork where compatible with simultaneous readability. Reuse recognizable customer portraits to support memory. Keep essential state readable without audio or color alone. Provide control reminders, scalable dialogue text, separate music/effects toggles, and pause. English is the initial interface language.

## 14. Scope and cut order

The [tracker baseline](../status/PRODUCTION-TRACKER.md#baseline-record) proposes one native bar, two local players, seven shifts, seven cocktails plus water/daily cards, integrated art/audio, three regulars, finite stock/shared ledger, verified history, bounded Agent/Scripted modes and exports.

Excluded: online play, decoration/staff, further art/music expansion, voice/campaign, save/resume, cross-week relationships and full interactive tutorial. Implemented recipe cards are not the excluded full tutorial. Unlocks are completed scope, not deferred work.

[Fallbacks F01–F10](../status/PRODUCTION-TRACKER.md#fallbacks-with-triggers-and-actions) retain explicit triggers/actions. Input/content reductions require the applicable trigger and scope decision; protect cooperation/history-informed choice. G3 approval, not this update, will identify the Final baseline.

## 15. Evaluation and acceptance criteria

### 15.1 Engineering acceptance

1. Two independent input streams control both bartenders using agreed keyboard/keyboard or keyboard/gamepad arrangements; either can complete a service task.
2. Conflicting interactions cannot duplicate objects, deduct stock twice, or double-pay an order.
3. Purchases, sales, and rent reconcile; replaying a receipt does not charge rent again.
4. Every customer response either validates against the current encounter or uses the same-outcome fallback.
5. Context inspection confirms that one customer cannot access unrelated private state or future schedules.
6. A seven-day run reaches a valid result; failed and interrupted runs remain in the record.
7. Restart resets customer memory and stock; no persistent best-score record is promised.

### 15.2 Playtest design

First conduct a two-player usability pilot to check controls and whether both players have meaningful work. PT-01 records the required outside-course participant with consent, build/config, observations and resulting tasks; its coached Scripted/Human-Agent session does not test customer-model history contribution. Four pairs remain an optional larger study beyond the minimum package, not a completed or scheduled commitment. In that larger study, target a directional within-pair comparison. Each pair plays an agent week and a scripted week; counterbalance order and use matched scenario sets to reduce learning effects. This is a small exploratory study, not statistical proof.

Record condition, seed, order, completion, profit, errors, blocked/idle time, calls, latency, tokens, fallback, and cost. With participant consent, capture team conversation or observer notes; do not send participants' conversation to the customer model. Use anonymous pair IDs.

An observer codes a **history-informed team decision** when a player references a verified earlier encounter and the team changes or confirms a recommendation or handoff because of it. Incorrect recollections are recorded separately. Also ask each player what changed for a regular, why, whether their own actions mattered, and whether they want another week.

**Provisional success signal:** At least three of four pairs make a correct history-informed decision in the agent condition; at least three show more such decisions than in the scripted condition; both players can name a consequential contribution. Readability must remain acceptable, and unsupported memory claims must not be presented as facts. Report raw counts, exposure to returning customers, and contrary evidence rather than only pass/fail.

Interpretation limits: richer prose may attract attention without changing decisions; profit can improve through practice; a reluctant replay may reflect session length. If the baseline performs as well, retain engine memory and simplify customer presentation. If both conditions fail, revise the service loop or feedback before expanding the cast.

## 16. Latency and cost budgets

Implemented [customer_provider.gd](../../godot/scripts/customer_provider.gd)/game.gd limits: **3-second deadline; 84 attempts/process; at most 3 Pilot conversation / 2 Standard calls per visit; 2,400 input / 160 output tokens; $0.25 reserved spend; no retries**. Reservations survive Back to Setup and are not refunded on errors. These replace the 1,000-input/94-attempt draft; documentation alignment raises no runtime limit.

Input checking uses a conservative UTF-8-byte upper bound including prompt overhead. Usage and token-derived costs are logged when returned; unknown usage remains unknown. Cap/configuration/errors/stale/late results use authored continuation. Natural and matched-delay sessions stay distinct.

November 28 smoke: ten accepted replies, 1,038–2,331 ms, $0.001131 estimated token cost at recorded configured rates. This is not invoice total, p95 guarantee or player-benefit evidence. Earlier network-error billing is unknown. [Live ledger](../../evidence/LIVE-EVALUATION.md) preserves historical settings and the proposed formal suite. No additional spend is authorized/performed here.

## 17. Risk profile

The maintained [Risk Register](../status/RISK-REGISTER.md) supersedes G1 ratings. Technology remains High despite working offline integration because course remote CI, hardware, formal live history/failure cases and packaging remain open. Audience/mechanics are High without external/contribution evidence. H001 execution/acceptance reduces team execution uncertainty; remaining creator capacity and course-format integration keep team risk open. Rating rationales cite dated evidence there.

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

## 19. Development-agent coverage and human decisions

Actual team v1.0.0: Implementation Agent (Tech Lead support) → fresh Independent Reviewer (QA support) → creator. [Manifest](../../dev-agent-history/manifest.json), [contracts/provenance](../../dev-agent-history/starter-agent-contracts.md), [run guide](../../dev-agent-history/README.md), [coverage](../../dev-agent-history/coverage-map.md) define tools/write boundaries/context, host-model policy, failure rules and human-covered roles.

H001 independently reproduced 288 domain + 24 UI + 21 pressure checks; creator accept is recorded November 30. CLI initialization failed separately; desktop review is not CLI inference. P08/course CI recommendations remain distinct from creator acceptance. No new development role was added; runtime guests/local teammates have no development permissions. The root course team format is not initialized by the CI repair.

## 20. Work plan and gate dependencies

[Tracker](../status/PRODUCTION-TRACKER.md) supplies current tasks/acceptance/dependencies/fallbacks through Gold. Review November 30; separate G2/G3 decisions by December 1; Alpha December 2; Beta December 4; Gold recording December 5. Actual capacity/cutoff remain unknown; the old 22h + 6h estimate has not been recalculated after completed work. [Latest PPP](../../production/PPP-2026-11-30.md).

Priorities: external observation, real contribution evidence, course main/CI verification, current documentation, actual recording/post. No new major subsystem assumed. Instructor G3 decision makes the accepted plan Final.

## 21. Open questions and largest uncertainties

| ID | Question | Resolution needed |
| --- | --- | --- |
| C01 | What two concepts were actually explored before this one? | Creator confirmation before final pitch |
| C02 | Does the target machine support reliable simultaneous keyboard/gamepad input? | First technical spike |
| C03 | Which provider/model meets the latency and price envelope? | November 28 settings/smoke recorded; refresh rates before new trials and validate formal cases |
| C04–C05 | Review/milestone dates supplied November 25; what is the post deadline and actual remaining capacity? | Creator confirmation; use the production tracker for the current proposed dates |
| C06 | Does shared work remain meaningful when both players can perform every task? | Cooperative usability pilot |
| C07 | Is a seven-day week achievable within 20–25 minutes without exhausting players? | Timed pilot; compress shifts if needed |
| C08 | Does agent expression add value beyond scripted memory acknowledgments? | Counterbalanced comparison |
| C09 | Can players understand relationship changes without seeing numeric trust? | Diary/feedback observation and recall questions |
| C10 | Are proposed prices, rent, and demand achievable but challenging? | Feasibility run and human playtest before freezing evaluation build |
| C11 | Are all retained assets' permitted uses documented? | Asset-by-asset provenance review |
| C12 | Section 5.2 read November 25; are executable role artifacts, manifest, use traces and check links complete? | H001 execution/creator acceptance recorded; course-format, remote course CI and capture gaps remain |
| C13 | Do passing time and individual patience create readable, recoverable pressure for both players? | Test the Section 9 timing, warning, and matched-delay rules with friend pairs; revise before adding content |

The largest uncertainties are the quality of simultaneous cooperation, the incremental benefit of generation over a competent scripted baseline, and reliable response time within budget. Adding recipes or characters does not resolve these uncertainties.

## 22. Decision requested and Hold conditions

**G2 Approve** would authorize continued refinement based on the first-playable experience evidence, including the agent contribution. **G3 Approve** would authorize production against the specifically accepted scope/plan through Alpha, Beta and Gold. Neither decision is recorded; neither authorizes online infrastructure, new major systems or uncapped spending.

**Hold** is appropriate if the playable slice cannot give both players meaningful agency, the customer agent cannot remain within the knowledge/action boundary, the proposed comparison cannot distinguish agent value from existing memory mechanics, or the confirmed schedule cannot support the essential slice. Corrective work is respectively an input/cooperation spike, a restricted response-contract demonstration, a revised baseline and playtest question, or a smaller scoped plan with dates.

Gate approval is separate from the course grade. A failed agent hypothesis is an acceptable design finding if the prototype and evidence make the result inspectable.

## 23. Companion submission checklist

- [x] Current GDD/configuration and coverage identify implemented features/evidence limits.
- [x] Tailored starter pair, actual H001 route and creator decision recorded.
- [x] Ten-call real-model smoke outcomes, cost estimate and failures logged.
- [ ] Outside-course session, observed finding and resulting change/open question.
- [ ] Real history-informed Agent/Scripted trace and observed next player choice.
- [ ] Verified course CI/main revision before actual cutoff.
- [ ] Actual 3–5 minute recording/post with separate G2/G3 requests.
- [ ] Three Braintrust replies by November 30; Gate decisions check by December 1.
- [ ] Actual capacity and accepted scope before labeling the plan Final.

See [review checklist](../status/G2-G3-REVIEW.md). G1 deck/reply checklist is historical in the archive.
