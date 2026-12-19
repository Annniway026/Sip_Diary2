# SipDiary 2 — Final Game Design Document

**Status: Final draft for Gate 4, updated December 17, 2026 (America/New_York).** It describes the proposed Gold build `f08266f` (tag `gold`): the gameplay of feature commit `39f004d` plus the December 16 UI update committed as `a2d7410`. The student, as Creative Director, still has to accept this text, and the instructor approves Gold. Each part is labeled **implemented** (in code), **verified** (by a named check or record) or **open**. The G2/G3 Update GDD is kept unchanged as the accepted baseline: [INITIAL-GDD.md](INITIAL-GDD.md).

## Release identity (the student fills this in when tagging)

| Item | Value |
| --- | --- |
| Gold candidate commit | [`f08266f`](https://github.com/columbia-university-ai-games/final-annniway026/commit/f08266f31ff233ac51183cce220e8b857be58820), chosen by the student on December 17, 2026. It is the UI update [`a2d7410`](https://github.com/columbia-university-ai-games/final-annniway026/commit/a2d7410017e617a5e21d89cbdd747dc2f254e2bd) (harbor menu, lounge, city idle, room art, service HUD, held-cup art) plus regenerated agent-team files. Pushed to course `main` and the personal mirror on December 17, after the December 14 post deadline. This GDD does not yet describe the UI update. |
| `gold` tag | [`gold`](https://github.com/columbia-university-ai-games/final-annniway026/releases/tag/gold), annotated, pointing to `f08266f`; pushed to the course repository and the personal mirror on December 17. Nominates the candidate only; the instructor approves Gold. |
| Build string in code | `godot-0.5.0`, export schema 22 (`godot/scripts/game.gd`, line 10). Kept unchanged by the student's decision on December 17. |
| Alpha / Beta | Not held on December 10 and 12. On December 17 the student designated `f08266f` as the combined Alpha/Beta check build. Checks: candidate CI (below), local offline checks (below), the December 17 release playtest with two external players, haal and A ([Update Playtest Log](../../evidence/UPDATE-PLAYTEST-LOG.md#release-playtest); played on this build), and the accepted defects in [§19](#19-accepted-defects). Content is locked at this build. |
| Engine | Godot 4.5.2 Standard, GDScript, Windows desktop |
| Candidate CI | On `f08266f`, all passed: [Final](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296489), [Native Godot checks](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296460), [Deterministic tests](https://github.com/columbia-university-ai-games/final-annniway026/actions/runs/49982296521). On `a2d7410`, Final failed only its generated-files check; `f08266f` fixes it. |
| Last recorded offline checks | December 17, `tools/test-godot.ps1` on the working tree committed as `a2d7410` (same game files as `f08266f`): native 879/0, UI 328/0 (synthetic input), pressure 21/0; WEEK cash 140/161/177. Physical devices, live model calls and human playtests are not covered. Earlier: at `39f004d`, native 877/0, UI 243/0, pressure 21/0 ([handoff](../../agent-team/handoffs/2026-12-16-tech-to-qa-cup-shadow.md)). |
| Configuration | [FINAL-CONFIGURATION.md](FINAL-CONFIGURATION.md) and the course manifest [agent-config.json](../../agent-config.json) |

## Changes since G2/G3 — December 16–17, 2026

The G2/G3 recording used `godot-0.3.0`, schema 21, source `d0cf4f7`, with the **recommend-and-persuade** ordering flow. Since then:

| Change | Date | Rule source | Status |
| --- | --- | --- | --- |
| **T18** controls: E/R/Q, one shared shaker, any held item on the workbench | Dec 1 | [godot/README.md](../../godot/README.md#controls) | implemented |
| **T19** guess-the-drink ordering replaces recommend-and-persuade as the Pilot default | Dec 1, refined Dec 8 | [DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md) | implemented; verified offline |
| **Design Lead** agent added, with an origin note dated Dec 8 | role committed Dec 15 (`fb538e7`) | [origin note](../../agent-team/handoffs/2026-12-08-student-to-design.md) | implemented |
| **T20** live model voice for guess turns: the model picks which true clue to reveal and says it in character; it also voices delivery reactions | Dec 15–16 | [LLM-DIALOGUE-SPEC.md](../../design/LLM-DIALOGUE-SPEC.md) v4.1, LD-01–LD-21 | implemented; QA reviewed v4; the v4.1 fixes (LD-19–LD-21) were not QA re-reviewed; one live smoke (on v3) |
| Target drink shown only on the settlement list, with a per-guest summary and tip reasons | Dec 15 | LD-13, LD-14 | implemented |
| **T21** ingredients on tables; liquor cabinet as a 6×2 grid; every ingredient available from Day 1 | Dec 15 | [INGREDIENT-LAYOUT-SPEC.md](../../design/INGREDIENT-LAYOUT-SPEC.md) v6 | implemented; QA re-reviewed |
| **Rule 6a**: a glass one guest handed back can be served to another guest | Dec 16 | DRINK-DISCOVERY-SPEC §6a, RB-01–RB-06 | implemented; QA reviewed |
| **T22** held-cup panels showing what is in the glass a player holds | Dec 16 | [HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) v2 plus the v2.1 shadow fix | implemented; the student accepted the shadow fix without a QA re-review |
| **Service labels:** fixture names only within reach, no guest numbers on screen, guests named by name on the settlement list and in the Diary, patience bar above each guest | Dec 16 | [SERVICE-LABELS-SPEC.md](../../design/SERVICE-LABELS-SPEC.md) v1, UI-01 onward | implemented in `a2d7410`; not QA reviewed |
| **Soft-vinyl UI integration:** harbor title menu with a looping bartender animation, lounge service room, resin panels and buttons, ingredient textures, character animation and facial expressions, shake/empty sound cues, 60 FPS cap | Dec 16 | [resin UI handoff](../../agent-team/handoffs/2026-12-16-tech-to-qa-resin-ui.md) | implemented in `a2d7410`; presentation only (game, provider, agent and input sources unchanged by the integration); independent review found three issues, all fixed and confirmed |
| **T22 v2.3–v2.4** held-cup panel in the menu style: drink named only once its full recipe and preparation are complete, rectangle vessel, bare-name footer | Dec 16 | [HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md) §7–7.8 | implemented in `a2d7410`; v2.3 not independently reviewed; QA's v2.4 blocking finding (Standard Sparkling Water named one bench step early) fixed but not re-reviewed |

Removed from the Pilot default: the F/G persuasion choices and the model's accept/hesitate/decline decision. The recommendation flow is still available with `--ordering=recommend` and is not the release mode.

### Response to the G2/G3 feedback (creativity and innovation, −2)

The instructor's feedback, as relayed by the student on December 16, 2026: "-2pt creativity & innovation: your HPAIR-02 note says the agent skipped the recall you designed for, so the playable doesn't yet show what the customer agent gives over Scripted."

**What changed in the design.** In the G2/G3 build the model decided whether the guest accepted a recommendation. An immediate "accept" skipped the player's recall step, so the model's freedom worked against the design. T19 and T20 move the decision back to the player: **the player always makes the guess**. The model can no longer accept or refuse anything. It can only:

1. choose **which** of 1–3 equally true clues the guest reveals this turn (LD-03, LD-15). This choice changes what the players know, and so can change how many asks they spend, which costs patience and tip (open question F02);
2. say that clue in the guest's own voice, shaped by personality and by the engine's verified record of earlier visits (LD-11, LD-16);
3. react to the delivery in character (LD-17).

The Scripted baseline gets the same engine clues through a seeded pick and fixed template lines. With no key, an Agent week is identical to Scripted (LD-05, **verified** offline: `equal=true`).

**What the evidence shows so far (honest status).** The one live smoke (December 15, 21 turns, all accepted) found that the agent did **not** yet add much: it always picked the first of two options, copied the template wording, and some reactions read oddly ([LIVE-EVALUATION.md](../../evidence/LIVE-EVALUATION.md#t20-live-guess-dialogue-smoke--december-15-2026)). v4 and v4.1 respond to each finding: shuffled options (LD-15), no template sent and a per-guest voice note (LD-16), reactions told the moment (LD-17), and fixes for three QA findings (LD-19–LD-21). **No live smoke has been run on v4.1 yet**, and no human Scripted-versus-Agent comparison exists. So this GDD does not claim the agent improves play. The LD-18 smoke targets and the comparison plan in §13.4 say what would show it.

## 1. The X and high concept

**The X:** You and a friend run a bar for one week, feeling achievement and fellowship as you coordinate to get through each rush together.

Two players share one screen, one stock, one ledger and one weekly result. Guests rarely name their drink. They hint at it, and the team has to read the hints, decide when to ask for more, mix the drink and live with the guest's reaction. Regulars return each day, and the engine remembers how each visit went.

## 2. Players and motivation

- **Audience:** pairs of friends; no cocktail knowledge needed, because every recipe is in the in-game recipe book. Adult playtesters.
- **Primary motivation:** challenge. Read clues well, coordinate, and finish the week above the profit target.
- **Supporting experience:** fellowship. Shared mistakes and recoveries should feel like the team's.
- **Observable signs:** both players make consequential choices; they talk about a guest, the stock or the queue and change at least one decision together; after a week they name a change they would make. These are **open**: one outside-course session (PT-01) is recorded, on the G2/G3 build.

## 3. Design pillars

| Pillar | Consequence in the release |
| --- | --- |
| Shared responsibility | One stock, cash and week result; either player can do any task |
| Flexible coordination | No fixed roles; one player can talk while the other mixes; cups can be passed and shared |
| Readable consequences | Clue chips, held-cup panels, the recipe book and the settlement list explain each outcome and tip |
| Relationships through service | Regulars return daily; the engine records each visit's match, wait and outcome |

## 4. Platform, players and controls

- **Platform:** native Godot desktop (Windows tested). No online play. Browser build deployed December 17 at [annniway026.github.io/Sip_Diary2](https://annniway026.github.io/Sip_Diary2/) from `gold` (`f08266f`) plus a web-only scaling setting (`3687b1e`); guests use scripted replies there, since the browser has no API key. On December 19 it was replaced by a build of `356169f`, which is newer than `gold` ([web build](../../godot/README.md#web-build)).
- **Players:** two on one machine: two keyboard layouts, or P1 keyboard and P2 gamepad. Either seat can also be the deterministic local **Agent teammate**. Physical two-person and gamepad acceptance is **open**.
- **Controls** (full table in [godot/README.md](../../godot/README.md#controls)):

| Action | P1 | P2 keyboard | P2 gamepad |
| --- | --- | --- | --- |
| Move; choose a bottle while the cabinet is open | WASD | Arrows | Left stick / D-pad |
| Interact: greet, "Got it", take/place, pour, serve, wash, open or close the cabinet | E | Enter | A |
| Add / "Could you tell me more?" | R | Right Shift | X |
| Shake (8 presses) | Q | Slash | B |
| Diary | J | J | View |
| Pause | Esc | Esc | Menu |

## 5. A valid play session, start to end

1. **Setup:** choose controllers, days (1–7, default 7), Personality Pilot (default) or Standard, Scripted or Agent guests.
2. **Daily recipe cards** show the drinks unlocked today.
3. **Planning (untimed):** both players edit one shared menu and purchase draft; any edit clears both confirmations; both confirm to open.
4. **Service (120 active seconds, 20:00–00:00 on the clock):** up to three guests arrive (at 0, 18 and 36 s), sit, and are greeted, questioned, served and cleaned up after.
5. **Closing:** no new guests; orders already taken get at most 30 s of overtime.
6. **Settlement:** rent $10 is charged once; a scrollable list shows each guest's wanted drink, served drink, result, asks and tip reason (LD-14).
7. Repeat to Day 7, then **the week in review**: Successful week (net profit ≥ $30), Week completed below target, or Bankrupt (cash below 0 after settlement).

## 6. Core loop: guess the drink

**Greet → read the clue → ask or take the order → mix → serve → read the reaction → adapt.**

Each guest has a **hidden target drink** drawn by the engine from tonight's menu with the seeded generator, weighted by the guest's preferences (preferred 3, compatible 1, disliked or restricted 0). Stock does not affect the draw, so buying too little is a planning consequence.

| Key at the seat | Before greeting | During the conversation |
| --- | --- | --- |
| E | Greet; the guest gives an opening clue | **"Got it"**: take the order |
| R | — | **"Could you tell me more?"**: the next clue, costs 10 s of patience |

- At most **3 asks**. Once the guest names the drink, R is refused.
- The guest belongs to the player who greeted; the partner cannot ask or accept for them.
- After "Got it", both players see a ticket with the revealed clue chips, for example `[sour] [medium] [tequila]`. A drink name appears only if the guest said it.

## 7. Clues

All clues are generated from `godot/data/drinks/menu.json` `dialogueTags`; nothing is written per drink.

| Type | Values |
| --- | --- |
| restriction | alcohol-free (always first for Sparkling Water) |
| flavor | citrus, sour, agave, mint, refreshing, sparkling, botanical, bitter, oak, aromatic, coffee, sweet, rich |
| strength | light, medium, strong |
| base | rum, tequila, gin, whiskey, vodka |
| name | "Actually, I'll just have a …" |

Rules (DRINK-DISCOVERY-SPEC §2):

1. **Every clue is true of the target.** Guests never mislead.
2. **Order:** at most one flavor clue, then strength, then base.
3. **Name fallback:** if the next category is used up, or the last ask would still leave more than one candidate, the guest names the drink.
4. **Uniqueness check (verified in CI):** on every day's menu, every drink can be identified within the opening clue plus 3 asks.
5. **Directness** (profile, 0–3) sets the opening: 3 names the drink, 2 gives the most specific flavor, 1 the least specific, 0 adds a mood line. Regulars with familiarity ≥ 2 get +1.

## 8. Mixing (free-form)

- Take a glass (E at Glasses), add ice (R at Ice), then add ingredients with R: open the **liquor cabinet** (6×2 grid) with E, move the selection box with the move keys, and R adds the selected bottle. Prep-table items are added by standing at them. Shaken drinks go through the **one shared shaker** (fill, Q ×8, pour onto an iced glass on the workbench).
- **No ingredient is refused for being wrong.** Only out-of-stock is refused.
- A glass **is** drink X when its contents equal X's full recipe (with garnish) and it was shaken exactly when X is shaken. The hint then says "This is a …". Otherwise it is an unfinished mix.
- The **held-cup panel** at the screen side shows what is in the glass the player is holding (T22). In guess mode it never reads the target.
- The **recipe book** (beside the POS terminal) shows portions and steps for unlocked drinks.
- All 24 ingredients sit on two tables and the cabinet in fixed places, all available from Day 1 (T21, L-19). Drinks still unlock by day.

## 9. Delivery judgement

Judged against **what the guest has said**, so a drink that fits every revealed clue cannot be faulted.

| Result | Condition | Payment | Tip |
| --- | --- | --- | --- |
| **Exact** | the glass is the target | the drink's price | `round(price × 0.2 × patience fraction × garnish factor)`, only with no hand-backs (`tip_for()` in `game.gd`; DRINK-DISCOVERY-SPEC §6 still shows the older `max(1, 3 − asks)` and is stale on this point) |
| **Close** | another menu drink that fits every revealed clue | that drink's price | none |
| **Wrong** | contradicts a clue, or not a menu drink | none; handed back | — |

- Patience fraction = remaining patience ÷ 110 s. Garnish factor = 1 − 0.25 per garnish error (minimum 0). Values in `godot/data/rules/ordering.json`.
- A handed-back glass can be poured out at the sink **or served to another guest** whose order is taken and has no glass yet (rule 6a). That guest judges it normally. Every guest who already handed it back refuses it (`already_handed_back_here`). The ingredients move with the glass, so nothing is counted as waste twice.
- Sale and tip post once each, with unique order references.
- The target is never shown during service, except a name clue the guest said; it appears on the settlement list (LD-13).

## 10. Economy, scoring, win and failure

- Opening cash $100; no stock at the start; whole dollars.
- Drink prices: Sparkling Water 5, Gin & Tonic 15, Daiquiri 15, Margarita 16, Old Fashioned 16, Negroni 17, Mojito 17, Espresso Martini 18. Ingredient portions cost $1, spirits $2.
- **Unlocks:** Day 1 Sparkling Water and Gin & Tonic; Day 2 Daiquiri; 3 Margarita; 4 Negroni; 5 Espresso Martini; 6 Old Fashioned; 7 Mojito.
- Net profit = sales + tips − purchases − rent. Cash = opening cash + cumulative profit. Rent $10 per day, charged once at settlement.
- **Win:** a seven-day week with net profit ≥ $30. **Below target:** week completed under $30. **Failure:** cash below 0 after a settlement (Bankrupt).
- No borrowing, emergency purchases, end-of-week resale or model-created money.

## 11. Pressure: the clock and patience

- **Service** lasts 120 active seconds plus at most 30 s overtime for orders already taken. Planning, cards and settlement are untimed. Pause and loss of focus stop the simulation.
- **Patience:** 110 active seconds per guest. Each ask costs 10 s. Dialogue, mixing and delivery do not stop it.
- **Deadline:** delivery must be strictly before the patience deadline; at or after it, the guest leaves unpaid (H001 before/equal/after regression, **verified**).
- **Complimentary water:** at 50 % patience or below, a spare glass of water adds 20 s once per visit; it does not complete the order.
- **Pending model reply:** only that guest's patience pauses. E ("Got it") during "…" interrupts and costs that guest 10 s (LD-06). The shift clock and other guests continue.
- **Arrivals:** three per day at 0, 18 and 36 s, queue capped at three.

## 12. Customers and memory

- **Pilot cast:** Nico (curious), Theo (cautious), Ava (habitual) return every day. Standard uses its own roster. All 21 profiles carry a short voice note for the model (LD-16, Appendix A).
- **The engine owns memory.** `relationships[guest]` records visits, familiarity, trust (0–3) and each encounter's outcome, match (exact/close/wrong/none), wait band (short < 40 s, ok < 70 s, long ≥ 70 s) and, after settlement, the target.
- The Diary shows served drinks and verified outcomes only. Model lines never become history. Cross-week memory is excluded.

## 13. The in-game customer agent

### 13.1 Role

In Pilot guess ordering with **Agent guests**, a small chat model voices each greeting, each answer to "Could you tell me more?" and each delivery reaction: up to 5 calls per visit. **Scripted guests never call a model.** A name clue never calls the model, because only the engine may say a drink name.

### 13.2 What the agent receives and returns

- **Receives** (LD-02): `request_id`, `kind`, the guest's personality and voice, `pastExperience` (counts and banded recent outcomes from the engine record, no drink names, tips or prose), the turn and ask count, 1–3 legal clue options `{clueId, type, keyword}` in a shuffled order, and the keywords already revealed. For a reaction: the engine's outcome and the moment (served or handed back).
- **Never receives:** the target, any drink name, the menu, candidate counts, preferences, other guests, stock, prices, cash, tips, patience numbers, earlier lines or player identity.
- **Returns:** `{request_id, clueId, line}` for a clue or `{request_id, line}` for a reaction.

### 13.3 Boundary and fallback

```mermaid
flowchart TD
    P[Players: greet, ask, take order, mix, serve] --> V[game.gd validates phase, ownership, stock, deadlines, payment]
    V --> W[World state: target, cash, stock, orders, clocks, relationships]
    W --> C[Context builder: guest persona, pastExperience, legal options, revealed keywords]
    subgraph K[Customer-agent knowledge boundary]
        C --> M[Model: choose one offered clue, write one line]
    end
    M --> Q[Validate: request id, offered clue, length, guard words, drink names, fact vocabulary, freshness]
    Q -->|valid| R[Reveal chosen clue chip with the model line]
    Q -->|invalid, late, capped or missing| F[Reveal the engine's seeded clue with the template line]
    R --> W
    F --> W
```

- The engine computes the legal options, every outcome, payment and tip. The model cannot change the target, the options, any outcome or any money.
- **Chips carry the fact, the line carries tone.** The ticket, Diary and the Agent teammate read only engine clue records; no rule reads the model line (LD-07).
- Any failure (missing configuration, caps, input bound, 3 s timeout, network error, invalid JSON, illegal clue, banned content, stale reply) reveals the seeded clue with its template line. No retries.

### 13.4 Evaluation status

| Question | Evidence | Status |
| --- | --- | --- |
| Rules, refusals, request contents, fallback | `godot/tests/guess_dialogue.gd` with fake replies; no-key Agent week equals Scripted | **verified** offline |
| Does a real model stay in bounds? | Dec 15 smoke on v3: 21/21 accepted, 1,103–2,257 ms, $0.0026 estimated | **verified** for v3 only, in one 21-turn session where every delivery was exact (no close, wrong or fallback exercised); v4.1 not yet run live |
| Does the agent's clue choice and voice differ from Scripted? | Dec 15: position bias, template copying | **not yet**; LD-15/LD-16 address it; LD-18 targets define the next smoke |
| Does it change player decisions? | Planned: matched seeds, Scripted vs Agent; asks per order, exact/close/wrong rates, time to "Got it" (LLM-DIALOGUE-SPEC §2) | **open**; no claim made |

## 14. The local Agent teammate

A deterministic policy (`godot/scripts/agent.gd`) can play either seat. It uses public information only (revealed clues, tonight's menu, recipes) and never reads the target. It asks while more than one menu drink fits, then takes the order and makes the first fitting drink. It waits while its guest is speaking (LD-12) and pours out handed-back glasses rather than redirecting them (RB-06). The automated seven-day week completes with every visit served (**verified**: 21 payments, Successful week).

## 15. Feedback and interface

- **Planning:** recipe cards, shared menu and purchase draft, cash, two confirmations.
- **Service:** a patience pill above each waiting guest; fixture names only within a player's reach; no guest numbers on screen ([SERVICE-LABELS-SPEC.md](../../design/SERVICE-LABELS-SPEC.md), student decision, December 16, 2026); seat dialogue cards with clue chips and lines; "…" while a reply is pending; tickets; held-cup panels; cabinet selection box and name tag; recipe book; notices for reactions; Diary.
- **Settlement and week result:** scrollable per-guest list, guests named by name only, with wanted/served/result/asks/tip reason, then costs and total profit.
- **Title and idle:** the harbor title menu (player modes, evening count, settings, "Open the doors") on a 960×540 stage, with a five-second looping animation of the two bartenders throwing and catching a shaker (a still frame with reduced motion).
- **Look:** soft-vinyl ("resin") panels, buttons and ingredient art; bartenders animate while walking, shaking, pouring and emptying, and guests' faces react. These are presentation only: no rule, deadline, price or model input depends on them.
- Hand-drawn and generated art (credits in [§20](#20-references-and-attribution)), native fonts and audio. English only.

## 16. Edge cases (engine rules)

- Two players acting on one object in the same frame: one holder; stock and payment change once.
- Delivery at exactly the patience deadline: refused, unpaid.
- Late or duplicate delivery: no second payment, ingredient charge or relationship record.
- A model reply that arrives after the order moved on: discarded as `stale`.
- A handed-back glass delivered back to a guest who refused it, or to a guest who already has a glass: refused (RB-01, RB-04).
- Shaking or adding to a handed-back glass: refused.
- Global pause: no dispatch or presentation; buffered replies are revalidated on resume.
- Early POS close: settles once immediately.

## 17. Balance and tuning

Values live in `game.gd` and `godot/data/rules/ordering.json`: 3 asks, 10 s per ask, 110 s patience, 20 % maximum tip rate, 25 % garnish penalty, three guests per day, $10 rent, $30 target. The automated weeks end at cash 140 (Standard), 161 (Pilot recommend) and 177 (Pilot guess). **Human tuning is open**: no external session has played the guess build.

## 18. Scope

**In the release:** one bar, two local players, seven days, eight Pilot drinks with daily cards, three regulars, guess ordering with optional live model voice, free-form mixing, shared stock and ledger, rule 6a, held-cup panels, settlement list, exports.

**First shift tutorial:** an optional, untimed practice service using the Pilot interactions in sections 6 and 8. One scripted guest orders Sparkling Water. Players take the order, mix the drink and serve it at the guest's seat. The shift uses separate stock and a separate ledger. Finishing or skipping starts a new week with the selected settings.

**Excluded:** online play, save/resume, cross-week memory, persistent best score, voice acting, Chinese guest lines, model narration of past visits.

**Deferred by the student:** T22 layout and palette (CP-04a, CP-19, CP-20, V2, V3) until the full UI revision; QA's T20 notes N1–N7; adding RB probes P1 and P3 as suite regressions.

## 19. Accepted defects

**Accepted by the student for the Gold candidate `f08266f` on December 17, 2026.**

| ID | Defect | What the player sees | Why it can ship |
| --- | --- | --- | --- |
| AD-01 | **Drink proportions are not modeled.** Each recipe in `godot/data/drinks/menu.json` counts ingredients in single units (for example Daiquiri: rum 1, lime 1, sugar 1; only Mojito's mint is 2), not the IBA measures recorded in each drink's `source` (60 ml rum, 20 ml lime and so on). | A drink is correct when it has the right ingredients, garnish and shaking; pouring more or less of one spirit is not a choice, and the drink's balance is never judged. | The guess-the-drink loop, exact/close/wrong outcomes, prices, tips and the ledger all work on the ingredient set, so service and accounting stay correct. Proportions would add a mixing skill, not fix a broken rule. |
| AD-02 | **Restocking does not yet work well.** Stock can be bought only in the untimed planning screen before service opens; there is no restock during a shift (§10: no emergency purchases). | Running out of an ingredient mid-shift means that ingredient is refused (`out_of_stock`) for the rest of the day. | Shortages are refused by the engine, never invented or charged twice; cash, stock and the week result stay consistent. Under-buying is a planning consequence the GDD already names (§6). |

**Also recorded by QA during review and accepted as is:** a P1 dialogue card may cover the cabinet selection tag; clue chips are hidden in the hint line while the player is at the cabinet; the redirect hint is hidden for about 3 s after a hand-back; a wrong redirect costs the receiving guest's tip with no warning.

## 20. References and attribution

| Source | Use |
| --- | --- |
| [Good Pizza, Great Pizza](https://www.goodpizzagreatpizza.com/) | Guests describe, the player interprets and makes it, the reaction comes at delivery. Design reference only; no code or media. |
| [Overcooked! 2](https://www.team17.com/games/overcooked-2) | Cooperative task division toward a shared score. Design reference only. |
| IBA cocktail recipes | Drink specifications in `menu.json` (`sourceMetadata`) |
| Soft-vinyl UI textures (9 files, December 16 UI integration) | Generated with OpenAI's GPT-6.3 Astra on December 15 (creator's statement, December 16); prompt and terms summary in [godot/assets/ART-CREDITS.md](../../godot/assets/ART-CREDITS.md). Made with ChatGPT's image feature from an outside reference: a start screen by 竹子 (Zhuzi), seen in a public post (<https://xhslink.com/o/9HNc0zBI9x>); the title screen follows its composition, so 竹子 and the post must be credited. |
| Earlier art, music, effects and fonts | Credits and outstanding provenance checks: [godot/assets/audio/CREDITS.md](../../godot/assets/audio/CREDITS.md), font licenses in `godot/assets/` |

## 21. Open questions

| ID | Question | Needed |
| --- | --- | --- |
| F01 | Does v4.1 meet the LD-18 targets (position bias, template echo, repetition, acceptance, distinct voices)? | Student-run live smoke |
| F02 | Does the agent's clue choice change asks or exact/close/wrong rates against Scripted? | Matched comparison with players |
| F03 | Do two players both have meaningful work in the guess build? | Release playtest; second external player |
| F04 | Is the week's difficulty readable and fair? | Release playtest |
| F05 | Which build is Gold, and can it run from a clean checkout or in a browser? | Student's choice; release check |

## Sources

- Rules: [DRINK-DISCOVERY-SPEC.md](../../design/DRINK-DISCOVERY-SPEC.md), [LLM-DIALOGUE-SPEC.md](../../design/LLM-DIALOGUE-SPEC.md), [INGREDIENT-LAYOUT-SPEC.md](../../design/INGREDIENT-LAYOUT-SPEC.md), [HELD-CUP-PANEL-SPEC.md](../../design/HELD-CUP-PANEL-SPEC.md), [godot/README.md](../../godot/README.md); code in `godot/scripts/game.gd` (tip at `tip_for()`, arrivals at line ≈447, rent at line ≈470, result at line ≈495).
- Decisions and reviews: [agent-team/handoffs/](../../agent-team/handoffs/).
- Evidence: [LIVE-EVALUATION.md](../../evidence/LIVE-EVALUATION.md), [INITIAL-PLAYTEST-LOG.md](../../evidence/INITIAL-PLAYTEST-LOG.md), [AVA-HISTORY-PAIR-2026-11-30.md](../../evidence/AVA-HISTORY-PAIR-2026-11-30.md).
